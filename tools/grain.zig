//! Writes `src/sheets/grain.css`, the mineral grain of River Slate: a tile of
//! 160px by 160px for the light and one for the dark, each a PNG in a
//! `data:` URL. Every pixel comes from the linear congruential generator of
//! `retblast/meniscus`, with its seed.
//!
//!     grain <out.css>

const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    if (args.len != 2) std.process.fatal("usage: {s} <out.css>", .{args[0]});
    const file = try Io.Dir.cwd().createFile(init.io, args[1], .{});
    defer file.close(init.io);
    var buffer: [4096]u8 = undefined;
    var writer = file.writer(init.io, &buffer);
    try writeSheet(init.arena.allocator(), &writer.interface);
    try writer.interface.flush();
}

const Theme = enum {
    light,
    dark,

    /// How opaque the grain gets, `RiverSlate::grain_intensity`.
    fn intensity(theme: Theme) f32 {
        return switch (theme) {
            .light => 0.055,
            .dark => 0.036,
        };
    }
};

fn writeSheet(arena: std.mem.Allocator, w: *Io.Writer) !void {
    try w.writeAll(
        \\/* The mineral grain of River Slate, a tile of 160px by 160px.
        \\   `zig build grain` writes this file, and tools/grain.zig says how. */
        \\
        \\:root {
        \\  --paper-grain: url("data:image/png;base64,
    );
    try std.base64.standard.Encoder.encodeWriter(w, try encodePng(arena, .light));
    try w.writeAll(
        \\");
        \\}
        \\
        \\@media (prefers-color-scheme: dark) {
        \\  :root {
        \\    --paper-grain: url("data:image/png;base64,
    );
    try std.base64.standard.Encoder.encodeWriter(w, try encodePng(arena, .dark));
    try w.writeAll(
        \\");
        \\  }
        \\}
        \\
    );
}

const side = 160;

/// The colors of a tile, by the index that its pixels hold.
const Palette = struct {
    colors: [32][3]u8,
    alphas: [32]u8,
    len: u8,

    fn init(theme: Theme) Palette {
        const most: u8 = @round(theme.intensity() * 255);
        var palette: Palette = .{ .colors = undefined, .alphas = undefined, .len = 0 };
        switch (theme) {
            .light => for (0..most + 1) |alpha| palette.add(.{ 0x1b, 0x26, 0x2c }, @intCast(alpha)),
            .dark => for ([_]u8{ 0x00, 0xff }) |grey| {
                for (0..most + 1) |alpha| palette.add(@splat(grey), @intCast(alpha));
            },
        }
        return palette;
    }

    fn add(palette: *Palette, color: [3]u8, alpha: u8) void {
        palette.colors[palette.len] = color;
        palette.alphas[palette.len] = alpha;
        palette.len += 1;
    }
};

/// Fills `pixels` with the index of each pixel in the palette of `theme`.
fn grain(theme: Theme, pixels: *[side * side]u8) void {
    const strength = theme.intensity() * 255;
    const most: u8 = @round(strength);
    var seed: u32 = 0x51a7e;
    for (pixels) |*pixel| {
        const first = next(&seed);
        const n = first * 0.65 + next(&seed) * 0.35;
        pixel.* = switch (theme) {
            .light => @round((1 - n) * strength),
            .dark => @as(u8, @round(@abs(n - 0.5) * 2 * strength)) + if (n > 0.5) most + 1 else 0,
        };
    }
}

/// The next number of the generator, from 0 up to 1.
fn next(seed: *u32) f32 {
    seed.* = seed.* *% 1_664_525 +% 1_013_904_223;
    return @as(f32, @floatFromInt(seed.*)) / 4_294_967_296;
}

fn encodePng(arena: std.mem.Allocator, theme: Theme) ![]u8 {
    var pixels: [side * side]u8 = undefined;
    grain(theme, &pixels);
    const palette: Palette = .init(theme);

    var packed_rows: Io.Writer.Allocating = try .initCapacity(arena, side * side);
    const window = try arena.alloc(u8, std.compress.flate.max_window_len);
    var compress: std.compress.flate.Compress = try .init(&packed_rows.writer, window, .zlib, .best);
    var rows = std.mem.window(u8, &pixels, side, side);
    while (rows.next()) |row| {
        try compress.writer.writeByte(0); // Filter type `None`.
        try compress.writer.writeAll(row);
    }
    try compress.finish();

    var png: Io.Writer.Allocating = .init(arena);
    const w = &png.writer;
    try w.writeAll("\x89PNG\r\n\x1a\n");
    var header: [13]u8 = undefined;
    std.mem.writeInt(u32, header[0..4], side, .big);
    std.mem.writeInt(u32, header[4..8], side, .big);
    header[8..].* = .{ 8, 3, 0, 0, 0 }; // 8 bits, indexed, no interlace.
    try writeChunk(w, "IHDR", &header);
    try writeChunk(w, "PLTE", @ptrCast(palette.colors[0..palette.len]));
    try writeChunk(w, "tRNS", palette.alphas[0..palette.len]);
    try writeChunk(w, "IDAT", packed_rows.written());
    try writeChunk(w, "IEND", "");
    return png.written();
}

fn writeChunk(w: *Io.Writer, name: *const [4]u8, data: []const u8) Io.Writer.Error!void {
    var crc: std.hash.Crc32 = .init();
    crc.update(name);
    crc.update(data);
    try w.writeInt(u32, @intCast(data.len), .big);
    try w.writeAll(name);
    try w.writeAll(data);
    try w.writeInt(u32, crc.final(), .big);
}

test "the committed sheet holds the grain that this makes" {
    const testing = std.testing;
    var arena_state: std.heap.ArenaAllocator = .init(testing.allocator);
    defer arena_state.deinit();
    const arena = arena_state.allocator();
    var urls = std.mem.splitSequence(u8, @embedFile("grain.css"), "base64,");
    _ = urls.first();
    for ([_]Theme{ .light, .dark }) |theme| {
        const rest = urls.next().?;
        const text = rest[0..std.mem.findScalar(u8, rest, '"').?];
        const decoder = std.base64.standard.Decoder;
        const png = try arena.alloc(u8, try decoder.calcSizeForSlice(text));
        try decoder.decode(png, text);

        var pixels: [side * side]u8 = undefined;
        grain(theme, &pixels);
        const palette: Palette = .init(theme);
        var chunks: Io.Reader = .fixed(png[8..]);
        while (true) {
            const len = try chunks.takeInt(u32, .big);
            const name = try chunks.takeArray(4);
            const data = try chunks.take(len);
            _ = try chunks.takeInt(u32, .big);
            if (std.mem.eql(u8, name, "PLTE")) try testing.expectEqualSlices(u8, @ptrCast(palette.colors[0..palette.len]), data);
            if (std.mem.eql(u8, name, "tRNS")) try testing.expectEqualSlices(u8, palette.alphas[0..palette.len], data);
            if (std.mem.eql(u8, name, "IEND")) break;
            if (!std.mem.eql(u8, name, "IDAT")) continue;
            var input: Io.Reader = .fixed(data);
            const window = try arena.alloc(u8, std.compress.flate.max_window_len);
            var decompress: std.compress.flate.Decompress = .init(&input, .zlib, window);
            var rows = std.mem.window(u8, &pixels, side, side);
            while (rows.next()) |row| {
                try testing.expectEqual(0, try decompress.reader.takeByte());
                try testing.expectEqualSlices(u8, row, try decompress.reader.take(side));
            }
        }
    }
}

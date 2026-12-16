//! Proves that zui reads every Meniscus sheet whole: a window of zui's
//! testing backend takes the sheet, with its imports in place, and drops
//! no rule, declaration or at-rule of it.

const std = @import("std");
const zui = @import("zui");
const meniscus = @import("meniscus");

const Files = struct {
    pub fn embed(comptime path: []const u8) [:0]const u8 {
        return meniscus.embed(path);
    }
};

/// One element of each material and control, so that the sheet's rules
/// match something.
const Page = struct {
    pub const Props = struct {};

    pub fn render(_: *Page, ui: *zui.Ui, _: Props) !void {
        const root = ui.open(.{ .classes = comptime &.{ .named("wallpaper"), .named("type-ui") }, .width = .fill, .height = .fill });
        defer ui.close(root);
        const glass = ui.open(.{ .classes = comptime &.{.named("glass")}, .width = .fill, .height = .fill, .gap = 8 });
        defer ui.close(glass);
        inline for (.{ "glass-utility", "paper", "well", "frost", "frost-dark", "droplet", "tool", "field", "segments", "segment", "chip", "menu-item", "row", "badge", "avatar" }) |name| {
            const node = ui.open(.{ .classes = comptime &.{.named(name)} });
            ui.write(name, .{});
            ui.close(node);
        }
    }
};

test "zui reads every sheet with no error, in light and in dark" {
    const gpa = std.testing.allocator;
    const sheet = comptime zui.css.imports.embed(Files, meniscus.entry);
    var harness: zui.testing.Harness = .init(gpa, std.testing.io, .{});
    defer harness.deinit();
    const page = try harness.openWindow(Page, .{}, .{ .sheet = sheet });
    for ([_]zui.css.query.Preferences.Choice{ .{ .color_scheme = .light }, .{ .color_scheme = .dark }, .{ .is_transparency_reduced = true }, .{ .contrast = .more } }) |choice| {
        page.window.setPreferences(choice);
        try page.settle();
        const diagnostics = page.window.core.sheetDiagnostics();
        for (diagnostics.errors) |dropped| std.log.err("meniscus.css:{f}", .{diagnostics.fmt(dropped)});
        try std.testing.expectEqual(0, diagnostics.errors.len);
    }
    try page.expectText("droplet");
}

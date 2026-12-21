//! Meniscus, a design language in standard CSS: tokens as custom
//! properties, materials, type, controls and motion, in light and dark.
//! `meniscus.css` imports the other sheets under `sheets/`.
//!
//! A program embeds them at build time with `zui.css.imports.embed`, through
//! a `Files` namespace that passes paths under `meniscus/` to `embed`:
//!
//!     const Files = struct {
//!         pub fn embed(comptime path: []const u8) [:0]const u8 {
//!             if (comptime std.mem.cutPrefix(u8, path, "meniscus/")) |rest| return meniscus.embed(rest);
//!             return @embedFile(path);
//!         }
//!     };
//!     const sheet = zui.css.imports.embed(Files, "app.css");
//!
//! with `@import "meniscus/meniscus.css";` at the head of `app.css`.

/// The sheet that imports every other, as a path that `embed` takes.
pub const entry = "meniscus.css";

/// The text of the sheet at `path` under `sheets/`, such as `tokens.css`.
/// A path that names no sheet is a compile error.
pub fn embed(comptime path: []const u8) [:0]const u8 {
    return @embedFile("sheets/" ++ path);
}

test embed {
    const std = @import("std");
    try std.testing.expect(std.mem.find(u8, embed(entry), "@import \"tokens.css\";") != null);
}

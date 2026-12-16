//! Meniscus, a design language, as standard CSS that zui compiles: its
//! tokens as custom properties, its materials, type, controls and motion,
//! in light and dark. The sheets are under `sheets/`, and `meniscus.css`
//! imports the others.
//!
//! A program takes them at build time with `zui.css.imports.embed`, whose
//! `Files` namespace hands the paths it does not hold to `embed` here, as
//! `src/css/imports.zig` of zui writes a `Files` namespace:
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
/// A path that names no sheet is a compile error, as `@embedFile` makes it.
pub fn embed(comptime path: []const u8) [:0]const u8 {
    return @embedFile("sheets/" ++ path);
}

test embed {
    const std = @import("std");
    try std.testing.expect(std.mem.indexOf(u8, embed(entry), "@import \"tokens.css\";") != null);
}

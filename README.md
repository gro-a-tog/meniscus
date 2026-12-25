# meniscus

The Meniscus design language, written as standard CSS for the CSS engine
of [zui](https://github.com/gro-a-tog/zui), a GUI toolkit for Zig. The
sheets define the language's tokens as custom properties, and its
materials, type, controls and motion, in light and dark.

A zui program compiles the sheets into itself at build time and styles its
elements with the classes they define.
[Akroma](https://github.com/gro-a-tog/akroma) is built with it.

meniscus follows Zig master. This version is tested with 0.18.0-dev.1936
([x86_64 Linux](https://ziglang.org/builds/zig-x86_64-linux-0.18.0-dev.1936+475c4cee8.tar.xz)),
the newest build on ziglang.org on 2026-12-22. Builds from
0.18.0-dev.1977 on renamed `std.lang.assert`, so zui, and so meniscus, does
not build with them yet. A program that takes meniscus also takes zui, as
[Install](#install) shows.

## Features

- **Glass.** The window's own surface, tinted with the accent and blurred.
  Utility glass is a wash for a sidebar or a list, laid on the window's
  glass with no second blur.
- **Paper.** Opaque, warm surfaces for what you read or work in, lifted by
  a shadow.
- **The droplet.** The button for the one main action of a view, in a tone
  of the accent.
- **Frost.** Menus and popovers, translucent and blurred. Dark frost is a
  tooltip.
- **Controls.** Tool buttons, text fields, segmented controls, chips, menu
  items, list rows, count badges and avatars.
- **Tokens.** The colors, shadows, radii, spacing and type sizes are
  custom properties. Setting `--accent` recolors everything that derives
  from it.
- **Preferences.** Dark mode, reduced transparency, high contrast and
  reduced motion, through media queries.

## Install

```sh
zig fetch --save git+https://github.com/gro-a-tog/zui#<commit>
zig fetch --save git+https://github.com/gro-a-tog/meniscus#<commit>
```

```zig
// build.zig
const zui = b.dependencyCanonical("zui", .{ .target = target, .optimize = optimize });
exe.root_module.addImport("zui", zui.module("zui"));
exe.root_module.addImport("native", zui.module("native"));
const meniscus = b.dependency("meniscus", .{});
exe.root_module.addImport("meniscus", meniscus.module("meniscus"));
```

meniscus takes zui too, for its own test. `dependencyCanonical` makes your
options for zui count there as well, since Zig refuses one package with two
sets of options. Use the commit of zui that meniscus pins in its
`build.zig.zon`.

The module `meniscus` imports nothing and links nothing. It hands your
program the text of the sheets.

## Usage

Import the sheets at the head of your program's own sheet. Then style your
elements with the classes the sheets define, and read the tokens with
`var()`:

```css
/* app.css */
@import "meniscus/meniscus.css";

.shell {
  color: var(--ink);
}
```

Compile the sheet at build time with `zui.css.imports.embed`. Its `Files`
namespace sends the paths under `meniscus/` to this package, and the rest
to your source directory:

```zig
const std = @import("std");
const zui = @import("zui");
const meniscus = @import("meniscus");

const Files = struct {
    pub fn embed(comptime path: []const u8) [:0]const u8 {
        if (comptime std.mem.cutPrefix(u8, path, "meniscus/")) |rest| return meniscus.embed(rest);
        return @embedFile(path);
    }
};
const sheet = zui.css.imports.embed(Files, "app.css");
```

Hand the sheet to a window, and give elements the classes:

```zig
try window.content.setSheet(sheet, null);
```

```zig
const root = ui.open(.{ .classes = comptime &.{ .named("wallpaper"), .named("type-ui") }, .width = .fill, .height = .fill });
defer ui.close(root);
```

`meniscus.css` imports the whole language. To take one part, import one of
the sheets it imports, such as `meniscus/tokens.css`.
`meniscus.embed(path)` returns the text of the sheet at `path` under
`src/sheets/`, and a path that names no sheet is a compile error.

## The sheets

| Sheet | What it defines |
|---|---|
| `meniscus.css` | Imports the others, in the order below. |
| `tokens.css` | The colors, shadows, radii, spacing, fonts and type sizes as custom properties on `:root`, with the dark values and the solid fallbacks for reduced transparency and high contrast. |
| `motion.css` | Durations, easings and the release spring as custom properties, the fades of fills, and the press of `.droplet` and `.tool`. Under reduced motion nothing moves. |
| `materials.css` | `.wallpaper`, `.glass`, `.glass-utility`, `.line-start`, `.line-end`, `.line-top`, `.line-bottom`, `.paper`, `.paper-empty`, `.well`, `.frost`, `.frost-dark`, `.scrim`. |
| `type.css` | `.type-ui`, the sizes `.type-page-title`, `.type-title`, `.type-body`, `.type-small`, `.type-caption`, `.type-micro` and `.type-code`, the list label `.type-section`, the inks `.type-secondary`, `.type-tertiary`, `.type-accent` and `.type-danger`, the weight `.type-strong`, and `.type-numeric`, figures of one width for a time or a count. |
| `controls.css` | `.droplet` with `.danger`, `.neutral`, `.large` and `.circle`. `.tool` with `.on`, `.well`, `.icon`, `.edged` and `.destructive`. `.field` with `.invalid`. `.segments`, and `.segment` with `.on`. `.chip` with `.on`. `.menu-item` with `.destructive`, and `.menu-separator`. `.row` with `.selected`. `.badge` with `.highlight`. `.avatar` with `.tint-0` to `.tint-7`. |

The UI typeface is Inter, which zui embeds, at 14 px with a line height of
1.45. Code uses IBM Plex Mono, with DejaVu Sans Mono and `monospace` as
fallbacks.

## Preferences

| Media query | What changes |
|---|---|
| `prefers-color-scheme: dark` | The tokens take their dark values. |
| `prefers-reduced-transparency: reduce` | Glass and frost turn solid and lose their blur. |
| `prefers-contrast: more` | Glass and frost turn solid and lose their blur, and paper and lines get a 1 px edge of the strongest ink. |
| `prefers-reduced-motion: reduce` | Controls do not press or fade. Changes apply at once. |

## Sources

The values come from the
[Meniscus design language](https://github.com/retblast/rshell/blob/main/docs/design/meniscus/meniscus-design-language.md)
document, working draft v0.5 of 12 December 2026, in the rshell
repository, and from a newer mockup of the language, "rcodE & rterm ·
Meniscus", which is not public. Where the two differ, the sheets take the
mockup's values. Comments in the sheets cite the document's sections by
number.

The dark theme is this package's own proposal, since neither source
designs one, and `src/sheets/tokens.css` says so. Paper turns a warm
charcoal, glass tints dark, and the inks lighten to keep their contrast. The
accent keeps its hue. Where it fills, it turns deeper and more saturated,
and where it draws a ring or a border, it turns lighter.
`drafts/dark-accent.html` is the page on which the dark accent was chosen.

## Build and test

| Command | What it does |
|---|---|
| `zig build test` | Checks that the module embeds its sheets. Then it opens a window of zui's test harness with the whole sheet, in light, dark, reduced transparency and high contrast, and fails on any rule, declaration or at-rule that zui drops. The harness needs no display. |

The first run fetches zui. To test against your own checkout of it, add
`--fork=../zui`.

## License

MIT. See [LICENSE](LICENSE).

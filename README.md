# meniscus

The Meniscus design language, written as standard CSS for the CSS engine
of [zui](https://github.com/gro-a-tog/zui), a GUI toolkit for Zig. The
sheets define the language's tokens as custom properties, and its
materials, type, controls and motion, in light and dark.

A zui program compiles the sheets into itself at build time and styles its
elements with the classes they define.
[Akroma](https://github.com/gro-a-tog/akroma) is built with it.

meniscus follows Zig master. This version is tested with 0.18.0-dev.2036
([x86_64 Linux](https://ziglang.org/builds/zig-x86_64-linux-0.18.0-dev.2036+f914f9f60.tar.xz)),
the newest build on ziglang.org on 2026-12-29, and needs that build or a
newer one. A program that takes meniscus also takes zui, as
[Install](#install) shows.

## Features

- **Glass.** The window's own surface, tinted with the accent and blurred.
  Utility glass is a wash for a sidebar or a list, laid on the window's
  glass with no second blur. Glass bars anchor header and footer chrome.
- **Paper and River Slate.** Opaque surfaces for what you read or work in,
  lifted by a shadow, with River Slate and its mineral grain as the default
  paper, warm sand (`.paper-sand`) and empty-state paper (`.paper-empty`).
- **Pebble, droplet, widget and well.** Tactile raised/selected/toned
  `.pebble` buttons with nested `.face` highlights, `.droplet` primary
  actions, flush tinted `.widget` status stadium pills and raised sea-glass
  `.well` Pebble containers. The light on a control follows the pointer,
  and a press tilts the control at the point pressed.
- **Frost and overlays.** Menus, alerts, popovers and panels (`.frost`,
  `.frost-see-through`, `.panel`, `.frost-dark`, `.scrim`), plus `.osd`,
  `.tooltip`, `.toast`, `.dock-tile`, `.drag-rail` and `.drag-card`. A
  popover with `.nub` points at the control that opened it.
- **Controls.** Tool buttons, sliders, level and loading bars, switches,
  toggle rows, text fields, segmented controls, chips, menu items, list
  rows, folder and grouped tabs, calendar grids, count badges and avatars.
  A folder's selected tab and its panel are one outline.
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
| `grain.css` | The grain of River Slate as `--paper-grain`, one tile for the light and one for the dark. `tools/grain.zig` writes this sheet. |
| `tokens.css` | The colors (including River Slate and 8 accent presets), shadows, radii, spacing, fonts and type sizes as custom properties on `:root`, with dark values and solid fallbacks for reduced transparency and high contrast (in both light and dark). |
| `motion.css` | Durations, easings, critically damped press/switch springs and the underdamped fluid slider spring as custom properties, fill fades, press feedback and overlay/loading keyframes. `--light-x` and `--light-y` are where the light stands over a control, from 0 to 1. `--press-depth`, `--press-turn` and `--press-lean` say how a press tilts it. Under reduced motion nothing moves. |
| `materials.css` | `.wallpaper`, `.glass`, `.glass-utility`, `.glass-bar`, `.line-start`, `.line-end`, `.line-top`, `.line-bottom`, `.paper`, `.paper-sand`, `.paper-empty`, `.well` (with `.interactive`, `.well-header`, `.well-title`, `.well-value`), `.frost` (with `.alert`), `.frost-see-through`, `.panel` (with `.pressable`), `.frost-dark`, `.nub` on a frost (with `.below`, and `--nub-at` for the place of its tip), `.scrim`, `.drag-rail`, `.drag-card`. |
| `type.css` | `.type-ui`, `.type-serif`, `.type-emoji`, `.type-tabular`, the sizes `.type-hero`, `.type-page-title`, `.type-title`, `.type-heading`, `.type-body`, `.type-toast-summary`, `.type-small`, `.type-caption`, `.type-micro` and `.type-code`, the list label `.type-section`, the inks `.type-secondary`, `.type-tertiary`, `.type-glass`, `.type-glass-secondary`, `.type-inverse`, `.type-accent`, `.type-danger`, `.type-success` and `.type-warning`, and the weights `.type-medium` and `.type-strong`. |
| `controls.css` | `.pebble` (with `.circle`, `.rounded`, `.chip`, `.raised`, `.selected`, `.accent`, `.neutral`, `.danger`, `.tone-slate`..`.tone-graphite` and nested `.face`). `.droplet` (with `.danger`, `.neutral`, `.large`, `.small` and `.circle`). `.tool` (with `.on`, `.well`, `.icon`, `.edged` and `.destructive`). `.widget` (with `.compact` and `.widget-meta`). `.slider`, `.level`, `.loading-bar`, `.switch`, `.toggle-row`. `.field` (with `.invalid`). `.segments`, `.segment` (with `.on`), `.chip` (with `.on`). `.menu-item` (with `.destructive`), `.menu-separator`. `.row` (with `.selected`, `.tile`, `.passive`, `.row-secondary`, `.row-trailing`). `.tab-strip`, `.tab` (with `.selected`), `.tab-panel`, `.tab-group`, `.tab-pane`, `.tab-separator`, `.tab-close`, `.terminal`. `.osd` (with `.accent`, `.danger`), `.tooltip`, `.toast` (with `.toast-app`, `.toast-summary`, `.toast-body`, `.toast-actions`). `.dock-tile`, `.dock-dot`. `.calendar-grid`, `.calendar-weekday`, `.calendar-day` (with `.today`, `.selected`), `.calendar-dot`. `.badge` (with `.highlight`). `.avatar` (with `.tint-0` to `.tint-7`). |

The UI typeface is Inter, which zui embeds, at 14 px with a line height of
1.45. Code uses IBM Plex Mono, with DejaVu Sans Mono and `monospace` as
fallbacks.

## Preferences

| Media query | What changes |
|---|---|
| `prefers-color-scheme: dark` | The tokens take their dark values. |
| `prefers-reduced-transparency: reduce` | Glass and frost turn solid and lose their blur, in both light and dark. |
| `prefers-contrast: more` | Glass and frost turn solid and lose their blur, and paper and lines get a 1 px edge of the darkest ink, in both light and dark. Paper has no grain, the light stays at rest and a press does not tilt. |
| `prefers-reduced-motion: reduce` | Controls do not press or fade, the light stays at rest, and overlays crossfade in place over 120 ms. |

## Sources

The values come from [retblast/meniscus](https://github.com/retblast/meniscus),
the canonical Meniscus design system repository: River Slate, Sea Glass optics,
Pebble/Widget/Well primitives, folder and grouped tabs, overlays, critically
damped press and switch springs, and the underdamped fluid slider spring.
The earlier [rshell working draft](https://github.com/retblast/rshell/blob/main/docs/design/meniscus/meniscus-design-language.md)
(v0.5, 12 December 2026) and the "rcodE & rterm · Meniscus" mockup provided the
initial values. Where the draft and `retblast/meniscus` differ, the sheets
follow `retblast/meniscus`.

The dark theme derives from the same design system: paper turns a dark River
Slate, glass tints dark, and the inks lighten to keep their contrast. The
accent keeps its hue. Where it fills, it turns deeper and more saturated, and
where it draws a ring or a border, it turns lighter. `drafts/dark-accent.html`
is the page on which the original dark accent was chosen.

## Where the sheets differ from the source

- A press keeps the point pressed under the pointer. In `retblast/meniscus` a
  fixed hit box surrounds the face that tilts. In CSS the face is the hit box,
  and a corner that tilted away from the pointer would end the press.
- In the dark, the light at the pointer is about half as strong as the light at
  rest. White light takes contrast from white text, and at this strength a text
  under the pointer reads as well as before.
- The turn of a press needs the width of the control, which a sheet cannot
  read. It fits a button of about 100 px and a row of about 280 px. Set
  `--press-turn` on others: 960deg over the width in px, and 14deg at most.

## Limitations

Standard CSS and zui's engine cannot express every part of `retblast/meniscus`
1:1. These parts are out of scope for static stylesheets:

- Dynamic backdrop WCAG contrast solving against live desktop imagery.
- `meniscus_material_manager_v1` compositor optical stacking, bevel refraction
  and chromatic fringe.
- Live velocity-carrying spring interrupts and multi-spring fluid caustic or
  pinch overlays.
- Output beyond 8-bit sRGB.

## Build and test

| Command | What it does |
|---|---|
| `zig build test` | Checks that the module embeds its sheets. Then it opens a window of zui's test harness with the whole sheet, in light, dark, reduced transparency, high contrast and reduced motion, and fails on any rule, declaration or at-rule that zui drops. It also checks that `grain.css` holds the pixels that `tools/grain.zig` makes. The harness needs no display. |
| `zig build grain` | Writes `src/sheets/grain.css` again. |

The first run fetches zui. To test against your own checkout of it, add
`--fork=../zui`.

## License

MIT. See [LICENSE](LICENSE).

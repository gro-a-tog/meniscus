# meniscus

Meniscus, a design language, written as standard CSS for zui's engine:
its tokens as custom properties, its materials (glass, paper, the droplet
and frost), its type, controls and motion, in light and dark.

Its sources are the owner's mockup "rcodE & rterm · Meniscus" and the
design document at
<https://github.com/retblast/rshell/tree/main/docs/design/meniscus>
(working draft v0.5, 12 December 2026). Where the two differ, the mockup
wins. Neither designs a dark theme, so the dark values here are this
package's proposal, and `src/sheets/tokens.css` says so.

## The sheets

| Sheet | What it holds |
|---|---|
| `meniscus.css` | Imports the others, in the order below. |
| `tokens.css` | Every color, shadow, radius, space and type size as a custom property on `:root`, with the dark proposal and the solid fallbacks of reduced transparency and high contrast. |
| `motion.css` | Durations, easings and the release spring, the fades of fills and the press. Under reduced motion nothing moves. |
| `materials.css` | `.wallpaper`, `.glass`, `.glass-utility`, `.line-*`, `.paper`, `.paper-empty`, `.well`, `.frost`, `.frost-dark`, `.scrim`. |
| `type.css` | `.type-ui` and the sizes, weights and inks of text. |
| `controls.css` | `.droplet` (with `.danger`, `.neutral`, `.large`, `.circle`), `.tool` (with `.on`, `.icon`, `.edged`, `.destructive`), `.field`, `.segments` and `.segment`, `.chip`, `.menu-item`, `.menu-separator`, `.row` (with `.selected`), `.badge` (with `.highlight`), `.avatar` (with `.tint-0` to `.tint-7`). |

## Taking it

A zui program takes the package by path in its `build.zig.zon`, imports the
module `meniscus`, and compiles the sheets at build time with
`zui.css.imports.embed`, handing it a `Files` namespace that sends the
paths under `meniscus/` here:

```zig
const Files = struct {
    pub fn embed(comptime path: []const u8) [:0]const u8 {
        if (comptime std.mem.cutPrefix(u8, path, "meniscus/")) |rest| return meniscus.embed(rest);
        return @embedFile(path);
    }
};
const sheet = zui.css.imports.embed(Files, "app.css");
```

with `@import "meniscus/meniscus.css";` at the head of `app.css`. The
program's own sheet then styles its elements with these classes and reads
the tokens with `var()`. Setting `--accent` changes every color that
follows from it.

## Proof

`zig build test` opens a window of zui's testing backend with the whole
sheet, in light, dark, reduced transparency and high contrast, and fails
on any rule, declaration or at-rule that zui drops.

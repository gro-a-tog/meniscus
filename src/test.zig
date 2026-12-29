//! Checks that zui reads every Meniscus sheet, imports included, without
//! dropping a rule, declaration or at-rule.

const std = @import("std");
const zui = @import("zui");
const meniscus = @import("meniscus");

const Files = struct {
    pub fn embed(comptime path: []const u8) [:0]const u8 {
        return meniscus.embed(path);
    }
};

fn emitOne(ui: *zui.Ui, comptime name: []const u8) void {
    const node = ui.open(.{ .classes = comptime &.{.named(name)} });
    ui.write(name, .{});
    ui.close(node);
}

fn emitTwo(ui: *zui.Ui, comptime a: []const u8, comptime b: []const u8, label: []const u8) void {
    const node = ui.open(.{ .classes = comptime &.{ .named(a), .named(b) } });
    ui.write(label, .{});
    ui.close(node);
}

/// One element of each material, type, and control class (plus key modifier
/// combinations) so that the sheets' rules match something.
const Page = struct {
    pub const Props = struct {};

    pub fn render(_: *Page, ui: *zui.Ui, _: Props) !void {
        const root = ui.open(.{ .classes = comptime &.{ .named("wallpaper"), .named("type-ui") }, .width = .fill, .height = .fill });
        defer ui.close(root);
        const glass = ui.open(.{ .classes = comptime &.{.named("glass")}, .width = .fill, .height = .fill, .gap = 8 });
        defer ui.close(glass);

        inline for (.{
            "glass-utility",
            "glass-bar",
            "paper",
            "paper-sand",
            "paper-empty",
            "frost",
            "frost-see-through",
            "frost-dark",
            "scrim",
            "drag-rail",
            "drag-card",
            "field",
            "segments",
            "segment",
            "chip",
            "menu-item",
            "menu-separator",
            "row",
            "toggle-row",
            "badge",
            "avatar",
            "osd",
            "tooltip",
            "toast",
            "toast-app",
            "toast-summary",
            "toast-body",
            "toast-actions",
            "dock-tile",
            "dock-dot",
            "calendar-grid",
            "calendar-weekday",
            "calendar-day",
            "calendar-dot",
            "terminal",
            "tab-strip",
            "tab",
            "tab-panel",
            "tab-group",
            "tab-pane",
            "tab-separator",
            "tab-close",
            "type-page-title",
            "type-title",
            "type-body",
            "type-small",
            "type-caption",
            "type-micro",
            "type-code",
            "type-section",
            "type-secondary",
            "type-tertiary",
            "type-accent",
            "type-danger",
            "type-strong",
            "type-serif",
            "type-emoji",
            "type-tabular",
            "type-hero",
            "type-heading",
            "type-toast-summary",
            "type-medium",
            "type-glass",
            "type-glass-secondary",
            "type-inverse",
            "type-success",
            "type-warning",
        }) |name| {
            emitOne(ui, name);
        }

        // Well and nested well elements
        const well = ui.open(.{ .classes = comptime &.{ .named("well"), .named("interactive") } });
        const well_header = ui.open(.{ .classes = comptime &.{.named("well-header")} });
        emitOne(ui, "well-title");
        emitOne(ui, "well-value");
        ui.close(well_header);
        ui.close(well);

        // Frost alert and pressable panel
        emitTwo(ui, "frost", "alert", "frost-alert");
        emitTwo(ui, "panel", "pressable", "panel-pressable");

        // Pebble with modifiers, tones, and nested .face
        inline for (.{
            "circle",
            "rounded",
            "chip",
            "raised",
            "selected",
            "accent",
            "neutral",
            "danger",
            "tone-slate",
            "tone-ocean",
            "tone-sage",
            "tone-amber",
            "tone-rose",
            "tone-plum",
            "tone-graphite",
        }) |mod| {
            const p = ui.open(.{ .classes = comptime &.{ .named("pebble"), .named(mod) } });
            emitOne(ui, "face");
            ui.close(p);
        }

        // Droplet and modifiers
        inline for (.{ "large", "small", "circle", "neutral", "danger" }) |mod| {
            emitTwo(ui, "droplet", mod, mod);
        }
        emitOne(ui, "droplet");

        // Tool and modifiers
        inline for (.{ "on", "well", "icon", "edged", "destructive" }) |mod| {
            emitTwo(ui, "tool", mod, mod);
        }
        emitOne(ui, "tool");

        // Widget
        const widget = ui.open(.{ .classes = comptime &.{ .named("widget"), .named("compact") } });
        emitOne(ui, "widget-meta");
        ui.close(widget);

        // Slider, level, loading bar, switch
        const slider = ui.open(.{ .classes = comptime &.{.named("slider")} });
        emitOne(ui, "slider-track");
        emitOne(ui, "slider-fill");
        emitOne(ui, "slider-thumb");
        ui.close(slider);

        const level = ui.open(.{ .classes = comptime &.{.named("level")} });
        emitOne(ui, "level-fill");
        ui.close(level);

        const loading = ui.open(.{ .classes = comptime &.{.named("loading-bar")} });
        emitOne(ui, "loading-fill");
        ui.close(loading);

        const sw = ui.open(.{ .classes = comptime &.{.named("switch")} });
        emitOne(ui, "switch-knob");
        ui.close(sw);

        // Modifier variants for field, segment, chip, menu-item, row, tab, osd, calendar-day, badge, avatar
        emitTwo(ui, "field", "invalid", "field-invalid");
        emitTwo(ui, "segment", "on", "segment-on");
        emitTwo(ui, "chip", "on", "chip-on");
        emitTwo(ui, "menu-item", "destructive", "menu-item-destructive");
        const row = ui.open(.{ .classes = comptime &.{ .named("row"), .named("selected"), .named("tile"), .named("passive") } });
        emitOne(ui, "row-secondary");
        emitOne(ui, "row-trailing");
        ui.close(row);
        const strip = ui.open(.{ .classes = comptime &.{.named("tab-strip")} });
        emitTwo(ui, "tab", "selected", "tab-selected");
        emitOne(ui, "tab");
        emitTwo(ui, "tab", "selected", "tab-selected-later");
        ui.close(strip);
        emitOne(ui, "tab-panel");
        emitTwo(ui, "frost", "nub", "nub");
        const below = ui.open(.{ .classes = comptime &.{ .named("frost-dark"), .named("nub"), .named("below") } });
        ui.close(below);
        emitTwo(ui, "osd", "accent", "osd-accent");
        emitTwo(ui, "osd", "danger", "osd-danger");
        const day = ui.open(.{ .classes = comptime &.{ .named("calendar-day"), .named("today"), .named("selected") } });
        ui.write("calendar-day-today", .{});
        ui.close(day);
        emitTwo(ui, "badge", "highlight", "badge-highlight");
        emitTwo(ui, "avatar", "tint-0", "avatar-tint-0");
    }
};

test "zui reads every sheet with no error across all preference combinations" {
    const gpa = std.testing.allocator;
    const sheet = comptime zui.css.imports.embed(Files, meniscus.entry);
    var harness: zui.testing.Harness = .init(gpa, std.testing.io, .{});
    defer harness.deinit();
    const page = try harness.openWindow(Page, .{}, .{ .sheet = sheet });
    for ([_]zui.css.query.Preferences.Choice{
        .{ .color_scheme = .light },
        .{ .color_scheme = .dark },
        .{ .color_scheme = .light, .is_transparency_reduced = true },
        .{ .color_scheme = .dark, .is_transparency_reduced = true },
        .{ .color_scheme = .light, .contrast = .more },
        .{ .color_scheme = .dark, .contrast = .more },
        .{ .is_motion_reduced = true },
    }) |choice| {
        page.window.setPreferences(choice);
        try page.settle();
        const diagnostics = page.window.core.sheetDiagnostics();
        for (diagnostics.errors) |dropped| std.log.err("meniscus.css:{f}", .{diagnostics.fmt(dropped)});
        try std.testing.expectEqual(0, diagnostics.errors.len);
    }
    try page.expectText("droplet");
}

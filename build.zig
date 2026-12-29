//! Builds the `meniscus` module of sheets, and a `test` step that checks
//! that zui reads every sheet without error. zui is a lazy dependency,
//! fetched only for that step. The `grain` step writes the sheet of River
//! Slate's grain again.

const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const meniscus = b.addModule("meniscus", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    const test_step = b.step("test", "Prove that zui reads every sheet with no error");
    test_step.dependOn(&b.addRunArtifact(b.addTest(.{ .root_module = meniscus })).step);

    const grain = b.createModule(.{
        .root_source_file = b.path("tools/grain.zig"),
        .target = b.graph.host,
        .optimize = optimize,
    });
    grain.addAnonymousImport("grain.css", .{ .root_source_file = b.path("src/sheets/grain.css") });
    test_step.dependOn(&b.addRunArtifact(b.addTest(.{ .name = "grain", .root_module = grain })).step);
    const make = b.addRunArtifact(b.addExecutable(.{ .name = "grain", .root_module = grain }));
    const write = b.addUpdateSourceFiles();
    write.addCopyFileToSource(make.addOutputFileArg("grain.css"), "src/sheets/grain.css");
    b.step("grain", "Write src/sheets/grain.css, the grain of River Slate").dependOn(&write.step);

    const zui = b.lazyDependency("zui", .{ .target = target, .optimize = optimize }) orelse return;
    const sheets = b.addTest(.{
        .name = "sheets",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/test.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "zui", .module = zui.module("zui") },
                .{ .name = "meniscus", .module = meniscus },
            },
        }),
    });
    test_step.dependOn(&b.addRunArtifact(sheets).step);
}

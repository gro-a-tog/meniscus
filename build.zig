//! Builds the module `meniscus`, which holds the Meniscus sheets for a zui
//! program to compile, and the step `test`, which proves that zui reads
//! every sheet with no error. zui is a lazy dependency, fetched only for
//! that step, so a program that takes the sheets builds none of zui's
//! build script for them.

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

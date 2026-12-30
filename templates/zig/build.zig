const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const lib = b.addModule("sampleapp", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    const root = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    root.addImport("app", lib);
    b.installArtifact(b.addExecutable(.{ .name = "sampleapp", .root_module = root }));
    const tests = b.addRunArtifact(b.addTest(.{ .root_module = lib }));
    b.step("test", "Run tests").dependOn(&tests.step);
}

const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const root_module = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });

    const exe = b.addExecutable(.{
        .name = "aoc2026",
        .root_module = root_module,
    });
    b.installArtifact(exe);

    const run_step = b.step("run", "");
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);
    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const tests = b.addTest(.{
        .root_module = root_module,
    });
    const run_tests = b.addRunArtifact(tests);

    const test_step = b.step("test", "");
    test_step.dependOn(&run_tests.step);

    const check_step = b.step("check", "");
    const exe_check = b.addExecutable(.{
        .name = "aoc2026",
        .root_module = root_module,
    });
    check_step.dependOn(&exe_check.step);

    const test_check = b.addTest(.{
        .root_module = root_module,
    });
    check_step.dependOn(&test_check.step);
}

const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // Core library module
    const mod = b.addModule("kage", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
    });

    // CLI executable
    const exe = b.addExecutable(.{
        .name = "kage",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "kage", .module = mod },
            },
        }),
    });
    exe.use_llvm = true;
    b.installArtifact(exe);

    // Step: "zig build run -- [args]"
    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const run_step = b.step("run", "Run kage");
    run_step.dependOn(&run_cmd.step);

    // Step: "zig build test"
    const mod_tests = b.addTest(.{
        .root_module = mod,
    });
    mod_tests.use_llvm = true;

    const run_mod_tests = b.addRunArtifact(mod_tests);
    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_mod_tests.step);

    // Step: "zig build build-test" (compiles test binary to zig-out/bin/test for VS Code LLDB)
    const install_test = b.addInstallArtifact(mod_tests, .{
        .dest_sub_path = "test",
    });
    const build_test_step = b.step("build-test", "Compile test executable without running");
    build_test_step.dependOn(&install_test.step);

    // Step: "zig build check" (fast syntax & type check without code generation)
    const check_exe = b.addExecutable(.{
        .name = "check",
        .root_module = exe.root_module,
    });
    const check_step = b.step("check", "Fast compiler syntax check");
    check_step.dependOn(&check_exe.step);
}

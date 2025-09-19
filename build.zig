const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const is_release = switch (optimize) {
        .ReleaseSafe, .ReleaseFast, .ReleaseSmall => true,
        else => false,
    };
    const profile_dir = if (is_release) "release" else "debug";

    const cargo_build = b.addSystemCommand(&[_][]const u8{ "cargo", "build" });
    cargo_build.addArgs(&.{ "--manifest-path", b.path("vendor/openmls-ffi/Cargo.toml").getPath(b) });
    if (is_release) cargo_build.addArg("--release");

    const ffi_lib_dir = b.pathJoin(&.{ "vendor", "openmls-ffi", "target", profile_dir });

    const lib_module = b.createModule(.{
        .root_source_file = b.path("src/lib.zig"),
        .target = target,
        .optimize = optimize,
    });
    lib_module.addIncludePath(b.path("vendor/openmls-ffi/include"));

    const lib = b.addLibrary(.{
        .name = "nostr_mls",
        .root_module = lib_module,
        .linkage = .static,
    });
    lib.step.dependOn(&cargo_build.step);
    lib.addLibraryPath(b.path(ffi_lib_dir));
    lib.addRPath(b.path(ffi_lib_dir));
    lib.linkSystemLibrary("openmls_ffi");

    const install_lib = b.addInstallArtifact(lib, .{});
    b.getInstallStep().dependOn(&install_lib.step);

    const tests_module = b.createModule(.{
        .root_source_file = b.path("tests/openmls_ffi.zig"),
        .target = target,
        .optimize = optimize,
    });
    tests_module.addIncludePath(b.path("vendor/openmls-ffi/include"));

    const tests = b.addTest(.{
        .root_module = tests_module,
    });
    tests.step.dependOn(&cargo_build.step);
    tests.addLibraryPath(b.path(ffi_lib_dir));
    tests.addRPath(b.path(ffi_lib_dir));
    tests.linkSystemLibrary("openmls_ffi");

    const run_tests = b.addRunArtifact(tests);
    const test_step = b.step("test", "Run MLS integration tests");
    test_step.dependOn(&run_tests.step);
}

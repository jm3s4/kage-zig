const std = @import("std");

pub const PathError = error{
    EmptyPath,
    AbsolutePath,
    Backslash,
    PathTraversal,
    DotSegment,
    ControlCharacter,
    CRLFLineEnding,
};

/// Validates that a relative path stays within its directory root, uses forward
/// slashes, contains no backslashes, and strictly avoids '..' traversal.
pub fn validateRelativePath(path: []const u8) PathError!void {
    if (path.len == 0) return error.EmptyPath;
    if (path[0] == '/') return error.AbsolutePath;
    if (std.mem.indexOfScalar(u8, path, '\\') != null) return error.Backslash;
    if (std.mem.indexOf(u8, path, "\r\n") != null) return error.CRLFLineEnding;

    var segments = std.mem.splitScalar(u8, path, '/');
    while (segments.next()) |segment| {
        if (std.mem.eql(u8, segment, "..")) return error.PathTraversal;
        if (std.mem.eql(u8, segment, ".")) return error.DotSegment;
    }

    for (path) |c| {
        if (c <= 0x1F or c == 0x7F) return error.ControlCharacter;
    }
}

test "validateRelativePath detects invalid paths" {
    try std.testing.expectError(PathError.EmptyPath, validateRelativePath(""));
    try std.testing.expectError(PathError.AbsolutePath, validateRelativePath("/etc/passwd"));
    try std.testing.expectError(PathError.Backslash, validateRelativePath("services\\billing"));
    try std.testing.expectError(PathError.PathTraversal, validateRelativePath("../escape"));
    try std.testing.expectError(PathError.PathTraversal, validateRelativePath("services/../../root"));
    try std.testing.expectError(PathError.DotSegment, validateRelativePath("services/./billing"));
    try std.testing.expectError(PathError.ControlCharacter, validateRelativePath("services/\x00billing"));
    try std.testing.expectError(PathError.ControlCharacter, validateRelativePath("services/\x1Fbilling"));
    try std.testing.expectError(PathError.ControlCharacter, validateRelativePath("services/\x7Fbilling"));
    try std.testing.expectError(PathError.CRLFLineEnding, validateRelativePath("services/billing\r\nmanifest.json"));

    try validateRelativePath("services/billing/manifest.json");
    try validateRelativePath("runbook.md");
    try validateRelativePath("services/billing-v2");
    try validateRelativePath("file..json");
    try validateRelativePath("services/.config");
    try validateRelativePath("services//billing");
    try validateRelativePath("a/b/c.txt");
}

const std = @import("std");

const Collection = @This();

/// Validated identifier name of the collection.
name: []const u8,

/// Relative directory where collection entities reside (defaults to `name`).
dir: []const u8,

/// Relative path to a JSON Schema file (e.g. "schemas/service.json").
/// If null, the collection is permissive and doesn't enforce any schema.
schema: ?[]const u8 = null,

/// Returns true if this collection accepts arbitrary valid JSON without schema validation.
pub fn isPermissive(self: Collection) bool {
    return self.schema == null;
}

test "Collection schemaless checks" {
    const strict_collection = Collection{
        .name = "services",
        .dir = "services",
        .schema = "schemas/service.json",
    };
    try std.testing.expect(!strict_collection.isPermissive());

    const permissive_collection = Collection{
        .name = "teams",
        .dir = "teams",
        .schema = null,
    };
    try std.testing.expect(permissive_collection.isPermissive());
}

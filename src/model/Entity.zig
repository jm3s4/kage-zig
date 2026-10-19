const std = @import("std");

const Ref = @import("Ref.zig");

const Entity = @This();

/// Canonical resource reference in the form of "collection:id".
ref: Ref,

/// Relative path to the primary manifest file on disk.
manifest_path: []const u8,

/// Untouched, raw JSON manifest bytes. kage doesn't mandate any fields inside this.
raw_manifest: []const u8,

/// Companion asset filenames discovered alongside the manifest in the bundle.
/// For flat entities, this slice is empty.
assets: []const []const u8 = &.{},

/// Returns true if the entity has a specific companion asset with the given relative name.
pub fn hasAsset(self: Entity, asset_name: []const u8) bool {
    for (self.assets) |existing| {
        if (std.mem.eql(u8, existing, asset_name)) {
            return true;
        }
    }
    return false;
}

/// Returns the total number of companion assets.
pub fn assetCount(self: Entity) usize {
    return self.assets.len;
}

test "Entity asset operations" {
    const flat_entity = Entity{
        .ref = try Ref.parse("teams:platform"),
        .manifest_path = "teams/platform.json",
        .raw_manifest = "{\"slack_channel\": \"#platform\", \"lead\": \"juan\"}",
        .assets = &.{},
    };
    try std.testing.expectEqual(@as(usize, 0), flat_entity.assetCount());
    try std.testing.expect(!flat_entity.hasAsset("runbook.md"));

    const bundle_entity = Entity{
        .ref = try Ref.parse("services:billing"),
        .manifest_path = "services/billing/manifest.json",
        .raw_manifest = "{\"port\": 8443, \"runbook\": \"runbook.md\"}",
        .assets = &[_][]const u8{
            "runbook.md",
            "schema.sql",
        },
    };
    try std.testing.expectEqual(@as(usize, 2), bundle_entity.assetCount());
    try std.testing.expect(bundle_entity.hasAsset("runbook.md"));
    try std.testing.expect(bundle_entity.hasAsset("schema.sql"));
    try std.testing.expect(!bundle_entity.hasAsset("missing.txt"));
}

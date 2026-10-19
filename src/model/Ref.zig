const std = @import("std");

/// Represents a canonical entity reference: "collection:id"
///
/// Examples: "services:billing", "teams:platform", "monitors:p99"
const Ref = @This();

collection: []const u8,
id: []const u8,

pub const Error = error{
    EmptyReference,
    MissingSeparator,
    ExtraSeparator,
    EmptyCollection,
    EmptyId,
    IdentifierTooLong,
    InvalidCharacter,
    LeadingOrTrailingHyphen,
    ConsecutiveHyphens,
};

/// Validates an identifier matches: ^[a-z0-9]+(-[a-z0-9]+)*$ (1 to 63 bytes)
pub fn validateIdent(name: []const u8) Error!void {
    if (name.len == 0) return error.EmptyReference;
    if (name.len > 63) return error.IdentifierTooLong;
    if (name[0] == '-' or name[name.len - 1] == '-') return error.LeadingOrTrailingHyphen;

    var last_hyphen = false;
    for (name) |c| {
        switch (c) {
            'a'...'z', '0'...'9' => {
                last_hyphen = false;
            },
            '-' => {
                if (last_hyphen) return error.ConsecutiveHyphens;
                last_hyphen = true;
            },
            else => return error.InvalidCharacter,
        }
    }
}

/// Parses a string formatted as "collection:id" into a `Ref`.
pub fn parse(str: []const u8) Error!Ref {
    if (str.len == 0) return error.EmptyReference;

    const colon_idx = std.mem.indexOfScalar(u8, str, ':') orelse return error.MissingSeparator;
    if (std.mem.indexOfScalar(u8, str[colon_idx + 1 ..], ':') != null) return error.ExtraSeparator;

    const collection = str[0..colon_idx];
    const id = str[colon_idx + 1 ..];

    if (collection.len == 0) return error.EmptyCollection;
    if (id.len == 0) return error.EmptyId;

    try validateIdent(collection);
    try validateIdent(id);

    return Ref{
        .collection = collection,
        .id = id,
    };
}

/// Formats the Ref as "collection:id" into any writer.
pub fn format(self: Ref, comptime fmt: []const u8, options: std.fmt.FormatOptions, writer: anytype) !void {
    _ = fmt;
    _ = options;
    try writer.print("{s}:{s}", .{ self.collection, self.id });
}

test "validateIdent grammar" {
    try validateIdent("billing");
    try validateIdent("platform-rules");
    try validateIdent("v2");
    try validateIdent("a-b-c");

    try std.testing.expectError(Error.EmptyReference, validateIdent(""));
    try std.testing.expectError(Error.InvalidCharacter, validateIdent("Billing")); // Uppercase forbidden
    try std.testing.expectError(Error.InvalidCharacter, validateIdent("my_service")); // Underscore forbidden
    try std.testing.expectError(Error.LeadingOrTrailingHyphen, validateIdent("-billing"));
    try std.testing.expectError(Error.LeadingOrTrailingHyphen, validateIdent("billing-"));
    try std.testing.expectError(Error.ConsecutiveHyphens, validateIdent("billing--core"));
}

test "Ref.parse parses valid references" {
    const ref = try Ref.parse("services:billing");
    try std.testing.expectEqualStrings("services", ref.collection);
    try std.testing.expectEqualStrings("billing", ref.id);
}

test "Ref.parse rejects invalid syntax" {
    try std.testing.expectError(Error.EmptyReference, Ref.parse(""));
    try std.testing.expectError(Error.MissingSeparator, Ref.parse("billing"));
    try std.testing.expectError(Error.ExtraSeparator, Ref.parse("services:billing:extra"));
    try std.testing.expectError(Error.EmptyCollection, Ref.parse(":billing"));
    try std.testing.expectError(Error.EmptyId, Ref.parse("services:"));
    try std.testing.expectError(Error.InvalidCharacter, Ref.parse("Services:billing"));
}

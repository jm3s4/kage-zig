const std = @import("std");

pub const model = struct {
    pub const Ref = @import("model/Ref.zig");
    pub const Collection = @import("model/Collection.zig");
    pub const Entity = @import("model/Entity.zig");
};

pub const scan = struct {
    pub const path = @import("scan/path.zig");
};

pub const cli = struct {
    pub const App = @import("cli/App.zig");
};

test {
    std.testing.refAllDecls(@This());
}

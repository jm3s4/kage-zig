const std = @import("std");

pub const model = struct {
    pub const Ref = @import("model/Ref.zig");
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

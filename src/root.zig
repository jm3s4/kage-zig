const std = @import("std");

pub const cli = struct {
    pub const App = @import("cli/App.zig");
};

test {
    std.testing.refAllDecls(@This());
}

const std = @import("std");

const App = @import("cli/App.zig");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);

    var app = App.init(init.gpa, init.io);

    const exit_code = app.run(args) catch |err| {
        std.debug.print("kage error: {s}\n", .{@errorName(err)});
        std.process.exit(1);
    };

    if (exit_code != 0) {
        std.process.exit(exit_code);
    }
}

const std = @import("std");

const Cli = @import("cli.zig").Cli;

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);

    var cli = Cli.init(arena);
    const exit_code = try cli.run(args);

    if (exit_code != 0) {
        std.process.exit(exit_code);
    }
}

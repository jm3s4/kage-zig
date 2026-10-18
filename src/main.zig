const std = @import("std");
const kage = @import("kage");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);

    if (args.len < 2) {
        printUsage();
        return;
    }

    const command = args[1];

    if (std.mem.eql(u8, command, "check")) {
        std.debug.print("kage: check command is reserved for future use\n", .{});
        return;
    }

    if (std.mem.eql(u8, command, "list")) {
        std.debug.print("kage: list command is reserved for future use\n", .{});
        return;
    }

    if (std.mem.eql(u8, command, "serve")) {
        std.debug.print("kage: serve command is reserved for future use\n", .{});
        return;
    }

    std.debug.print("kage: unknown command \"{s}\"\n", .{command});
    printUsage();
}

fn printUsage() void {
    std.debug.print(
        \\kage: package manager, validator, and reader for declarative data
        \\
        \\Usage:
        \\  kage <command> [arguments]
        \\
        \\Commands:
        \\  check      Validate catalog schemas and path invariants
        \\  list       List discovered entities
        \\  serve      Start local HTTP read daemon
        \\
    , .{});
}

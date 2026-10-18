const std = @import("std");

pub const Command = enum {
    check,
    list,
    serve,
    help,
    unknown,

    /// Parses a command name, including supported help aliases.
    /// Returns `Command.unknown` if the command name is not recognized.
    pub fn fromString(str: []const u8) Command {
        if (std.mem.eql(u8, str, "check")) return .check;
        if (std.mem.eql(u8, str, "list")) return .list;
        if (std.mem.eql(u8, str, "serve")) return .serve;
        if (std.mem.eql(u8, str, "help") or std.mem.eql(u8, str, "--help") or std.mem.eql(u8, str, "-h")) return .help;
        return .unknown;
    }
};

/// Parses CLI arguments and dispatches commands.
pub const Cli = struct {
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator) Cli {
        return .{ .allocator = allocator };
    }

    /// Executes the requested command.
    /// Returns an exit code: `0` for success, `1` for usage errors or unknown commands.
    pub fn run(self: *Cli, args: []const []const u8) !u8 {
        if (args.len < 2) {
            self.printUsage();
            return 1;
        }

        const cmd = Command.fromString(args[1]);

        switch (cmd) {
            .check => {
                std.debug.print("kage: check command is reserved for future use\n", .{});
                return 0;
            },
            .list => {
                std.debug.print("kage: list command is reserved for future use\n", .{});
                return 0;
            },
            .serve => {
                std.debug.print("kage: serve command is reserved for future use\n", .{});
                return 0;
            },
            .help => {
                self.printUsage();
                return 0;
            },
            .unknown => {
                std.debug.print("kage: unknown command \"{s}\"\n", .{args[1]});
                self.printUsage();
                return 1;
            },
        }
    }

    /// Prints the CLI usage information.
    pub fn printUsage(self: *Cli) void {
        _ = self;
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
};

test "Command.fromString parses valid subcommands" {
    try std.testing.expectEqual(Command.check, Command.fromString("check"));
    try std.testing.expectEqual(Command.list, Command.fromString("list"));
    try std.testing.expectEqual(Command.serve, Command.fromString("serve"));
    try std.testing.expectEqual(Command.help, Command.fromString("help"));
    try std.testing.expectEqual(Command.help, Command.fromString("--help"));
    try std.testing.expectEqual(Command.help, Command.fromString("-h"));
    try std.testing.expectEqual(Command.unknown, Command.fromString("nonexistent"));
}

test "Cli.run returns 1 on missing arguments" {
    var cli = Cli.init(std.testing.allocator);
    const empty_args = &[_][]const u8{"kage"};
    const exit_code = try cli.run(empty_args);
    try std.testing.expectEqual(@as(u8, 1), exit_code);
}

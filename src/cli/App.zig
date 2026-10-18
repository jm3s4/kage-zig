const std = @import("std");

const App = @This();

allocator: std.mem.Allocator,
io: std.Io,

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

pub fn init(allocator: std.mem.Allocator, io: std.Io) App {
    return .{
        .allocator = allocator,
        .io = io,
    };
}

/// Dispatches arguments to the appropriate subcommand and returns the OS exit code.
pub fn run(self: *App, args: []const []const u8) !u8 {
    if (args.len < 2) {
        try self.printUsage();
        return 1;
    }

    const cmd = Command.fromString(args[1]);

    switch (cmd) {
        .check => return self.runCheck(args),
        .list => return self.runList(args),
        .serve => return self.runServe(args),
        .help => {
            try self.printUsage();
            return 0;
        },
        .unknown => {
            std.debug.print("kage: unknown command \"{s}\"\n", .{args[1]});
            try self.printUsage();
            return 1;
        },
    }
}

/// Runs the `check` subcommand.
fn runCheck(self: *App, args: []const []const u8) !u8 {
    _ = self;
    _ = args;
    std.debug.print("kage: check command is reserved for future use\n", .{});
    return 0;
}

/// Runs the `list` subcommand.
fn runList(self: *App, args: []const []const u8) !u8 {
    _ = self;
    _ = args;
    std.debug.print("kage: list command is reserved for future use\n", .{});
    return 0;
}

/// Runs the `serve` subcommand.
fn runServe(self: *App, args: []const []const u8) !u8 {
    _ = self;
    _ = args;
    std.debug.print("kage: serve command is reserved for future use\n", .{});
    return 0;
}

/// Prints the CLI usage information.
fn printUsage(self: *App) !void {
    try std.Io.File.stdout().writeStreamingAll(self.io,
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
    );
}

test "Command.fromString extracts known subcommands" {
    try std.testing.expectEqual(Command.check, Command.fromString("check"));
    try std.testing.expectEqual(Command.list, Command.fromString("list"));
    try std.testing.expectEqual(Command.serve, Command.fromString("serve"));
    try std.testing.expectEqual(Command.help, Command.fromString("help"));
    try std.testing.expectEqual(Command.help, Command.fromString("--help"));
    try std.testing.expectEqual(Command.help, Command.fromString("-h"));
    try std.testing.expectEqual(Command.unknown, Command.fromString("fake"));
}

test "App.run returns 1 when no arguments are provided" {
    var app = App.init(std.testing.allocator, std.testing.io);
    const mock_args = &[_][:0]const u8{"kage"};
    const exit_code = try app.run(mock_args);
    try std.testing.expectEqual(@as(u8, 1), exit_code);
}

test "App.run routing for invalid command" {
    var app = App.init(std.testing.allocator, std.testing.io);
    const mock_args = &[_][:0]const u8{ "kage", "fake" };
    const exit_code = try app.run(mock_args);
    try std.testing.expectEqual(@as(u8, 1), exit_code);
}

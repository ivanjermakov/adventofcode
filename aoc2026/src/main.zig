const std = @import("std");
const builtin = @import("builtin");
const eql = std.mem.eql;
const startsWith = std.mem.startsWith;
const core = @import("core.zig");

pub fn main(init: std.process.Init) !void {
    core.io = init.io;

    var debug_gpa: std.heap.DebugAllocator(.{ .stack_trace_frames = 64 }) = .init;
    defer _ = debug_gpa.deinit();
    core.alloc = if (builtin.mode != .Debug) init.gpa else debug_gpa.allocator();

    const args = init.minimal.args.vector;
    if (args.len == 0) {
        return error.NoPuzzleArg;
    }
    const last_arg = std.mem.span(args[args.len - 1]);
    const input = try core.readInput(last_arg);
    defer core.alloc.free(input);
    const result: ?u32 = b: {
        if (eql(u8, last_arg, "1a")) break :b try @import("day1.zig").solve(input, .most);
        if (eql(u8, last_arg, "1b")) break :b try @import("day1.zig").solve(input, .least);
        if (eql(u8, last_arg, "2a")) break :b try @import("day2a.zig").solve(input);
        if (eql(u8, last_arg, "2b")) break :b try @import("day2b.zig").solve(input);
        if (eql(u8, last_arg, "3a")) break :b try @import("day3a.zig").solve(input);
        if (eql(u8, last_arg, "3b")) break :b try @import("day3b.zig").solve(input);
        if (eql(u8, last_arg, "4a")) break :b try @import("day4a.zig").solve(input);
        if (eql(u8, last_arg, "4b")) break :b try @import("day4b.zig").solve(input);
        if (eql(u8, last_arg, "5a")) break :b try @import("day5a.zig").solve(input);
        if (eql(u8, last_arg, "5b")) break :b try @import("day5b.zig").solve(input);
        if (eql(u8, last_arg, "6a")) break :b try @import("day6a.zig").solve(input);
        if (eql(u8, last_arg, "6b")) break :b null;
        if (startsWith(u8, last_arg, "7")) break :b null;
        if (startsWith(u8, last_arg, "8")) break :b null;
        if (startsWith(u8, last_arg, "9")) break :b null;
        if (eql(u8, last_arg, "11a")) break :b try @import("day11a.zig").solve(input);
        return error.PuzzleNotFound;
    };
    if (result) |r| std.debug.print("{}\n", .{r});

    if (eql(u8, last_arg, "6b")) std.debug.print("{any}\n", .{try @import("day6b.zig").solve(input, 2026, .{ .{ 47, 30 }, .{ 29, 59 }, .{ 56, 35 } })});
    if (eql(u8, last_arg, "7a")) std.debug.print("{any}\n", .{try @import("day7a.zig").solve(input, "SHOVEL")});
    if (eql(u8, last_arg, "7b")) try @import("day7b.zig").solve(input);
    if (startsWith(u8, last_arg, "8")) {
        const res = b: {
            if (eql(u8, last_arg, "8a")) break :b try @import("day8a.zig").solve(input);
            if (eql(u8, last_arg, "8b")) break :b try @import("day8b.zig").solve(input, 100000000000000);
            return error.PuzzleNotFound;
        };
        defer core.alloc.free(res);
        std.debug.print("{s}\n", .{res});
    }
    if (eql(u8, last_arg, "9a")) std.debug.print("{}\n", .{try @import("day9a.zig").solve(input)});
}

test {
    core.alloc = std.testing.allocator;
    core.io = std.testing.io;
    std.testing.refAllDecls(@This());
}

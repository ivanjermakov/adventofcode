const std = @import("std");
const parseInt = std.fmt.parseInt;
const core = @import("core.zig");

pub fn solve(input: []const u8) ![2]i32 {
    var map: std.StringHashMapUnmanaged(std.ArrayListUnmanaged(Constraint)) = .empty;
    defer map.deinit(core.alloc);
    defer {
        var it = map.valueIterator();
        while (it.next()) |v| v.deinit(core.alloc);
    }

    var line_iter = std.mem.splitScalar(u8, input, '\n');
    while (line_iter.next()) |line| {
        if (line.len == 0) continue;
        const p = try Constraint.parse(line);
        var gop = try map.getOrPut(core.alloc, p.name);
        if (!gop.found_existing) gop.value_ptr.* = .empty;
        try gop.value_ptr.append(core.alloc, p.c);
    }
    {
        var it = map.iterator();
        while (it.next()) |e| {
            std.debug.print("{s}, {any}\n", .{ e.key_ptr.*, e.value_ptr.items[0] });
        }
    }

    return .{ 0, 0 };
}

const Constraint = union(enum) {
    abs: [2]i32,
    rel: struct { from: []const u8, p: [2]i32 },
    between: [2][]const u8,

    fn parse(s: []const u8) !struct { name: []const u8, c: Constraint } {
        const idx_space = std.mem.findScalar(u8, s, ' ').?;
        const idx_space_last = std.mem.findScalarLast(u8, s, ' ').?;
        const c: Constraint = b: {
            if (std.mem.startsWith(u8, s[idx_space + 1 ..], "is at")) {
                break :b .{ .abs = try parsePos(s[idx_space_last + 1 ..]) };
            }
            if (std.mem.startsWith(u8, s[idx_space + 1 ..], "is between")) {
                const idx_and = std.mem.find(u8, s, "and").?;
                break :b .{ .between = .{ s[idx_space + 12 .. idx_and - 1], s[idx_and + 4 ..] } };
            }
            if (std.mem.startsWith(u8, s[idx_space + 1 ..], "is")) {
                break :b .{ .rel = .{ .from = s[idx_space_last + 1 ..], .p = try parsePos(s[idx_space + 4 .. idx_space_last - 5]) } };
            }
            unreachable;
        };
        return .{ .name = s[0..idx_space], .c = c };
    }

    fn parsePos(s: []const u8) ![2]i32 {
        const idx_comma = std.mem.findScalar(u8, s, ',').?;
        return .{ try parseInt(i32, s[0..idx_comma], 10), try parseInt(i32, s[idx_comma + 1 ..], 10) };
    }
};

test {
    const input =
        \\A is at 10606,13707
        \\B is +17,-161 from A
        \\C is -91,+60 from D
        \\E is at 10379,13888
        \\G is +0,-0 from H
        \\SHOVEL is between F and C
        \\F is at 9960,13817
        \\D is between E and B
    ;
    const result = try solve(input);
    try std.testing.expectEqual(.{ 10185, 13797 }, result);
}

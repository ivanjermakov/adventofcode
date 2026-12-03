const std = @import("std");
const core = @import("core.zig");
const Pos2i = core.Pos2i;

pub fn solve(input: []const u8) !u32 {
    var ps: std.AutoHashMapUnmanaged(Pos2i, void) = .empty;
    defer ps.deinit(core.alloc);
    const size = std.mem.findScalar(u8, input, '\n').?;
    var pos: Pos2i = .{};
    for (input) |c| {
        switch (c) {
            '\n' => {
                pos.x = 0;
                pos.y += 1;
                continue;
            },
            '#' => try ps.put(core.alloc, pos, {}),
            '.' => {},
            else => unreachable,
        }
        pos.x += 1;
    }

    var count: u32 = 0;
    var it = ps.keyIterator();
    while (it.next()) |p| {
        for (1..size) |d_| {
            const d: i32 = @intCast(d_);
            if (ps.contains(p.*.add(.{ .x = d })) and
                ps.contains(p.*.add(.{ .y = d })) and
                ps.contains(p.*.add(.{ .x = d, .y = d }))) count += 1;
        }
    }

    return count;
}

test {
    const input =
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ;
    const result = try solve(input);
    try std.testing.expectEqual(1, result);
}

test {
    const input =
        \\#...#..
        \\.......
        \\..#...#
        \\.......
        \\#...#..
        \\.......
        \\..#...#
    ;
    const result = try solve(input);
    try std.testing.expectEqual(2, result);
}

test {
    const input =
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ;
    const result = try solve(input);
    try std.testing.expectEqual(5, result);
}

test {
    const input =
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    ;
    const result = try solve(input);
    try std.testing.expectEqual(30, result);
}

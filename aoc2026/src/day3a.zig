const std = @import("std");
const core = @import("core.zig");

const Pos2 = [2]i32;

pub fn solve(input: []const u8) !u32 {
    var ps: std.AutoHashMapUnmanaged(Pos2, void) = .empty;
    defer ps.deinit(core.alloc);
    const size = std.mem.findScalar(u8, input, '\n').?;
    var pos: Pos2 = @splat(0);
    for (input) |c| {
        switch (c) {
            '\n' => {
                pos[0] = 0;
                pos[1] += 1;
                continue;
            },
            '#' => try ps.put(core.alloc, pos, {}),
            '.' => {},
            else => unreachable,
        }
        pos[0] += 1;
    }

    var count: u32 = 0;
    var it = ps.keyIterator();
    while (it.next()) |p| {
        for (1..size) |d_| {
            const d: i32 = @intCast(d_);
            if (ps.contains(.{ p.*[0] + d, p.*[1] }) and
                ps.contains(.{ p.*[0], p.*[1] + d }) and
                ps.contains(.{ p.*[0] + d, p.*[1] + d })) count += 1;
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

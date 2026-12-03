const std = @import("std");
const core = @import("core.zig");

const Pos2 = [2]i32;

pub fn solve(input: []const u8) !u32 {
    var map: std.AutoHashMapUnmanaged(Pos2, void) = .empty;
    defer map.deinit(core.alloc);
    var ps: std.ArrayListUnmanaged(Pos2) = .empty;
    defer ps.deinit(core.alloc);
    var pos: Pos2 = @splat(0);
    for (input) |c| {
        switch (c) {
            '\n' => {
                pos[0] = 0;
                pos[1] += 1;
                continue;
            },
            '#' => {
                try map.put(core.alloc, pos, {});
                try ps.append(core.alloc, pos);
            },
            '.' => {},
            else => unreachable,
        }
        pos[0] += 1;
    }

    var count: u32 = 0;
    for (0..ps.items.len) |i| {
        const a = ps.items[i];
        for (0..ps.items.len) |j| {
            if (i == j) continue;
            const b = ps.items[j];
            if (!(a[0] < b[0] and a[1] <= b[1])) continue;
            const d: Pos2 = .{ b[0] - a[0], b[1] - a[1] };
            if (map.contains(.{ a[0] + d[1], a[1] - d[0] }) and
                map.contains(.{ b[0] + d[1], b[1] - d[0] })) count += 1;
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
        \\.#...
        \\....#
        \\.....
        \\#....
        \\...#.
    ;
    const result = try solve(input);
    try std.testing.expectEqual(1, result);
}

test {
    const input =
        \\..#....
        \\....#..
        \\.#....#
        \\...#...
        \\#....#.
        \\..#....
        \\....#..
    ;
    const result = try solve(input);
    try std.testing.expectEqual(6, result);
}

test {
    const input =
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ;
    const result = try solve(input);
    try std.testing.expectEqual(5, result);
}

test {
    const input =
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
    ;
    const result = try solve(input);
    try std.testing.expectEqual(196, result);
}

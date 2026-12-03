const std = @import("std");
const core = @import("core.zig");
const Pos2i = core.Pos2i;

pub fn solve(input: []const u8) !u32 {
    var map: std.AutoHashMapUnmanaged(Pos2i, void) = .empty;
    defer map.deinit(core.alloc);
    var ps: std.ArrayListUnmanaged(Pos2i) = .empty;
    defer ps.deinit(core.alloc);
    var pos: Pos2i = .{};
    for (input) |c| {
        switch (c) {
            '\n' => {
                pos.x = 0;
                pos.y += 1;
                continue;
            },
            '#' => {
                try map.put(core.alloc, pos, {});
                try ps.append(core.alloc, pos);
            },
            '.' => {},
            else => unreachable,
        }
        pos.x += 1;
    }

    var count: u32 = 0;
    for (0..ps.items.len) |i| {
        const a = ps.items[i];
        for (0..ps.items.len) |j| {
            if (i == j) continue;
            const b = ps.items[j];
            if (!(a.x < b.x and a.y <= b.y)) continue;
            const d = b.sub(a);
            const shear: Pos2i = .{ .x = d.y, .y = -d.x };
            if (map.contains(a.add(shear)) and map.contains(b.add(shear))) count += 1;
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

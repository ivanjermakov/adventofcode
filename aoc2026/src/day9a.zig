const std = @import("std");
const core = @import("core.zig");
const Pos2i = core.Pos2i;

pub fn solve(input: []const u8) !u64 {
    var grid: std.AutoHashMapUnmanaged(Pos2i, u8) = .empty;
    defer grid.deinit(core.alloc);
    {
        var line_it = std.mem.splitScalar(u8, input, '\n');
        var y: usize = 0;
        while (line_it.next()) |l| {
            if (l.len == 0) break;
            for (l, 0..) |c, x| {
                switch (c) {
                    '.', '#', 'F', 'L', 'J', '7', '|', '-' => {
                        try grid.put(core.alloc, .{ .x = @intCast(x), .y = @intCast(y) }, c);
                    },
                    else => {},
                }
            }
            y += 1;
        }
    }
    while (deduce(&grid)) {}
    return cost(&grid);
}

fn deduce(grid: *std.AutoHashMapUnmanaged(Pos2i, u8)) bool {
    var changed = false;
    var it = grid.iterator();
    while (it.next()) |e| {
        if (e.value_ptr.* != '.') continue;
        const up = grid.get(e.key_ptr.*.add(.{ .x = 0, .y = -1 }));
        const down = grid.get(e.key_ptr.*.add(.{ .x = 0, .y = 1 }));
        const left = grid.get(e.key_ptr.*.add(.{ .x = -1, .y = 0 }));
        const right = grid.get(e.key_ptr.*.add(.{ .x = 1, .y = 0 }));
        const up_c = up == '|' or up == '7' or up == 'F';
        const up_b = up == null or up == '#' or up == '-' or up == 'L' or up == 'J';
        const down_c = down == '|' or down == 'L' or down == 'J';
        const down_b = down == null or down == '#' or down == '-' or down == '7' or down == 'F';
        const left_c = left == '-' or left == 'L' or left == 'F';
        const left_b = left == null or left == '#' or left == '|' or left == 'J' or left == '7';
        const right_c = right == '-' or right == 'J' or right == '7';
        const right_b = right == null or right == '#' or right == '|' or right == 'L' or right == 'F';

        const c: ?u8 = b: {
            if ((up_c and down_c and !left_c and !right_c) or
                (left_b and right_b and !up_b and !down_b))
                break :b '|';

            if ((left_c and right_c and !up_c and !down_c) or
                (up_b and down_b and !left_b and !right_b))
                break :b '-';

            if ((down_c and right_c and !up_c and !left_c) or
                (up_b and left_b and !down_b and !right_b))
                break :b 'F';

            if ((down_c and left_c and !up_c and !right_c) or
                (up_b and right_b and !down_b and !left_b))
                break :b '7';

            if ((up_c and right_c and !down_c and !left_c) or
                (down_b and left_b and !up_b and !right_b))
                break :b 'L';

            if ((up_c and left_c and !down_c and !right_c) or
                (down_b and right_b and !up_b and !left_b))
                break :b 'J';

            break :b null;
        };
        if (c != null) {
            e.value_ptr.* = c.?;
            changed = true;
        }
    }
    return changed;
}

fn cost(grid: *std.AutoHashMapUnmanaged(Pos2i, u8)) u64 {
    var res: u64 = 0;
    var it = grid.iterator();
    while (it.next()) |e| {
        const k = e.key_ptr.*;
        const c: i32 = switch (e.value_ptr.*) {
            '|' => 2,
            '-' => 3,
            'F' => 5,
            '7' => 7,
            'L' => 11,
            'J' => 13,
            else => 0,
        };
        res += @intCast(c * (1 + 1000 * k.x + k.y));
    }
    return res;
}

test {
    const input =
        \\F-7
        \\|#|
        \\L-J
    ;
    const result = try solve(input);
    try std.testing.expectEqual(50104, result);
}

test {
    const input =
        \\...#..
        \\......
        \\F...F.
        \\L..7..
        \\......
        \\...#..
    ;
    const result = try solve(input);
    try std.testing.expectEqual(290521, result);
}

test {
    const input =
        \\..........
        \\.|.F..|...
        \\..|....-..
        \\...L.F-..J
        \\L...#...-.
        \\.....-...|
        \\..7#L..|..
        \\|.........
        \\..||..-.-.
        \\..........
    ;
    const result = try solve(input);
    try std.testing.expectEqual(1853455, result);
}

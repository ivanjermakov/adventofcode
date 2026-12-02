const std = @import("std");
const core = @import("core.zig");

pub fn solve(input: []const u8) !u32 {
    var hist: [6]u32 = @splat(0);
    // starting waypoint
    hist[0] += 1;
    for (input) |c| {
        if (c == '\n') break;
        const i = fromChar(c);
        hist[i] += 1;
    }
    const size: u32 = @intCast(hist.len - std.mem.countScalar(u32, &hist, 0));
    const total = b: {
        var a: u32 = 0;
        for (hist) |b| a += b;
        break :b a;
    };
    const dupes = total - size;
    const dist_dedup = b: {
        var a: u32 = 0;
        var from: u8 = 0;
        for (0..6) |i| {
            const to: u8 = if (i == 0) 0 else @intCast(6 - i);
            if (hist[to] == 0) continue;
            if (from != to) a += distance(from, to);
            from = to;
        }
        break :b a;
    };
    const dist_dup = dupes * 6;
    return dist_dedup + dist_dup;
}

fn fromChar(c: u8) u8 {
    return switch (c) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => unreachable,
    };
}

fn distance(a: u8, b: u8) u32 {
    if (a == b) return 6;
    if (a < b) {
        return b - a;
    } else {
        return 6 + b - a;
    }
}

test {
    try std.testing.expectEqual(32, try solve("rybryb"));
    try std.testing.expectEqual(33, try solve("vrvbvg"));
    try std.testing.expectEqual(55, try solve("groovyyoyo"));
    try std.testing.expectEqual(103, try solve("roygbvroygbvroygbv"));
}

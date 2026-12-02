const std = @import("std");
const core = @import("core.zig");

const Waypoint = enum(u8) {
    red,
    orange,
    yellow,
    green,
    blue,
    violet,

    fn fromChar(c: u8) Waypoint {
        return switch(c) {
            'r' => .red,
            'o' => .orange,
            'y' => .yellow,
            'g' => .green,
            'b' => .blue,
            'v' => .violet,
            else => unreachable,
        };
    }
};

pub fn solve(input: []const u8) !u32 {
    var wp: Waypoint = .red;
    var d: u32 = 0;
    for (input) |c| {
        if (c == '\n') break;
        const next = Waypoint.fromChar(c);
        d += distance(wp, next);
        wp = next;
    }
    return d;
}

fn distance(from: Waypoint, to: Waypoint) u32 {
    const a = @intFromEnum(from);
    const b = @intFromEnum(to);
    if (a == b) return 6;
    if (a < b) {
        return b - a;
    } else {
        return 6 + b - a;
    }
}

test {
    const input = "obbvb";
    const result = try solve(input);
    try std.testing.expectEqual(16, result);
}

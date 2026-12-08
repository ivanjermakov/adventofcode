const std = @import("std");
const parseInt = std.fmt.parseInt;
const core = @import("core.zig");

pub fn solve(input: []const u8, offset: usize) ![]const u8 {
    var seed: []const u8 = undefined;
    var start: usize = undefined;
    var len: usize = undefined;

    {
        var i: usize = 0;
        var line_iter = std.mem.splitScalar(u8, input, '\n');
        while (line_iter.next()) |line| {
            if (line.len == 0) continue;
            const idx_split = std.mem.find(u8, line, ": ").?;
            switch (i) {
                0 => seed = line[idx_split + 2 ..],
                1 => start = try parseInt(usize, line[idx_split + 2 ..], 10) - 1,
                2 => len = try parseInt(usize, line[idx_split + 2 ..], 10),
                else => unreachable,
            }
            i += 1;
        }
    }

    var pw = try core.alloc.alloc(u8, len);
    for (0..len) |i| pw[i] = seed[reduce(offset + start + i, seed.len)];
    return pw;
}

/// https://www.reddit.com/r/adventofcode/s/TPyYGrkJwf
pub fn reduce(idx: usize, seed_len: usize) usize {
    var i: u128 = @intCast(idx);
    const len: u128 = @intCast(seed_len);
    while (i >= len) {
        i -= len;
        const root = std.math.sqrt(1 + 8 * i);
        const n = @divFloor(root, 2) + @intFromBool(root % 2 != 0);
        const sum = n * (n - 1) / 2;
        i = 2 * (n - 1) - (i - sum);
    }
    return @intCast(i);
}

test {
    const input =
        \\Seed: abcde
        \\Password start: 60
        \\Password length: 8
    ;
    const result = try solve(input, 0);
    defer core.alloc.free(result);
    try std.testing.expectEqualStrings("dceacbed", result);
}

test {
    const input =
        \\Seed: abcde
        \\Password start: 60
        \\Password length: 8
    ;
    const result = try solve(input, 100000000000000);
    defer core.alloc.free(result);
    try std.testing.expectEqualStrings("edebcaac", result);
}

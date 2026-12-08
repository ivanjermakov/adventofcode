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

pub fn reduce(idx: usize, seed_len: usize) usize {
    const t = b: {
        var step: usize = 1;
        var len: usize = seed_len;
        while (len <= idx) {
            len += step;
            step += 1;
        }
        break :b .{ step - 1, len };
    };
    if (idx < seed_len) return idx;
    return reduce((t[0] - 1) + (t[1] - 1 - idx), seed_len);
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

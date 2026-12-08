const std = @import("std");
const parseInt = std.fmt.parseInt;
const core = @import("core.zig");

pub fn solve(input: []const u8) ![]const u8 {
    var seed: []const u8 = undefined;
    var start: usize = undefined;
    var len: usize = undefined;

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

    const extended = try extend(seed, start + len);
    defer core.alloc.free(extended);
    return core.alloc.dupe(u8, extended[start .. start + len]);
}

pub fn extend(seed: []const u8, len: usize) ![]const u8 {
    var pw: std.ArrayListUnmanaged(u8) = .empty;
    try pw.appendSlice(core.alloc, seed);
    var step: usize = 0;
    while (pw.items.len < len) {
        for (0..step + 1) |i| {
            try pw.append(core.alloc, pw.items[step + step - i]);
        }
        step += 1;
    }
    return pw.toOwnedSlice(core.alloc);
}

test {
    const input =
        \\Seed: abcde
        \\Password start: 60
        \\Password length: 8
    ;
    const result = try solve(input);
    defer core.alloc.free(result);
    try std.testing.expectEqualStrings("dceacbed", result);
}

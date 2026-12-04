const std = @import("std");
const core = @import("core.zig");

pub fn solve(input: []const u8) !u32 {
    var result: u32 = 0;
    var it = std.mem.splitScalar(u8, input, '\n');
    while (it.next()) |line| {
        if (line.len == 0) break;
        result += try cost(line);
    }
    return result;
}

pub fn cost(barcode: []const u8) !u32 {
    var constraints: std.AutoHashMapUnmanaged(u32, std.AutoHashMapUnmanaged(u8, void)) = .empty;
    defer constraints.deinit(core.alloc);
    for (1..barcode.len + 1) |c| {
        defer constraints.clearRetainingCapacity();
        defer {
            var it = constraints.valueIterator();
            while (it.next()) |v| v.deinit(core.alloc);
        }
        for (barcode, 0..) |p, i| {
            if (p == '?') continue;
            const idx: u32 = @intCast(@mod(i, c));
            var gop = try constraints.getOrPut(core.alloc, idx);
            if (!gop.found_existing) gop.value_ptr.* = .empty;
            try gop.value_ptr.put(core.alloc, p, {});
        }
        var it = constraints.valueIterator();
        while (it.next()) |v| {
            if (v.size > 1) break;
        } else {
            return @intCast(c);
        }
    }
    unreachable;
}

test {
    try std.testing.expectEqual(2, try cost("?rv"));
    try std.testing.expectEqual(5, try cost("o??v???y"));
    try std.testing.expectEqual(4, try cost("??bg?v??"));
    try std.testing.expectEqual(1, try cost("??b?????"));
}

test {
    const input =
        \\rgbrgbrgbr
        \\?rv
        \\o??v???y
        \\??bg?v??
        \\??b?????
        \\???
    ;
    const result = try solve(input);
    try std.testing.expectEqual(16, result);
}

const std = @import("std");
const core = @import("core.zig");
const cost = @import("day4a.zig").cost;

pub fn solve(input: []const u8) !u32 {
    var barcode: std.ArrayListUnmanaged(u8) = try .initCapacity(core.alloc, input.len);
    defer barcode.deinit(core.alloc);
    var it = std.mem.splitScalar(u8, input, '\n');
    while (it.next()) |line| try barcode.appendSlice(core.alloc, line);
    return try cost(barcode.items);
}

test {
    try std.testing.expectEqual(16, try cost("rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r"));
}

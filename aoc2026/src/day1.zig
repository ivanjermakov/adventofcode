const std = @import("std");
const core = @import("core.zig");

pub const Order = enum { most, least };

pub fn solve(input: []const u8, order: Order) !u32 {
    var dict: std.AutoHashMapUnmanaged(u32, u32) = .empty;
    defer dict.deinit(core.alloc);
    var line_iter = std.mem.splitScalar(u8, input, '\n');
    while (line_iter.next()) |line| {
        if (line.len == 0) continue;
        const n = try std.fmt.parseInt(u32, line, 10);
        if (dict.contains(n)) {
            dict.getEntry(n).?.value_ptr.* += 1;
        } else {
            try dict.put(core.alloc, n, 1);
        }
    }
    const Entry = struct { k: u32, v: u32 };
    var entries = try core.alloc.alloc(Entry, dict.size);
    defer core.alloc.free(entries);
    {
        var dict_iter = dict.iterator();
        var i: usize = 0;
        while (dict_iter.next()) |e| {
            entries[i] = .{ .k = e.key_ptr.*, .v = e.value_ptr.* };
            i += 1;
        }
    }

    const cmp = struct {
        fn lessThan(ord: Order, a: Entry, b: Entry) bool {
            return switch (ord) {
                .most => a.v > b.v,
                .least => a.v < b.v,
            };
        }
    }.lessThan;
    std.mem.sort(Entry, entries, order, cmp);

    var sum: u32 = 1;
    for (0..3) |i| sum *= entries[i].k;
    return sum;
}

test {
    const input =
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    ;
    const result = try solve(input, .most);
    try std.testing.expectEqual(186276, result);
}

test {
    const input =
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    ;
    const result = try solve(input, .least);
    try std.testing.expectEqual(193050, result);
}

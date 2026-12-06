const std = @import("std");
const parseInt = std.fmt.parseInt;
const core = @import("core.zig");

pub fn solve(input: []const u8) !u32 {
    var edges: std.ArrayListUnmanaged(Edge) = .empty;
    defer edges.deinit(core.alloc);
    var it = std.mem.splitScalar(u8, input, '\n');
    while (it.next()) |l| {
        if (l.len == 0) break;
        const dash_idx = std.mem.findScalar(u8, l, '-').?;
        const a = try std.fmt.parseUnsigned(u32, l[0..dash_idx], 10);
        var adj_it = std.mem.splitScalar(u8, l[dash_idx + 1 ..], ',');
        while (adj_it.next()) |t| {
            const b = try std.fmt.parseUnsigned(u32, t, 10);
            try edges.append(core.alloc, .{ .a = a, .b = b });
        }
    }

    var center: ?u32 = null;
    while (center == null) {
        center = try dissolve(&edges);
    }

    return center.?;
}

pub fn dissolve(edges: *std.ArrayListUnmanaged(Edge)) !?u32 {
    var dict: std.AutoHashMapUnmanaged(u32, u8) = .empty;
    defer dict.deinit(core.alloc);
    for (edges.items) |e| {
        inline for (.{ e.a, e.b }) |n| {
            const gop = try dict.getOrPut(core.alloc, n);
            if (!gop.found_existing) gop.value_ptr.* = 0;
            gop.value_ptr.* += 1;
        }
    }

    var filtered: std.ArrayListUnmanaged(Edge) = .empty;
    defer filtered.deinit(core.alloc);
    for (edges.items) |e| {
        if (dict.get(e.a) == 4 and dict.get(e.b) == 4) {
            try filtered.append(core.alloc, e);
        }
    }

    const center: ?u32 = b: {
        if (filtered.items.len == 0) {
            var it = dict.iterator();
            while (it.next()) |e| {
                if (e.value_ptr.* == 4) break :b e.key_ptr.*;
            }
            unreachable;
        }
        break :b null;
    };

    edges.clearRetainingCapacity();
    try edges.appendSlice(core.alloc, filtered.items);

    return center;
}

pub const Edge = struct {
    a: u32,
    b: u32,
};

test {
    const input =
        \\7-8
        \\6-9,8
        \\1-4,6
        \\5-7,6,2
        \\9-2,4
        \\3-1
        \\8-3
    ;
    const result = try solve(input);
    try std.testing.expectEqual(6, result);
}

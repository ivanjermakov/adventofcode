const std = @import("std");
const parseInt = std.fmt.parseInt;
const core = @import("core.zig");
const Edge = @import("day6a.zig").Edge;

const layer_count = 20;

pub fn solve(input: []const u8, target: u32, control: [3][2]i32) ![2]i32 {
    var edges: std.ArrayListUnmanaged(Edge) = .empty;
    defer edges.deinit(core.alloc);

    {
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
    }

    var layers: std.ArrayListUnmanaged(std.AutoHashMapUnmanaged(u32, void)) = .empty;
    defer layers.deinit(core.alloc);
    defer for (layers.items) |*l| l.deinit(core.alloc);
    var center: ?u32 = null;
    {
        var edges_m: std.ArrayListUnmanaged(Edge) = try .initCapacity(core.alloc, edges.items.len);
        defer edges_m.deinit(core.alloc);
        try edges_m.appendSlice(core.alloc, edges.items);
        var layer: usize = 0;
        while (center == null) {
            try layers.append(core.alloc, .empty);
            defer layer += 1;

            var dict: std.AutoHashMapUnmanaged(u32, u8) = .empty;
            defer dict.deinit(core.alloc);
            for (edges_m.items) |e| {
                inline for (.{ e.a, e.b }) |n| {
                    const gop = try dict.getOrPut(core.alloc, n);
                    if (!gop.found_existing) gop.value_ptr.* = 0;
                    gop.value_ptr.* += 1;
                }
            }

            var filtered: std.ArrayListUnmanaged(Edge) = .empty;
            defer filtered.deinit(core.alloc);
            for (edges_m.items) |e| {
                if (dict.get(e.a) == 4 and dict.get(e.b) == 4) {
                    try filtered.append(core.alloc, e);
                }
                if (dict.get(e.a).? < 4) try layers.items[layer].put(core.alloc, e.a, {});
                if (dict.get(e.b).? < 4) try layers.items[layer].put(core.alloc, e.b, {});
            }

            center = b: {
                if (filtered.items.len == 0) {
                    var it = dict.iterator();
                    while (it.next()) |e| {
                        if (e.value_ptr.* == 4) break :b e.key_ptr.*;
                    }
                    unreachable;
                }
                break :b null;
            };

            edges_m.clearRetainingCapacity();
            try edges_m.appendSlice(core.alloc, filtered.items);
        }
    }

    const offset_target = findOffset(center.?, target, &edges, &layers);
    var offsets_control: [control.len][2]i32 = undefined;
    for (0..control.len) |i| offsets_control[i] = findOffset(center.?, @intCast(i + 1), &edges, &layers);

    const pos_center = b: {
        for (symmetries(offsets_control[0])) |sa| {
            const pa = .{ control[0][0] + sa[0], control[0][1] + sa[1] };
            for (symmetries(offsets_control[1])) |sb| {
                const pb = .{ control[1][0] + sb[0], control[1][1] + sb[1] };
                if (std.meta.eql(pa, pb)) {
                    for (symmetries(offsets_control[2])) |sc| {
                        const pc = .{ control[2][0] + sc[0], control[2][1] + sc[1] };
                        if (std.meta.eql(pa, pc)) break :b pa;
                    }
                }
            }
        }
        unreachable;
    };

    var pos_target_candidates: [8][2]i32 = undefined;
    for (symmetries(offset_target), 0..) |o, i| pos_target_candidates[i] = .{ pos_center[0] + o[0], pos_center[1] + o[1] };
    // std.debug.print("{any}\n", .{pos_target_candidates});

    // use cross nodes nearest to each light to figure out the direction of target node's cross nodes
    // target node position would be in a quadrant of the closest cross node
    return .{ 0, 0 };
}

fn findOffset(
    center: u32,
    target: u32,
    edges: *std.ArrayListUnmanaged(Edge),
    layers: *std.ArrayListUnmanaged(std.AutoHashMapUnmanaged(u32, void)),
) [2]i32 {
    const target_in_layer: i32 = b: {
        for (layers.items, 0..) |l, i| {
            if (l.contains(target)) break :b @intCast(i);
        }
        unreachable;
    };

    var cross_nodes: [4]u32 = @splat(0);
    {
        var i: usize = 0;
        for (edges.items) |e| {
            if (e.a != center and e.b != center) continue;
            const start = if (e.a == center) e.b else e.a;
            cross_nodes[i] = try traverseOutwards(start, layer_count - 2, @intCast(target_in_layer), edges, layers);
            i += 1;
        }
    }
    var cross_dists: [4]usize = undefined;
    for (cross_nodes, 0..) |n, i| {
        cross_dists[i] = traverseWithinLayer(n, target, @intCast(target_in_layer), edges, layers);
    }
    const target_offset: i32 = @intCast(std.mem.min(usize, &cross_dists));

    return .{ layer_count - target_in_layer, target_offset };
}

fn traverseOutwards(
    start: u32,
    layer_start: usize,
    layer_target: usize,
    edges: *std.ArrayListUnmanaged(Edge),
    layers: *std.ArrayListUnmanaged(std.AutoHashMapUnmanaged(u32, void)),
) !u32 {
    var layer = layer_start;
    var node = start;
    while (layer >= layer_target) {
        defer layer -= 1;
        for (edges.items) |e| {
            if (e.a != node and e.b != node) continue;
            const next = if (e.a == node) e.b else e.a;
            if (layers.items[layer].contains(next)) {
                node = next;
                break;
            }
        }
    }
    std.debug.assert(layers.items[layer_target].contains(node));
    return node;
}

fn traverseWithinLayer(
    start: u32,
    target: u32,
    layer: usize,
    edges: *std.ArrayListUnmanaged(Edge),
    layers: *std.ArrayListUnmanaged(std.AutoHashMapUnmanaged(u32, void)),
) usize {
    var dirs: [2]usize = @splat(0);
    var i: usize = 0;
    for (edges.items) |e| {
        if (e.a != start and e.b != start) continue;
        const prev = if (e.a == start) e.b else e.a;
        if (!layers.items[layer].contains(prev)) continue;
        dirs[i] = traverseWithinLayerInner(start, target, prev, layer, edges, layers);
        i += 1;
    }
    return @min(dirs[0], dirs[1]);
}

fn traverseWithinLayerInner(
    start: u32,
    target: u32,
    prev: u32,
    layer: usize,
    edges: *std.ArrayListUnmanaged(Edge),
    layers: *std.ArrayListUnmanaged(std.AutoHashMapUnmanaged(u32, void)),
) usize {
    if (start == target) return 0;
    for (edges.items) |e| {
        if (e.a != start and e.b != start) continue;
        const next = if (e.a == start) e.b else e.a;
        if (next == prev) continue;
        if (!layers.items[layer].contains(next)) continue;
        const d = traverseWithinLayerInner(next, target, start, layer, edges, layers);
        return d + 1;
    }
    unreachable;
}

fn symmetries(p: [2]i32) [8][2]i32 {
    const a = p[0];
    const b = p[1];
    return .{
        .{ a, b },
        .{ -a, -b },
        .{ a, -b },
        .{ -a, b },
        .{ b, a },
        .{ -b, -a },
        .{ b, -a },
        .{ -b, a },
    };
}

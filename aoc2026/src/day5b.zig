const std = @import("std");
const parseInt = std.fmt.parseInt;
const core = @import("core.zig");
const Button = @import("day5a.zig").Button;

pub fn solve(input: []const u8) !u32 {
    var buttons: std.ArrayListUnmanaged(Button) = .empty;
    defer buttons.deinit(core.alloc);
    {
        var it = std.mem.splitScalar(u8, input, ' ');
        while (it.next()) |inst| {
            if (inst.len == 0) break;
            try buttons.append(core.alloc, try Button.init(inst));
        }
    }

    var set: std.AutoHashMapUnmanaged(u32, void) = .empty;
    defer set.deinit(core.alloc);
    try traverse(buttons.items, &set, 0);

    var sum: u32 = 0;
    var it = set.keyIterator();
    while (it.next()) |k| sum += k.*;
    return sum;
}

fn traverse(buttons: []const Button, set: *std.AutoHashMapUnmanaged(u32, void), acc: u32) !void {
    for (buttons) |b| {
        const r = b.press(acc);
        if (r >= 10_000) continue;
        if (!set.contains(r)) {
            try set.put(core.alloc, r, {});
            try traverse(buttons, set, r);
        }
    }
}

test {
    const input = "[9] [*9] [/2] [1->9] [oct] [bksp]";
    const result = try solve(input);
    try std.testing.expectEqual(35332647, result);
}

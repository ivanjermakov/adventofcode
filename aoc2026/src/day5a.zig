const std = @import("std");
const parseInt = std.fmt.parseInt;
const core = @import("core.zig");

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
    for (0..buttons.items.len) |a| {
        for (0..buttons.items.len) |b| {
            for (0..buttons.items.len) |c| {
                var acc: u32 = 0;
                acc = buttons.items[a].press(acc);
                try set.put(core.alloc, acc, {});
                acc = buttons.items[b].press(acc);
                try set.put(core.alloc, acc, {});
                acc = buttons.items[c].press(acc);
                try set.put(core.alloc, acc, {});
            }
        }
    }

    var sum: u32 = 0;
    var it = set.keyIterator();
    while (it.next()) |k| sum += k.*;
    return sum;
}

const Button = struct {
    const Op = union(enum) {
        add: u32,
        mul: u32,
        div: u32,
        sub: struct { from: u8, to: u8 },
        oct,
        bksp,
    };

    op: Op,

    fn init(inst: []const u8) !Button {
        var self: Button = undefined;
        self.op = b: switch (inst[1]) {
            '*' => break :b .{ .mul = try parseInt(u32, inst[2..if (std.ascii.isDigit(inst[3])) 4 else 3], 10) },
            '/' => break :b .{ .div = try parseInt(u32, inst[2..3], 10) },
            'o' => break :b .oct,
            'b' => break :b .bksp,
            else => {
                if (inst[2] == '-') break :b .{
                    .sub = .{ .from = inst[1], .to = inst[4] },
                };
                break :b .{ .add = try parseInt(u32, inst[1..2], 10) };
            },
        };
        return self;
    }

    fn press(self: Button, acc: u32) u32 {
        return switch (self.op) {
            .add => |o| return acc * 10 + o,
            .mul => |o| return acc * o,
            .div => |o| return @divFloor(acc, o),
            .sub => |o| {
                var buf: [64]u8 = @splat(0);
                const s = std.fmt.bufPrint(&buf, "{}", .{acc}) catch unreachable;
                std.mem.replaceScalar(u8, s, o.from, o.to);
                return parseInt(u32, s, 10) catch unreachable;
            },
            .oct => {
                // https://en.wikipedia.org/wiki/Octal#:~:text=100-,An,112
                if (acc == 0) return 0;
                var n: u32 = acc;
                var i: u32 = 0;
                while (n != 0) : (n >>= 3) i = 10 * i + (n & 0b111);
                var res: u32 = 0;
                while (i != 0) : (i /= 10) res = 10 * res + i % 10;
                return res;
            },
            .bksp => return @divFloor(acc, 10),
        };
    }
};

test {
    try std.testing.expectEqual(3, (try Button.init("[3]")).press(0));
    try std.testing.expectEqual(33, (try Button.init("[3]")).press(3));
    try std.testing.expectEqual(0, (try Button.init("[*11]")).press(0));
    try std.testing.expectEqual(1353, (try Button.init("[*11]")).press(123));
    try std.testing.expectEqual(123, (try Button.init("[*1]")).press(123));
    try std.testing.expectEqual(16, (try Button.init("[/7]")).press(118));
    try std.testing.expectEqual(2, (try Button.init("[/7]")).press(16));
    try std.testing.expectEqual(808, (try Button.init("[1->8]")).press(101));
    try std.testing.expectEqual(8, (try Button.init("[0->8]")).press(0));
    try std.testing.expectEqual(173, (try Button.init("[oct]")).press(123));
    try std.testing.expectEqual(255, (try Button.init("[oct]")).press(173));
    try std.testing.expectEqual(2, (try Button.init("[bksp]")).press(26));
    try std.testing.expectEqual(0, (try Button.init("[bksp]")).press(2));
}

test {
    const input = "[9] [*9] [/2] [1->9] [oct] [bksp]";
    const result = try solve(input);
    try std.testing.expectEqual(4268, result);
}

const std = @import("std");
const core = @import("core.zig");

pub fn solve(input: []const u8) !u32 {
    var src: std.ArrayListUnmanaged(u8) = .empty;
    defer src.deinit(core.alloc);
    try src.appendSlice(core.alloc, "acc = 2026\n");
    var line_it = std.mem.splitScalar(u8, input, '\n');
    while (line_it.next()) |line| {
        const sep = std.mem.find(u8, line, " if");
        if (sep) |idx| {
            try src.appendSlice(core.alloc, line[idx + 1 ..]);
            try src.appendSlice(core.alloc, ": ");
            try src.appendSlice(core.alloc, line[0..idx]);
            try src.append(core.alloc, '\n');
        } else {
            try src.appendSlice(core.alloc, line);
            try src.append(core.alloc, '\n');
        }
    }
    try src.appendSlice(core.alloc, "print(acc)\n");

    var child = try std.process.spawn(core.io, .{ .argv = &.{ "python", "-c", src.items }, .stdout = .pipe });
    defer if (child.stdout) |stdout| stdout.close(core.io);
    var read_buffer: [4096]u8 = undefined;
    var reader = child.stdout.?.reader(core.io, &read_buffer);
    const output = try reader.interface.allocRemaining(core.alloc, .unlimited);
    defer core.alloc.free(output);
    const term = try child.wait(core.io);
    if (term.exited != 0) return error.Python;
    return std.fmt.parseInt(u32, std.mem.trim(u8, output, "\n"), 10);
}

test {
    const input =
        \\acc = acc + 48 if acc < 460
        \\acc = 1538 - acc
        \\acc = 2109 - acc if acc > 1055
        \\acc = acc + 513
        \\acc = acc + -8 if acc > 1554
        \\acc = 3937 - acc
        \\acc = 4773 - acc if acc > 2385
        \\acc = acc + 1 if acc > 2380
        \\acc = 4765 - acc if acc < 2382
        \\acc = acc + -1 if acc < 2384
        \\acc = 4769 - acc if acc < 2385
        \\acc = acc + -359
    ;
    const result = try solve(input);
    try std.testing.expectEqual(3545, result);
}

const std = @import("std");

pub var io: std.Io = undefined;
pub var alloc: std.mem.Allocator = undefined;

pub fn readInput(day: []const u8) ![]u8 {
    const path_exe = std.process.executableDirPathAlloc(io, alloc) catch unreachable;
    defer alloc.free(path_exe);
    const day_number = day[0 .. day.len - 1];
    const path = try std.fmt.allocPrint(alloc, "{s}/../../data/day{s}.txt", .{ path_exe, day_number });
    defer alloc.free(path);
    return std.Io.Dir.cwd().readFileAlloc(io, path, alloc, .unlimited);
}

pub const Pos2i = struct {
    x: i32 = 0,
    y: i32 = 0,

    pub fn add(a: Pos2i, b: Pos2i) Pos2i {
        return .{ .x = a.x + b.x, .y = a.y + b.y };
    }

    pub fn sub(a: Pos2i, b: Pos2i) Pos2i {
        return .{ .x = a.x - b.x, .y = a.y - b.y };
    }
};


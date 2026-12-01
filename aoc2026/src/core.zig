const std = @import("std");

pub var io: std.Io = undefined;
pub var alloc: std.mem.Allocator = undefined;

pub fn readInput(day: []const u8) ![]u8 {
    const path_exe = std.process.executableDirPathAlloc(io, alloc) catch unreachable;
    defer alloc.free(path_exe);
    const path = try std.fmt.allocPrint(alloc, "{s}/../../data/day{s}.txt", .{path_exe, day});
    defer alloc.free(path);
    return std.Io.Dir.cwd().readFileAlloc(io, path, alloc, .unlimited);
}

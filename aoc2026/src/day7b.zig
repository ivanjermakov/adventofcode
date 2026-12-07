const std = @import("std");
const parseInt = std.fmt.parseInt;
const core = @import("core.zig");
const Constraint = @import("day7a.zig").Constraint;

// plug this system of equations into a solver, solve for x0,x1
pub fn solve(input: []const u8) !void {
    var line_iter = std.mem.splitScalar(u8, input, '\n');
    while (line_iter.next()) |line| {
        if (line.len == 0) continue;
        const p = try Constraint.parse(line);
        switch (p.c) {
            .abs => |abs| {
                std.debug.print("{s}0={}\n", .{p.name, abs[0]});
                std.debug.print("{s}1={}\n", .{p.name, abs[1]});
            },
            .rel => |rel| {
                std.debug.print("{s}0={s}0+{}\n", .{p.name, rel.from, rel.p[0]});
                std.debug.print("{s}1={s}1+{}\n", .{p.name, rel.from, rel.p[1]});
            },
            .between => |b| {
                std.debug.print("{s}0=({s}0+{s}0)/2\n", .{p.name, b[0], b[1]});
                std.debug.print("{s}1=({s}1+{s}1)/2\n", .{p.name, b[0], b[1]});
            }
        }
    }
}

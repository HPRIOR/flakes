const std = @import("std");
const app = @import("app");

pub fn main(init: std.process.Init) !void {
    try std.Io.File.stdout().writeStreamingAll(init.io, app.greeting ++ "\n");
}

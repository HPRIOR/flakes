const std = @import("std");

pub const greeting = "Hello from sampleapp!";

test "greeting" {
    try std.testing.expectEqualStrings("Hello from sampleapp!", greeting);
}

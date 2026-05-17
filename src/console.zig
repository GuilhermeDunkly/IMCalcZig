const std = @import("std");

pub const IoBuffer = struct {
    io: std.Io,
    stdout_buffer: [1024]u8 = undefined,
    stdin_buffer: [256]u8 = undefined,

    pub fn init(io: std.Io) IoBuffer {
        return .{ .io = io };
    }

    pub fn print(self: *IoBuffer, comptime fmt: []const u8, args: anytype) !void {
        var writer = std.Io.File.stdout().writer(self.io, &self.stdout_buffer);

        try writer.interface.print(fmt, args);
        try writer.interface.flush();
    }
    pub fn read(self: *IoBuffer, comptime T: type) !T {
        var reader = std.Io.File.stdin().reader(self.io, &self.stdin_buffer);
        const line_or_eof = try reader.interface.takeDelimiter('\n');
        const line = line_or_eof orelse return error.EndOfFile;
        if (T == []const u8) return line;
        const type_T = @typeInfo(T);
        switch (type_T) {
            .int => {
                if (type_T.int.signedness == .signed) {
                    return std.fmt.parseInt(T, line, 10);
                } else {
                    return std.fmt.parseUnsigned(T, line, 10);
                }
            },
            .float => {
                return std.fmt.parseFloat(T, line);
            },
            else => @compileError("type not supported by the read function"),
        }
    }
};

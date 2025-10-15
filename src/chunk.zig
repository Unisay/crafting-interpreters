const std = @import("std");

pub const Value = i64;

pub const OpCode = enum(u8) {
    Constant = 0,
    Return = 1,
    Add = 2,

    pub fn toByte(self: OpCode) u8 {
        return @intFromEnum(self);
    }
};

pub const Chunk = struct {
    code: std.ArrayList(u8),
    constants: std.ArrayList(Value),
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator) Chunk {
        return Chunk{
            .code = std.ArrayList(u8){},
            .constants = std.ArrayList(Value){},
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *Chunk) void {
        self.code.deinit(self.allocator);
        self.constants.deinit(self.allocator);
    }

    pub fn appendOp(self: *Chunk, op: OpCode) !void {
        try self.code.append(self.allocator, op.toByte());
    }

    pub fn appendConstant(self: *Chunk, value: Value) !void {
        const len = self.constants.items.len;
        try self.constants.append(self.allocator, value);
        try appendOp(self, OpCode.Constant);
        try self.code.append(self.allocator, @intCast(len));
    }

    pub fn opCodes(self: *const Chunk) []const u8 {
        return self.code.items;
    }
};

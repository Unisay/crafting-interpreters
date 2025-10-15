const std = @import("std");
const chunk_mod = @import("chunk.zig");

pub const StderrWriter = struct {
    pub fn writer(self: *StderrWriter) std.io.AnyWriter {
        return .{
            .context = @ptrCast(self),
            .writeFn = writeFn,
        };
    }

    fn writeFn(_: *const anyopaque, bytes: []const u8) anyerror!usize {
        std.debug.print("{s}", .{bytes});
        return bytes.len;
    }
};

pub fn disassembleChunk(writer: anytype, chunk: *const chunk_mod.Chunk, name: []const u8) !void {
    var offset: usize = 0;
    const ops = chunk.opCodes();
    try writer.print("== Chunk \"{s}\" ({d} bytes) ==\n", .{ name, ops.len });
    while (offset < ops.len) {
        const byte = ops[offset];
        const opcode: chunk_mod.OpCode = @enumFromInt(byte);
        switch (opcode) {
            .Constant => {
                offset = try printConstantInstruction(writer, chunk, offset, "CONSTANT");
            },
            .Add => {
                offset = try printSimpleInstruction(writer, offset, "ADD");
            },
            .Return => {
                offset = try printSimpleInstruction(writer, offset, "RETURN");
            },
        }
    }
}

fn printSimpleInstruction(writer: anytype, offset: usize, name: []const u8) !usize {
    try writer.print("{d:0>4} {s}\n", .{ offset, name });
    return offset + 1;
}

fn printConstantInstruction(writer: anytype, chunk: *const chunk_mod.Chunk, offset: usize, name: []const u8) !usize {
    const constant_index = chunk.opCodes()[offset + 1];
    try writer.print("{d:0>4} {s:<16} {d:>4} '{d}'\n", .{ offset, name, constant_index, chunk.constants.items[constant_index] });
    return offset + 2; // Skip opcode + operand
}

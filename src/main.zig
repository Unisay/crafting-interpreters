const std = @import("std");
const chunk_mod = @import("chunk.zig");
const debug = @import("debug.zig");
const machine = @import("machine.zig");

pub fn main() !void {

    // Get an allocator (memory manager)
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    // Initialize a chunk
    var chunk = chunk_mod.Chunk.init(allocator);
    defer chunk.deinit();

    // Write bytecode to the chunk
    // Push 2 and 40, add them to get 42
    try chunk.appendConstant(2);
    try chunk.appendConstant(40);
    try chunk.appendOp(chunk_mod.OpCode.Add);
    try chunk.appendOp(chunk_mod.OpCode.Return);

    // Print bytecode from the chunk
    var stderr_writer = debug.StderrWriter{};
    try debug.disassembleChunk(stderr_writer.writer(), &chunk, "2 + 40 = 42");

    // Interpret the chunk
    var vm = machine.VM.init(allocator);
    defer vm.deinit();
    const result = vm.interpret(&chunk);

    std.debug.print("\n== evaluation result ==\n", .{});
    switch (result) {
        .Ok => |value| {
            std.debug.print("{d}\n", .{value});
        },
        .RuntimeError => |err| {
            // Print error type
            const error_name = switch (err.error_type) {
                .StackUnderflow => "Stack underflow",
                .AllocationFailed => "Allocation failed",
                .InvalidBytecode => "Invalid bytecode",
            };
            std.debug.print("Runtime Error: {s}\n", .{error_name});

            // Print instruction pointer and opcode
            if (err.ip < chunk.code.items.len) {
                const opcode: chunk_mod.OpCode = @enumFromInt(chunk.code.items[err.ip]);
                const opcode_name = switch (opcode) {
                    .Constant => "CONSTANT",
                    .Add => "ADD",
                    .Return => "RETURN",
                };
                std.debug.print("  at offset {d:0>4} ({s} instruction)\n", .{ err.ip, opcode_name });
            }

            // Print stack contents
            std.debug.print("  Stack: [", .{});
            for (err.stack, 0..) |value, i| {
                if (i > 0) std.debug.print(", ", .{});
                std.debug.print("{d}", .{value});
            }
            std.debug.print("]\n", .{});

            std.process.exit(1);
        },
    }
}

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
        .RuntimeError => return error.RuntimeError,
    }
}

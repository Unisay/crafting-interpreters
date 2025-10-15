const std = @import("std");
const chunk_mod = @import("chunk.zig");

pub const InterpretResult = union(enum) {
    Ok: chunk_mod.Value,
    RuntimeError,
};

pub const VM = struct {
    allocator: std.mem.Allocator,
    ip: usize,
    stack: std.ArrayList(chunk_mod.Value),

    pub fn init(allocator: std.mem.Allocator) VM {
        return VM{
            .allocator = allocator,
            .ip = 0,
            .stack = std.ArrayList(chunk_mod.Value){},
        };
    }

    pub fn deinit(self: *VM) void {
        self.stack.deinit(self.allocator);
    }

    pub fn interpret(self: *VM, chunk: *const chunk_mod.Chunk) InterpretResult {
        self.ip = 0;

        while (self.ip < chunk.code.items.len) {
            const opcode: chunk_mod.OpCode = @enumFromInt(chunk.code.items[self.ip]);

            switch (opcode) {
                .Constant => {
                    // Read constant index from next byte
                    const constant_index = chunk.code.items[self.ip + 1];
                    const value = chunk.constants.items[constant_index];

                    // Push value onto stack
                    self.stack.append(self.allocator, value) catch {
                        return InterpretResult.RuntimeError;
                    };

                    self.ip += 2; // Skip opcode + operand
                },
                .Add => {
                    // Pop two values, add them, push result
                    const b = self.stack.pop() orelse return InterpretResult.RuntimeError;
                    const a = self.stack.pop() orelse return InterpretResult.RuntimeError;
                    const result = a + b;

                    self.stack.append(self.allocator, result) catch {
                        return InterpretResult.RuntimeError;
                    };

                    self.ip += 1;
                },
                .Return => {
                    // Pop and return top of stack
                    const value = self.stack.pop() orelse return InterpretResult.RuntimeError;
                    return InterpretResult{ .Ok = value };
                },
            }
        }

        // Should never reach here - bytecode should end with Return
        return InterpretResult.RuntimeError;
    }
};

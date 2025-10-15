# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Zig implementation of "clox" from the book *Crafting Interpreters* by Robert Nystrom. It's a bytecode virtual machine for the Lox programming language, following the classic stack-based interpreter architecture.

## Build and Run Commands

### Using Nix (Recommended)

```bash
# Build and run clox in one command
nix run

# Build clox package (output in ./result/bin/clox)
nix build

# Enter development shell
nix develop
```

### Using Zig directly

```bash
# Build the interpreter
zig build

# Run the interpreter
./zig-out/bin/clox
```

The project uses Zig's standard build system with Nix flake integration. The executable is named `clox` and builds to `zig-out/bin/` (or `result/bin/` when using Nix).

## Architecture

### Core Components

The interpreter follows a classic bytecode VM architecture with clear separation of concerns:

**Chunk (chunk.zig)** - Bytecode container
- Stores raw bytecode in `code: ArrayList(u8)`
- Stores constant values in `constants: ArrayList(Value)`
- `appendOp()` writes single-byte opcodes
- `appendConstant()` writes a Constant opcode + index operand (2 bytes total)

**VM (machine.zig)** - Execution engine
- Maintains execution state separate from bytecode
- `ip: usize` - Instruction pointer tracking current bytecode position
- `interpret()` is the main execution loop (currently stubbed)
- Returns `InterpretResult` enum (Ok or RuntimeError)

**Debug (debug.zig)** - Disassembly utilities
- `disassembleChunk()` prints human-readable bytecode
- Iterates through bytecode using offset pattern (same pattern needed for VM interpret loop)
- Simple opcodes advance offset by 1, Constant advances by 2 (opcode + operand)

### Bytecode Format

- **Value type**: Currently `i64` (chunk.zig:3)
- **OpCode enum**: Tagged with explicit u8 values for byte compatibility
  - `Constant = 0` (2-byte instruction: opcode + constant pool index)
  - `Return = 1` (1-byte instruction)

### Instruction Pointer Pattern

The VM's `ip` field follows the same iteration pattern as `debug.zig:19-33`:
- Read opcode at `chunk.code[ip]`
- Match on opcode type
- Simple instructions increment `ip` by 1
- Instructions with operands increment `ip` by 2 (or more for multi-byte operands)

This pattern is critical for implementing the main VM execution loop.

### Memory Management

All components use explicit allocator passing:
- Main uses `GeneralPurposeAllocator` with proper defer cleanup
- Chunk and VM store allocator references for dynamic allocations
- Follow Zig's explicit deinit pattern: every init() needs a corresponding defer deinit()

## Development Notes

### Adding New Opcodes

1. Add enum value to `OpCode` in chunk.zig
2. Add builder method to Chunk if needed (like `appendConstant()`)
3. Add disassembly case in debug.zig `disassembleChunk()` switch
4. Add execution case in machine.zig `interpret()` switch (when implemented)

### VM Implementation Pattern

When implementing the VM interpret loop, follow this structure:
```zig
self.ip = 0;  // Reset instruction pointer
while (self.ip < chunk.code.items.len) {
    const opcode: OpCode = @enumFromInt(chunk.code.items[self.ip]);
    switch (opcode) {
        .Constant => {
            // Read operand at self.ip + 1
            // Push value to stack
            self.ip += 2;
        },
        .Return => {
            // Pop and print top of stack
            self.ip += 1;
            return .Ok;
        },
    }
}
```

### Current Implementation Status

The project is in early development:
- ✅ Bytecode chunk structure
- ✅ OpCode definitions (Constant, Return)
- ✅ Disassembly/debugging utilities
- ✅ VM structure with instruction pointer
- ⏳ VM interpret loop (stubbed, needs implementation)
- ⏳ Stack-based value execution
- ⏳ Additional opcodes (arithmetic, logic, control flow)
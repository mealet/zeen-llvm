# Zeen LLVM
Bindings of **[LLVM](https://llvm.org/)** C API for [Zeen](https://zeen-lang.tech) programming language.

## Installation
Install with [Zora](https://zeen-lang.tech/toolchain/package-manager/)
```bash
zora add https://github.com/mealet/zeen-llvm
zora check
```

## Example
**"Hello, World!"** program example:
```zeen
use llvm.core;
use llvm.target;
use llvm.types;

fn main() {
  // Context, module and IR builder
  const ctx = LLVMContextCreate();
  const module = LLVMModuleCreateWithNameInContext("hello", ctx);
  const builder = LLVMCreateBuilderInContext(ctx);

  // `i32 main() { ... }`
  const int32 = LLVMInt32TypeInContext(ctx);
  const main_type = LLVMFunctionType(int32, nullptr, 0, 0);
  const main_fn = LLVMAddFunction(module, "main", main_type);
  const entry = LLVMAppendBasicBlockInContext(ctx, main_fn, "entry");

  LLVMPositionBuilderAtEnd(builder, entry);

  // `puts("Hello, World!")`, string is global
  const message = LLVMBuildGlobalString(builder, "Hello, World!", "message");
  const char_ptr = LLVMPointerTypeInContext(ctx, 0);
  const puts_type = LLVMFunctionType(int32, &{char_ptr}[0], 1, 0);
  const puts_fn = LLVMAddFunction(module, "puts", puts_type);

  let _ = LLVMBuildCall2(builder, puts_type, puts_fn, &{message}[0], 1, "puts_call");

  // `return 0`
  let _ = LLVMBuildRet(builder, LLVMConstInt(int32, 0, 0));

  // Targets initialization
  LLVMInitializeNative();

  const triple = LLVMGetDefaultTargetTriple();
  let target: LLVMTargetRef = nullptr;
  let error = @as([*]char, nullptr);

  if (LLVMGetTargetFromTriple(triple, &target, &error) != 0) {
    @panic("unknown target triple");
  }

  // PIC is required, or clang cannot link the object as PIE
  const cpu = LLVMGetHostCPUName();
  const features = LLVMGetHostCPUFeatures();
  const machine = LLVMCreateTargetMachine(
    target,
    triple,
    cpu,
    features,
    LLVMCodeGenLevelDefault,
    LLVMRelocPIC,
    LLVMCodeModelDefault,
  );

  // The data layout and triple are required module attributes
  const data = LLVMCreateTargetDataLayout(machine);
  const layout = LLVMCopyStringRepOfTargetData(data);

  LLVMSetDataLayout(module, layout);
  LLVMSetTarget(module, triple);

  // Emmiting object file
  if (LLVMTargetMachineEmitToFile(machine, module, "hello.o", LLVMObjectFile, &error) != 0) {
    @panic("failed to emit object file");
  }

  @println("Emmited `hello.o`");

  LLVMDisposeMessage(layout);
  LLVMDisposeTargetData(data);
  LLVMDisposeTargetMachine(machine);
  LLVMDisposeMessage(cpu);
  LLVMDisposeMessage(features);
  LLVMDisposeMessage(triple);
  LLVMDisposeBuilder(builder);
  LLVMDisposeModule(module);
  LLVMContextDispose(ctx);
}
```

Run:
```
zora run
gcc -o hello hello.o
./hello
```

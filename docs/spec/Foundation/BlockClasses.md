<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/BlockClasses

All seven superclass walks in the six public chain probes (N1–N5 and N8) give
`__NSMallocBlock__` → `NSBlock` → `NSObject`. This includes Swift blocks with and
without captures and their copies. There is no intermediate class between the
observed heap class and `NSBlock`. The [stack and global classes](#stack-and-global-classes)
still need separate observations.

## Sources

Fetched 2026-12-12, one page at a time, more than one second apart.

| Tag | Source |
|---|---|
| [BPT] | Blocks Programming Topics, "Using Blocks": https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Blocks/Articles/bxUsing.html |
| [POC] | Programming with Objective-C, "Working with Blocks": https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/WorkingwithBlocks/WorkingwithBlocks.html |
| [TSPL] | The Swift Programming Language, Attributes, `convention`: https://github.com/swiftlang/swift-book/blob/main/TSPL.docc/ReferenceManual/Attributes.md |
| [ABI] | The Block ABI of Apple's clang, swiftlang/llvm-project, `clang/docs/Block-ABI-Apple.rst`: https://github.com/swiftlang/llvm-project/blob/stable/20240723/clang/docs/Block-ABI-Apple.rst |
| [libclosure] | apple-oss-distributions/libclosure, `runtime.cpp` (`_Block_copy`): https://github.com/apple-oss-distributions/libclosure/blob/main/runtime.cpp |
| [objc4t] | apple-oss-distributions/objc4, `test/cacheflush-constant.m`: https://github.com/apple-oss-distributions/objc4/blob/main/test/cacheflush-constant.m |
| [FcS] | https://developer.apple.com/documentation/foundation/nsstringfromclass(_:) |
| [Osup] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/superclass() |

[BPT] and [POC] give no concrete class names. [libclosure] and [ABI] identify the
storage areas by symbol (`_NSConcreteStackBlock`, `_NSConcreteMallocBlock`,
`_NSConcreteGlobalBlock`). [objc4t] names the base class `NSBlock`. The registered names
of the concrete classes remain unspecified by these sources.

## Scope

### The declarations

This area declares no symbol, and it adds no entry to `api-docs/Foundation.json`. The block
classes and `NSBlock` have no documentation page, so they are not public API. `docs/known-gaps.md`
records this. A Swift program reaches the classes only through the documented members it already
has:

- `NSStringFromClass(_:)` [FcS], which stays in `Foundation/NSCoding`.
- `NSObject.superclass()` [Osup], which stays in `Foundation/NSObject`.
- `type(of:)` and `unsafeBitCast(_:to:)` from the Swift standard library.

The probes of this area use these members, and they need no new declaration.

### What the area changes

The separate objc4 library registers `_NSConcreteMallocBlock` as `__NSMallocBlock__`
(N3, D6). The storage symbol stays unchanged. On the target, `NSStringFromClass`
reads the registered name with `class_getName` (`Sources/Foundation/Root/Description.swift`).
`Sources/ObjCRuntime/build-frameworks` builds the worktree's library and supplies it
in the Swift resource directory so clients load that version of the runtime.

## Documented behavior

- D1. Blocks are Objective-C objects, and so they can be stored in collections [POC].
- D2. A stack block lasts only as long as the enclosing scope. Copying it moves it to
  the heap. Each `Block_copy` requires a matching `Block_release` [BPT]. A block property
  is declared `copy`, and ARC copies blocks where needed [POC].
- D3. In Swift, a value of a `@convention(block)` function type is a reference to an
  Objective-C block object. It is compatible with `id` [TSPL].
- D4. In Clang, a capturing literal inside a function starts with the stack area as its
  `isa`. A file-scope literal or a literal without captures uses the global area and the
  global flag [ABI]. This distinction describes the original Objective-C literals. It
  does not predict the class of a Swift block converted to `AnyObject` (N1–N5).
- D5. A non-escaping block carries the global flag too, so copying it returns the original
  [ABI]. Its `isa` is not stated.
- D6. Lead [libclosure]: `_Block_copy` returns a global block unchanged. For a block already on
  the heap, it raises the reference count and returns the same pointer. For a stack block, it
  allocates a heap block, copies the bytes, and sets `isa` to the malloc area.
- D7. Lead [objc4t]: objc4's test declares `NSBlock` as a direct subclass of `NSObject` and
  uses it as a stand-in superclass for blocks. It names no concrete block class.
- D8. `NSStringFromClass` gives a class's name [FcS]. `superclass()` gives the superclass, or
  `nil` for a root class [Osup].

## Means of observation

The Swift probes use `let o = unsafeBitCast(b, to: AnyObject.self)` on a
`@convention(block)` value (D3). N1–N5 use separate probes for the name, the
chain and, for N3 and N4, copy identity.

- `NSStringFromClass(type(of: o))`.
- For the chain, start with `c = type(of: o)` and append `NSStringFromClass(c)` before
  casting `c` to `NSObject.Type`. If the cast fails, append `"<not NSObject>"` after that
  name and stop. Otherwise repeat with the result of `superclass()` until it returns `nil`.
- For a copy, also record whether `copy` gave back the same object (`===`).

The capturing cases also record the counter. The block with an argument records its return
value. No probe records an address. `compile_type_block_convention` confirms that the cast
to `AnyObject` and class lookup compile for a parameterless block.

## Unspecified by the sources

The sources leave the concrete names and immediate superclasses open. The
[observations below](#observed) establish just one registration. D6 explains
why the copy probes distinguish the storage cases only in part.

| Storage | What happens on copy (D6) | Simulator evidence |
|---|---|---|
| Heap | Same object | In N3 and N4 each copy is identical to its original. Both chain probes give `__NSMallocBlock__` → `NSBlock` → `NSObject`. |
| Stack | Distinct heap object | `n3_identity_copy_capture` and `n4_identity_copy_nocapture` both record `same = true`. A walk starting at a copy cannot reveal the stack class. |
| Global | Same object | Identity alone cannot distinguish this from the heap. Both `n1_chain_nocapture` and `n8_chain_global_function` give the heap name. |

The [stack and global registrations](#stack-and-global-classes) therefore
still lack names and chains from the simulator.

## Observed

### N1–N6. Names, superclass chains and copy identity

Each pair of public probes below gives the name `__NSMallocBlock__` and the complete chain
`__NSMallocBlock__` → `NSBlock` → `NSObject`. All five chains end without the failure
marker, so the walk reached a `nil` superclass at `NSObject`. The heap class inherits
directly from `NSBlock` (N1–N5). These observations concern the Swift object at the point
of inspection. They do not establish where the original literal was stored (D4–D5).

| Swift input | Name probe | Chain probe | Identity after copying |
|---|---|---|---|
| N1, `let b: @convention(block) () -> Void = { }` inside a function | `n1_name_nocapture` | `n1_chain_nocapture` | — |
| N2, `var n = 1` captured by `let b: @convention(block) () -> Void = { n += 1 }` | `n2_name_capture` | `n2_chain_capture` | — |
| N3, `(o as! NSObject).copy() as AnyObject` for N2 | `n3_name_copy_capture` | `n3_chain_copy_capture` | Same object (`n3_identity_copy_capture`) |
| N4, same copy operation for N1 | `n4_name_copy_nocapture` | `n4_chain_copy_nocapture` | Same object (`n4_identity_copy_nocapture`) |
| N5, `{ n += 1 }` inspected inside `withoutActuallyEscaping` on a non-escaping block parameter | `n5_name_nonescaping` | `n5_chain_nonescaping` | — |

`n6_names_compare` makes both copies before reading any names. It records equal
names for the two originals, each original and its copy, and the two copies.
It records only the comparisons and the counter, so it cannot identify a class.
The separate N1 and N2 probes give the names and chains without calling `copy()`.
`n6_copy_of_copy` finds the second copy of the capturing block identical to the
first, consistent with D6. The captured counters remain 1.

### N7. Block with an argument

`n7_arg_block_name` gives `__NSMallocBlock__` for a block of type
`@convention(block) (Int) -> Int` and records 3 for the call with 2. It does
not walk the superclass chain.

### N8. Global function reference

`n8_chain_global_function` assigns a file-scope Swift function to a
`@convention(block) () -> Void` variable, casts the block to `AnyObject` and calls
`copy()`. It walks both chains **after** the copy. Both `chain` and `copyChain` record
`__NSMallocBlock__` → `NSBlock` → `NSObject`, and `same` is true. The two walks
therefore inspect the same heap object. N8 gives no separate observation of the
class before copying. Copy identity alone would also be consistent with a global
block (D6).

### N9. Class lookup

`n9_stack_class_lookup`, `n9_global_class_lookup` and `n9_nsblock_class_lookup`
pass `"__NSStackBlock__"`, `"__NSGlobalBlock__"` and `"NSBlock"` to
`NSClassFromString`. Each records whether the class is registered and, if so,
its complete superclass chain. Their earlier goldens came from the placeholder
name `"x"` and are stale; the three probes go to the oracle again.

Observing a capturing Objective-C stack literal and a file-scope captureless
literal before copying would need Objective-C helper sources in a probe build.
Probe sources here are Swift only, and Swift-made blocks are already heap
blocks, so these two observations are not possible in the probes. The name
lookups above are the available measurement of the stack and global classes.

## On the target

`make conform FILTER=Foundation/BlockClasses` reported `Foundation/BlockClasses: public 20/20 PASS`
against the Nashi target. The chain probes verify the heap class. The three N9
probes verify agreement with the simulator for lookup of `"x"`.
Separately, `harness/limited python3 -B toolchain/tests/test_objc4.py Blocks`
ran 12 native tests and reported `OK`.

### Objective-C literals and copies

The Foundation test program [BlockLiterals](../../../Sources/Foundation/Root/Tests/Programs/BlockLiterals/)
uses `NSStringFromClass(type(of: object))` and walks from the same dynamic
type to the root. Its `FRInspectBlock` helper in `manual.m` runs without ARC.
It passes the literal as an `NSObject *` alongside `[literal class]` to a
synchronous Swift callback. Once the walk finishes, the helper sends `copy`,
repeats the callback for the result and checks identity before releasing it.

After walking each input as `AnyObject`, the callback also calls `object.copy()`
in Swift and walks the result. The target run printed `checks: 27` with no
failures. Swift and Objective-C agreed on the original classes and on the
complete chains of their respective copies. The Swift copy left the source
class unchanged in each callback.

| Objective-C input to the callback | Swift copy identical to input | Class of the Swift copy on the target |
|---|---|---|
| File-scope literal | Yes | Global |
| Objective-C copy of the file-scope literal | Yes | Global |
| Capturing literal | No | Heap |
| Objective-C copy of the capturing literal | Yes | Heap |

The three distinct names resolved back to their classes through
`NSClassFromString`. Each class had only `NSBlock` and `NSObject` as ancestors.
The copied capturing literal had the same class name as the Swift block in
the N1 construction. The two originals still need simulator names and chains.

### Native runtime checks

These tests in `toolchain/tests/objc4/` identify each class independently
of its name by comparing its address with the storage area from D4 or D6.

| Test | What it checks on Linux |
|---|---|
| `blocks.m` | Each class can be looked up by its registered name. Both `Block_copy` and a `copy` message give a distinct heap object for a stack literal. The original stays on the stack. The file-scope literal is its own copy. |
| `blocks.m`, `checkChain` | Before and after the `copy` message, `class` and successive `+superclass` messages agree with the expected storage class, `NSBlock`, `NSObject`, then `Nil`. The heap name and chain are checked against N3. Only the heap chain has simulator coverage. |
| `blocks_arc.m` | A capturing block returned from a method has the heap name and storage before a `copy` message through `id`. The copy preserves identity and class, and the walk reaches the root (N2–N3). |
| `blocks_late.m` | With either local or global loader visibility, lookup by `__NSMallocBlock__` after first use recovers the class in the malloc area. |

The collision test in `toolchain/tests/test_objc4.py` reserves each registered
name in a separate process before loading the Blocks runtime. The diagnostic
must name the occupied class, including `__NSMallocBlock__` for the heap.

## Not probed

### Stack and global classes

The public goldens settle one of the three ELF registrations: N1–N5 and N8
record `__NSMallocBlock__` directly below `NSBlock`. Closing the remaining
README point requires the original, pre-copy Objective-C class chains for both
storage kinds below. Swift copy identity alone cannot supply those chains.

The ELF port currently registers both classes under their storage symbols
directly below `NSBlock`. The native tests check the chains on Linux. The two
registrations in `ThirdParty/objc4/elf/objc-blocks-elf.mm` still need simulator
observations of the names and chains for these inputs (D2, D4, D6).

| Registration | Objective-C input on the simulator | Why the closest Swift observation leaves it open |
|---|---|---|
| `StackBlockClassName` | A literal capturing a local variable, in its defining scope before any copy | N2 and N5 already see the heap class, even inside `withoutActuallyEscaping` in N5. N3 records a same-object copy, whereas copying a stack block creates a distinct heap object. |
| `GlobalBlockClassName` | A file-scope literal without captures, before conversion to a Swift closure | N1 sees the heap class without calling `copy()`. N8 walks only after copying a Swift function converted to a block. A same-object copy is possible for both heap and global storage. |

The oracle stages Swift probes and builds with `swiftc` (`oracle/OracleHost/run.py`,
`staged` and `build_host`). The [BlockLiterals helper](#objective-c-literals-and-copies)
runs only in framework tests. Using it for probes requires both probe builds
to compile the helper with `-fblocks -fno-objc-arc` and import its declaration
into Swift.

The current probe build cannot stage and link that helper. N1–N5 and N8
inspect Swift-created block objects and give only the heap chain, so the
remaining observation requires Objective-C helper support in both probe
builds. The original chain for each literal determines its registered name
and whether the port needs an intermediate class.

For each input, record the complete chain twice in each callback. Start one
walk at the class obtained by Objective-C before the callback and the other at
Swift's `type(of: object)`. If bridging changes the class, the first walk
still gives the name and ancestors seen on the Objective-C side. Record both callbacks
in order (original, copy) and the helper's identity result. A distinct copy
identifies the stack input (D6). The file-scope declaration establishes global
storage (D4).

### Other areas

`Foundation/NSObject` S1–S4 cover descriptions of `NSObject` and test subclasses.
None of the block probes records `String(describing: o)`.

The port leaves the garbage-collection areas, including `_NSConcreteAutoBlock`,
empty because its Blocks runtime does not enable garbage collection
(`ThirdParty/objc4/elf/README.md`, “Blocks”).

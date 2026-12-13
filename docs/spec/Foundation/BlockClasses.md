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

The N1–N5 chain probes and `n8_chain_global_function` resolve the Swift class
and its immediate superclass as `__NSMallocBlock__` and `NSBlock`. For the
capturing case, `n3_identity_copy_capture` records `same = true`. A stack block
would have produced a distinct copy (D6). For the noncapturing case,
`n4_identity_copy_nocapture` also records `same = true`. Both global and heap
blocks can give that result (D6), so the name in `n1_chain_nocapture` is
essential to identifying the observed class.

## Boundaries and interactions

- On the target, `toolchain/tests/objc4/blocks.m` checks that passing each class's
  `class_getName` result to `objc_getClass` recovers the class. For a copied capturing
  block it also compares `object_getClassName` with the name from N3. These are native
  runtime checks. The simulator probes read names with `NSStringFromClass`.
- `Foundation/NSObject` S1–S4 cover descriptions of `NSObject` and test subclasses.
  None of the block probes records `String(describing: o)`.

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

## On the target

`make conform FILTER=Foundation/BlockClasses` reported 17/17 public probes passing
against the Nashi target. Separately, `harness/limited python3 -B toolchain/tests/test_objc4.py Blocks`
ran 12 native tests and reported `OK`.

### Objective-C literals and copies

The Foundation test program [BlockLiterals](../../../Sources/Foundation/Root/Tests/Programs/BlockLiterals/)
uses `NSStringFromClass(type(of: object))` and walks from the same dynamic
type to the root. Its `FRInspectBlock` helper in `manual.m` runs without ARC.
It passes the literal as an `NSObject *` alongside `[literal class]` to a
synchronous Swift callback. Once the walk finishes, the helper sends `copy`,
repeats the callback for the result and checks identity before releasing it.

The target run of BlockLiterals printed `checks: 17` with no failures. In all
four callbacks Swift's `type(of:)` agreed with the class obtained in Objective-C
before crossing the language boundary. The names of the
global literal, capturing literal and copied capturing literal were distinct.
Each name resolved back to its class through `NSClassFromString`. All four walks
had `NSBlock` and `NSObject` as their only ancestors. Only the global literal
was its own copy. The copied capturing literal had the same class name as the
Swift block constructed as in N1. These checks leave the two original names
unconstrained by the port's placeholder spellings.

The N3 probes inspect a copy of a Swift block. On the target, the native test
`toolchain/tests/objc4/blocks.m` also exercises the transition that N3 cannot show.
It checks that a capturing Objective-C literal uses `_NSConcreteStackBlock` before
`Block_copy` and that the copy uses `_NSConcreteMallocBlock` (D4, D6). It also sends
`[stack copy]` and checks both classes afterwards. The original still uses the stack
area and the distinct copy uses the malloc area. The test checks the heap class name
against `n3_name_copy_capture` and the hierarchy through the root against
`n3_chain_copy_capture`. The storage symbols identify the classes in that test
independently of their registered names.

The same native test inspects a file-scope Objective-C literal before sending
`copy`. It checks that the original and result both use `_NSConcreteGlobalBlock`
and are the same object (D4, D6). This exercises a different input from the Swift
function reference in N8.

For each literal before copying and each result of sending `copy`, `checkChain`
compares `[block class]` with the expected storage area. It sends `+superclass`
at each step and checks for `NSBlock`, `NSObject`, then `Nil`. These checks exercise
message dispatch separately from `class_getSuperclass`. Only the heap chain has
a simulator observation for comparison.

### Copying a heap block under ARC

In `toolchain/tests/objc4/blocks_arc.m`, a method returns a block that captures
an object and a multiplier. The test checks its storage and registered name
before sending `copy` through an `id` reference. It then checks identity, class
and the superclass chain through the root. This covers the same-object copy
seen in N3 separately from the stack-to-heap copy above.

### Registration when the Blocks runtime loads later

- In `objc4/blocks_late.m`, after first use of a block, looking up
  `__NSMallocBlock__` must recover the class of the copied block. The test
  independently identifies that class by the runtime's `_NSConcreteMallocBlock`
  storage area, with both local and global loader visibility.
- The collision test reserves each block class name in a separate process before
  loading the Blocks runtime. The port must report the occupied class name,
  which for the heap class is `__NSMallocBlock__`.

## Not probed

### Stack and global classes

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
runs only in framework tests. To use this method on the simulator, both probe
builds need to compile a helper with `-fblocks -fno-objc-arc` and import its
declaration into Swift. For both literals, record the original and copied
chains and copy identity. Check Swift's dynamic type against the class passed
by Objective-C on each walk. A distinct copy identifies the stack input (D6),
but if the class changes on entry to Swift, the Swift walk will miss that
input. The file-scope declaration establishes global storage (D4).

### Other areas

The port leaves the garbage-collection areas, including `_NSConcreteAutoBlock`,
empty because its Blocks runtime does not enable garbage collection
(`ThirdParty/objc4/elf/README.md`, “Blocks”).

<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/BlockClasses

Spec memo for the classes of Objective-C blocks as a Swift program sees them: the class name
that `NSStringFromClass(type(of:))` gives for a block object, and the superclass chain of that
class up to the root class. It covers three blocks: one that captures nothing, one that captures
a value, and a copy. The Swift probes reached only the heap class. The observations below
settle its name and superclass in `ThirdParty/objc4/elf/objc-blocks-elf.mm` and the ELF README.

Every statement under "Documented behavior" is my summary of the cited source. Nothing is
quoted. "Unspecified" marks what the sources leave open. Each item names the inputs that make the
open answers differ and the value a probe records to tell them apart (R59). When a source and the
oracle disagree, the oracle decides (PROMPT.md §3).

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

The probes are Swift programs. For a block value `b` of type `@convention(block) () -> Void`,
the probes use `let o = unsafeBitCast(b, to: AnyObject.self)` (D3). Separate probes record
the following observations for each case.

- `NSStringFromClass(type(of: o))`.
- For the chain, start with `c = type(of: o)` and append `NSStringFromClass(c)` before
  casting `c` to `NSObject.Type`. If the cast fails, append `"<not NSObject>"` after that
  name and stop. Otherwise repeat with the result of `superclass()` until it returns `nil`.
- For a copy, also record whether `copy` gave back the same object (`===`).

The capturing cases also record the counter. The block with an argument records its return
value. No probe records an address. `compile_type_block_convention` confirms that the cast
to `AnyObject` and class lookup compile for a parameterless block.

## Unspecified by the sources

The sources leave open which class Swift exposes and whether it inherits directly
from `NSBlock`. The N1–N5 chain probes and `n8_chain_global_function` all show
`__NSMallocBlock__` directly below `NSBlock`. The N3 and N4 identity probes and
`n8_chain_global_function` all record the same object after copying. This is consistent
with D6 for a heap block. Identity alone cannot distinguish a heap block from a
global one.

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
The separate N1 and N2 probes give the names and chains without calling `copy()`.
`n6_copy_of_copy` finds the second copy of the capturing block identical to the
first, consistent with D6. The captured counters remain 1.

### N7. Block with an argument

`n7_arg_block_name` gives `__NSMallocBlock__` for a block of type
`@convention(block) (Int) -> Int` and records 3 for the call with 2.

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

The oracle stages each probe as a Swift file and builds the app with `swiftc`
(`oracle/OracleHost/run.py`, `staged` and `build_host`). The host and ProbeKit also
use Swift sources only. There is no build step for an Objective-C helper to create
the literals below. N1–N5 inspect Swift blocks converted to `AnyObject`.
Even `n5_name_nonescaping` and `n5_chain_nonescaping` see the heap class inside
`withoutActuallyEscaping`. This does not establish that every Swift conversion
produces a heap block.

The native test identifies stack and global blocks by their storage symbols on Linux.
It cannot establish their simulator names or chains. The ELF README therefore leaves
`StackBlockClassName` and `GlobalBlockClassName` open. The port still uses their area
names and makes both direct subclasses of `NSBlock`.

Neither the non-escaping parameter (N5) nor the global function reference (N8)
exposes a second class. To settle both cases, observe these Objective-C literals
on the simulator (D2, D4, D6).

| Literal | When to inspect | Copy identity check |
|---|---|---|
| A block capturing a local variable | In its defining scope, before any copy, including an ARC copy | A stack block's copy must be a distinct object. |
| A file-scope block without captures | Before conversion to a Swift closure | A global block's copy must be the same object. |

Record each original's name and superclass chain through the root **before**
calling `copy`, then repeat the walk on the result and compare object identity.
An Objective-C helper compiled without ARC could do both walks in the defining
scope and return only the strings and identity results to Swift. Passing the
blocks back to Swift for inspection would leave the original storage in doubt.
The missing observations are tracked in `docs/known-gaps.md`.

### Other areas

The port leaves the garbage-collection areas, including `_NSConcreteAutoBlock`,
empty because its Blocks runtime does not enable garbage collection
(`ThirdParty/objc4/elf/README.md`, “Blocks”).

### Review finding on stack and global observations

The two requested literal probes need Objective-C support in the Swift-only
oracle build described above. In particular, `n6_names_compare` records only
equalities, and `n7_arg_block_name` records no superclass chain. Neither fills
the gap left by N1–N5 and N8. The ELF README keeps both registrations open
pending the two observations in [Stack and global classes](#stack-and-global-classes).

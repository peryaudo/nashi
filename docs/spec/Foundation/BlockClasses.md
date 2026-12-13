<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/BlockClasses

For the noncapturing, capturing and copied capturing Swift blocks, N1–N3
record `__NSMallocBlock__` from `NSStringFromClass(type(of:))` and walk
`__NSMallocBlock__` → `NSBlock` → `NSObject`. N4–N5 record the same name
and chain. In N8, both the global function reference and the file-scope
Swift block literal have this chain before copying. The copy of the global
function reference has the same chain. N10 records `__NSMallocBlock__`
before and after copying local and file-scope Swift literals, with and without
captures. The N9 lookups show `__NSStackBlock__` and `__NSGlobalBlock__`
as direct subclasses of `NSBlock`, which inherits from `NSObject`. N11
records the heap class in the receiving method for both non-escaping block
arguments and the same object after copying each one. N12 records that both
local Swift block objects are malloc allocations before an explicit copy. N13
records the global class and chain for both Dispatch destructor constants,
and the same chain and object identity after copying the FREE constant. N14
records the stack class on a Swift-generated Objective-C completion handler
and the heap class on its distinct copy.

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
| [Bh] | apple-oss-distributions/libclosure, `Block.h` (fetched 2026-12-13): https://github.com/apple-oss-distributions/libclosure/blob/main/Block.h |
| [msz] | `malloc_size(3)` manual page (fetched 2026-12-13): https://developer.apple.com/library/archive/documentation/System/Conceptual/ManPages_iPhoneOS/man3/malloc_size.3.html |
| [LDd] | apple-oss-distributions/libdispatch, `src/data.c` and `src/data.m` (fetched 2026-12-13): https://github.com/apple-oss-distributions/libdispatch/blob/main/src/data.c |
| [LDh] | apple-oss-distributions/libdispatch, `dispatch/data.h` (fetched 2026-12-13): https://github.com/apple-oss-distributions/libdispatch/blob/main/dispatch/data.h |
| [DDf] | https://developer.apple.com/documentation/dispatch/dispatch_data_destructor_free |
| [DDm] | https://developer.apple.com/documentation/dispatch/dispatch_data_destructor_munmap |
| [SGB] | swiftlang/swift, `lib/SILGen/SILGenBridging.cpp`, `main` branch (fetched 2026-12-13): https://github.com/swiftlang/swift/blob/main/lib/SILGen/SILGenBridging.cpp |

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
- `NSClassFromString(_:)`, used for the class lookups in N9.
- `NSObject.superclass()` [Osup], which stays in `Foundation/NSObject`.
- `type(of:)` and `unsafeBitCast(_:to:)` from the Swift standard library.
- `class_addMethod(_:_:_:_:)` of the Objective-C runtime, used in N14.

The probes of this area use these members, and they need no new declaration.

### What the area changes

The separate objc4 library pairs the storage symbols from D4 and D6 with
the names and superclass recorded by the public probes. N1–N3 record the
heap name on Swift block objects. N9 finds the stack and global classes by
name. The registration table under [On the target](#on-the-target) gives
the symbol and probe for each class. On the target, `NSStringFromClass`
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
- D9. `DISPATCH_DATA_DESTRUCTOR_FREE` and `DISPATCH_DATA_DESTRUCTOR_MUNMAP` are public
  constants of Dispatch for releasing the buffer of a data object [DDf] [DDm]. The header
  declares each as an exported variable of block type and marks it unavailable in Swift
  [LDh]. Apple's source initializes them with block literals at file scope, without captures;
  where Mach is present the `munmap` name is a linker alias of the literal for
  `vm_deallocate` [LDd].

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

N11 takes the object without that cast. A Swift closure is passed to a
`@convention(c)` function value whose block parameter does not escape. The value is the
implementation of an `@objc` method of a probe class, which receives the argument as
`AnyObject` and reads its class inside the call, before any `copy` message. The sources
do not say whether Swift copies such a block before the call.

N12 asks which storage holds a block object of the named class, without naming a runtime
symbol. It takes the object as N1 and N2 do, before any `copy` message, and records its class
name and `allocated`: whether `malloc_size` of its address is nonzero [msz]. The control
`classObjectAllocated` asks the same of the `NSObject` class object, which is static data. On
Linux the probe cannot use `malloc_size` and records instead that the address lies in no
loaded image (`dladdr`).

N13 takes a block that Swift did not build: the value of each constant of D9, which by D4
is a literal of the global area. The probe finds the exported symbol with `dlsym`, loads
the pointer in that variable and takes it as `AnyObject`, with no conversion to a Swift
function type and no `copy` message. `dlsym` is needed only because Swift cannot name the
constant [LDh]; the object read is the value of the public constant. The probes record
`found` and the chain, and the copy probe records the chain of the copy and copy identity
(D6). N13 has public chain probes for both constants and a public copy probe for `FREE`.

N14 takes a block that no conversion by the probe has touched. An `@objc` protocol declared
by the probe has an `async` requirement, and calling it makes Swift build the block that the
Objective-C method receives as its completion handler. The probe adds that method to an
`NSObject` subclass with `class_addMethod`, as a `@convention(c)` function whose block parameter
is a raw pointer, so that no thunk copies the block on the way in. The function takes the
pointer as `AnyObject`. `n14_chain_uncopied_block` records the chain before any `copy` message.
`n14_copy_uncopied_block` records the chain of the copy and whether it is the same object; by
D6 only a stack block gives a distinct one. Each function then calls the handler, and `finished`
records that the awaiting task resumed. The sources do not say whether Swift copies this block
before the call.

## Unspecified by the sources

The public goldens settle the three registered names and their immediate
superclasses. None of the recorded chains contains an intermediate class
between a concrete block class and `NSBlock`.

| Registered class | Immediate superclass | Name evidence | Chain evidence |
|---|---|---|---|
| `__NSMallocBlock__` | `NSBlock` | `n1_name_nocapture`, `n2_name_capture`, `n3_name_copy_capture` | `n1_chain_nocapture`, `n2_chain_capture`, `n3_chain_copy_capture`, `n4_chain_copy_nocapture`, `n5_chain_nonescaping`, `n8_chain_global_function`, `n8_filescope_literal` |
| `__NSStackBlock__` | `NSBlock` | `n9_stack_class_lookup` | `n9_stack_class_lookup`, `n14_chain_uncopied_block` |
| `__NSGlobalBlock__` | `NSBlock` | `n9_global_class_lookup` | `n9_global_class_lookup`, `n13_chain_dispatch_destructor_free`, `n13_chain_dispatch_destructor_munmap`, `n13_copy_dispatch_destructor_free` |
| `NSBlock` | `NSObject` | `n9_nsblock_class_lookup` | `n9_nsblock_class_lookup` |

The copy identity recorded in N3 and N4 is consistent with either heap or
global storage under D6. The name and chain probes identify the inspected
Swift objects as `__NSMallocBlock__`. N12 confirms malloc storage for the
uncopied local capturing and noncapturing Swift blocks. In particular, N1 records the heap
class before any explicit copy. D4 describes Clang literals and does not
conflict with that observation of a Swift block. N9 establishes the ancestry of the
stack and global classes by name lookup. N14 settles which class Swift's
uncopied completion handler has in this call. `n14_chain_uncopied_block`
records the stack chain, and `n14_copy_uncopied_block` records a distinct
heap copy, consistent with D6.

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

### N8. Global function reference and file-scope block literal

`n8_chain_global_function` assigns a file-scope Swift function to a
`@convention(block)` variable and casts the block to `AnyObject`. It walks the
chain **before** calling `copy()` and records it as `chain`, then walks the
copy and records `copyChain`. Both record
`__NSMallocBlock__` → `NSBlock` → `NSObject`, and `same` is true. The
original already has the heap class before the explicit copy. D6 describes
returning the same pointer when copying a heap block.

`n8_filescope_literal` inspects a noncapturing `@convention(block)` literal
stored in a Swift file-scope constant. Before calling `copy()`, the chain is
`__NSMallocBlock__` → `NSBlock` → `NSObject`. The subsequent identity check
records `same = true`.

### N9. Class lookup

`n9_stack_class_lookup`, `n9_global_class_lookup` and `n9_nsblock_class_lookup`
pass `"__NSStackBlock__"`, `"__NSGlobalBlock__"` and `"NSBlock"` to
`NSClassFromString`. All three record `registered = true` and the following chains.

| Public probe | Simulator chain |
|---|---|
| `n9_stack_class_lookup` | `__NSStackBlock__` → `NSBlock` → `NSObject` |
| `n9_global_class_lookup` | `__NSGlobalBlock__` → `NSBlock` → `NSObject` |
| `n9_nsblock_class_lookup` | `NSBlock` → `NSObject` |

All three walks reached `NSObject` and ended when `superclass()` returned
`nil`. A failed cast to `NSObject.Type` would have recorded `<not NSObject>`.

Direct observation of the dynamic classes of Objective-C literals remains
under [Not probed](#dynamic-classes-of-objective-c-literals).

### N10. Class names before and after copying

`n10_name_before_after_copy_capture` records `__NSMallocBlock__` for
the capturing block before copying and for the returned copy. Its captured
counter is 1. `n10_name_before_after_copy_nocapture` records
`__NSMallocBlock__` at both points and reports `same = true`. N1–N4
cover the superclass chains.

The two file-scope Swift literals also record `__NSMallocBlock__` before
and after copying and `same = true`. The probes are
`n10_name_before_after_copy_filescope` for the noncapturing literal and
`n10_name_before_after_copy_filescope_capture` for the literal that refers
to a file-scope variable. These probes record names and identity.

### N11. Block received through a non-escaping block parameter

For both Swift closures, the receiving method observes the chain
`__NSMallocBlock__` → `NSBlock` → `NSObject` before sending any copy
message. Both copy probes record the same chain for the copy and
`same = true`.

| Swift closure passed | Chain as received | Chain of the copy and copy identity |
|---|---|---|
| `{ n += 1 }`, capturing a local variable | `n11_chain_noescape_arg_capture` | `n11_copy_noescape_arg_capture` |
| `{ }`, without captures | `n11_chain_noescape_arg_nocapture` | `n11_copy_noescape_arg_nocapture` |

The two capturing probes record the initial counter value of 1. N11
observes Swift-built blocks at the receiving method. Direct observation
of Objective-C literals (D4) remains under
[Not probed](#dynamic-classes-of-objective-c-literals).

### N12. Allocation of local Swift block objects

Both `n12_heap_storage_nocapture` and `n12_heap_storage_capture` record
`name = __NSMallocBlock__` and `allocated = true` before any explicit
copy. Both record `classObjectAllocated = false` for the `NSObject`
class object. The capturing probe also records `n = 1`.

### N13. Dispatch destructor constants

`n13_chain_dispatch_destructor_free` and `n13_chain_dispatch_destructor_munmap`
both record `found = true` and the chain
`__NSGlobalBlock__` → `NSBlock` → `NSObject` before copying.
`n13_copy_dispatch_destructor_free` records `found = true`, the same chain
for the copy, and `same = true`. These observations agree with the global
literal construction in D4 and D9 and the copy identity in D6.

### N14. Swift completion handler received by an Objective-C method

`n14_chain_uncopied_block` records
`__NSStackBlock__` → `NSBlock` → `NSObject`.
`n14_copy_uncopied_block` records
`__NSMallocBlock__` → `NSBlock` → `NSObject` for the copy and
`same = false`. Both probes record `added = true` and `finished = true`.

## On the target

The ELF registration in `ThirdParty/objc4/elf/objc-blocks-elf.mm` pairs each
Blocks runtime storage symbol with a class name the simulator has registered.
The simulator evidence for the pairing differs from row to row.

| Storage symbol | Registered name | Simulator evidence for the name | Simulator evidence for the pairing with the storage area |
|---|---|---|---|
| `_NSConcreteStackBlock` | `__NSStackBlock__` | `n9_stack_class_lookup` | `chain` in `n14_chain_uncopied_block`, distinct heap copy in `n14_copy_uncopied_block` (D6) |
| `_NSConcreteMallocBlock` | `__NSMallocBlock__` | `n1_name_nocapture`, `n2_name_capture`, `n3_name_copy_capture` | `allocated` in `n12_heap_storage_capture` and `n12_heap_storage_nocapture` |
| `_NSConcreteGlobalBlock` | `__NSGlobalBlock__` | `n9_global_class_lookup` | `chain` in `n13_chain_dispatch_destructor_free` and `n13_chain_dispatch_destructor_munmap`, literals of this area by D4 and D9 |

The ELF runtime registers all three classes directly under `NSBlock`, matching
the chains in N1–N5, N9, N13 and N14. N12 records heap allocation for
Swift blocks with and without captures. N13 identifies the global class
on two file-scope Dispatch literals (D4 and D9). N14 identifies the stack
class through the distinct heap copy of Swift's completion handler (D6).
The Linux checks below verify the assignments on the Nashi target.

`make conform FILTER=Foundation/BlockClasses` judged the Nashi target
and reported `Foundation/BlockClasses: public 34/34 PASS` through N13.
On Linux, N12 checks whether each address belongs to a loaded image.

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
the N1 construction. Direct simulator inspection of the two original literals
is listed under [Not probed](#dynamic-classes-of-objective-c-literals).

### Native runtime checks

These tests in `toolchain/tests/objc4/` identify each class independently
of its name by comparing its address with the storage area from D4 or D6.

| Test | What it checks on Linux |
|---|---|
| `blocks.m` | Each class can be looked up by its registered name. Both `Block_copy` and a `copy` message give a distinct heap object for a stack literal. The original stays on the stack. The file-scope literal is its own copy. |
| `blocks.m`, `checkChain` | Before and after the `copy` message, `class` and successive `+superclass` messages agree with the expected storage class, `NSBlock`, `NSObject`, then `Nil`. The heap name and chain are checked against N3. N9 covers the stack and global chains by class lookup. |
| `blocks_arc.m` | A capturing block returned from a method has the heap name and storage before a `copy` message through `id`. The copy preserves identity and class, and the walk reaches the root (N2–N3). |
| `blocks_late.m` | With either local or global loader visibility, lookup by `__NSMallocBlock__` after first use recovers the class in the malloc area. |

The collision test in `toolchain/tests/test_objc4.py` reserves each registered
name in a separate process before loading the Blocks runtime. The diagnostic
must name the occupied class, including `__NSMallocBlock__` for the heap.

## Not probed

### Addresses of the runtime areas

A Swift program could compare the address of each runtime area with the class
that `NSClassFromString` returns, for example after `dlsym`. No probe does this,
because the areas are not public API and probes call public APIs only.
`_NSConcreteStackBlock` and `_NSConcreteGlobalBlock` appear in `Block.h` with a
comment reserving them for the compiler [Bh]. `_NSConcreteMallocBlock` is not
declared there. Its appearance in Apple's OSS lets Nashi implement it, but does
not make it an API a probe may call (PROMPT.md §2.3a). The probes instead
inspect blocks that live in an area: N12 for the heap, N13 for the global area
and N14 for the stack.

The Swift compiler's source is why the Swift constructions of N1–N11 give heap
blocks. `emitFuncToBlock` forms a block on the stack and copies it before handing
it on, and the thunk through which Objective-C calls an `@objc` method copies each
block argument before the method's body runs [SGB]. The fetched file is the
compiler's `main` branch, not necessarily the version the oracle's Xcode ships,
so this explains N1–N12 and predicts nothing that the goldens do not show. N14
avoids both steps: its block is not converted from a function value, and its
method has no thunk.

### Dynamic classes of Objective-C literals

N9 measures class registrations and ancestry. The Swift observations in N1–N5,
N7, N8 and N10 identify heap objects, and N13 reads file-scope literals built by
libdispatch. To observe the mapping for literals compiled as Objective-C,
inspect a literal capturing a local variable in its defining scope and a
file-scope literal without captures, both before copying (D4). This observation
requires an Objective-C helper compiled with
`-fblocks -fno-objc-arc`, as in BlockLiterals. A probe cannot carry that
helper: `harness/oracle-request` takes only `<name>.swift` files as probes.
A Swift literal does not stand in for the Objective-C one, since both inputs
of N8 already have the heap class at first inspection. The Linux BlockLiterals
test checks the target against the pairing. N11 reads a
Swift-built block before any copy message, which needs no helper, but it
is not an Objective-C literal either. Should the oracle
come to build Objective-C helpers, walk the class obtained in Objective-C and
the Swift dynamic class in the callback, then repeat for the copy and record
copy identity (D6).

### Other areas

`Foundation/NSObject` S1–S4 cover descriptions of `NSObject` and test subclasses.
None of the block probes records `String(describing: o)`.

The port leaves the garbage-collection areas, including `_NSConcreteAutoBlock`,
empty because its Blocks runtime does not enable garbage collection
(`ThirdParty/objc4/elf/README.md`, “Blocks”).

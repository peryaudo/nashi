<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/BlockClasses

Spec memo for the classes of Objective-C blocks as a Swift program sees them: the class name
that `NSStringFromClass(type(of:))` gives for a block object, and the superclass chain of that
class up to the root class. It covers three blocks: one that captures nothing, one that captures
a value, and a copy. The answers replace the three placeholder class names in
`ThirdParty/objc4/elf/objc-blocks-elf.mm` (`StackBlockClassName`, `MallocBlockClassName`,
`GlobalBlockClassName`). They also add any class iOS has between those classes and `NSBlock`, and
they close the open point "The names of the three classes" in `ThirdParty/objc4/elf/README.md`.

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

No developer.apple.com page names a class of blocks. [BPT] and [POC] name none. [libclosure]
and [ABI] name only the runtime's data symbols (`_NSConcreteStackBlock`,
`_NSConcreteMallocBlock`, `_NSConcreteGlobalBlock`), not the names of classes. [objc4t] is the
only official source that names `NSBlock`.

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

The three name strings and the class graph in `ThirdParty/objc4/elf/objc-blocks-elf.mm`, plus
the README's open point. Both are inside Apple's APSL code under `ThirdParty/objc4/` (PROMPT.md
§2.2.4).

## Documented behavior

- D1. Blocks are Objective-C objects, and so they can be stored in collections [POC].
- D2. A block literal is a structure that lives on the stack, so it lasts only as long as the
  enclosing scope. Copying it moves it to the heap. `Block_copy` and `Block_release` must be
  balanced [BPT]. A block property is declared `copy`, and ARC copies blocks where needed [POC].
- D3. In Swift, a value of a `@convention(block)` function type is a reference to an
  Objective-C block object. It is compatible with `id` [TSPL].
- D4. The compiler puts a block literal inside a function on the stack, with the stack area as
  its `isa`. A block literal at file scope, or one that captures nothing, gets the global area as
  its `isa` and the global flag [ABI]. That rule is for clang's blocks. No source says which
  form Swift emits (U2).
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
the object is `unsafeBitCast(b, to: AnyObject.self)` [TSPL] D3. Each probe records these values
for the object `o`:

- `NSStringFromClass(type(of: o))`.
- The chain: start with `c = type(of: o)` and repeatedly take
  `(c as? NSObject.Type)?.superclass()`. Record `NSStringFromClass` of each class until the
  result is `nil`. If a class in the chain is not an `NSObject.Type`, record the marker
  `"<not NSObject>"` and stop. The chain then ends at the last class that is, and no other API is
  used.
- For a copy, also record whether `copy` gave back the same object (`===`).

A probe records strings and booleans only, never addresses.

## Unspecified: confirm with a probe

### N: the class of each block

- N1. A block that captures nothing:
  `let b: @convention(block) () -> Void = { }`, made inside a function. Record the name and the
  chain. The answers to tell apart: a class for global blocks, a class for stack blocks, or a
  class for heap blocks. Swift might make it a heap block when it converts the closure. Compare
  the name with N2 and N3.
- N2. A block that captures: `var n = 1` (changed after the closure is made, so it is really
  captured), then `let b: @convention(block) () -> Void = { n += 1 }`. Record the same values
  and compare them with N1.
- N3. A copy of N2: `let c = (o as! NSObject).copy() as AnyObject`. Record the name, the chain,
  and `c === o`. Under D6, a copy of a stack block is a new object of the heap class, and a copy
  of a heap block is the same object.
- N4. A copy of N1: record the name, the chain and `===`. Under D6, a global block copies to
  itself.
- N5. A block that captures, passed through a non-escaping parameter:
  `func f(_ g: @convention(block) () -> Void) -> String { withoutActuallyEscaping(g) { NSStringFromClass(type(of: unsafeBitCast($0, to: AnyObject.self))) } }`,
  called as `f { n += 1 }`. The name is read inside the call, and the object never leaves it
  (the chain is read the same way). Under D4 and D5,
  this is the most likely way for Swift to produce a stack block. Record the name and the chain.
- N6. The chain of each class seen in N1 to N5. Is the first superclass `NSBlock`, or is there
  a class between them? Does the chain end at `NSObject` (records `[..., "NSBlock", "NSObject"]`)
  or somewhere else?

If the probes N1 to N5 show fewer than three different names, the area records which names
they did show. A placeholder whose class no Swift probe reaches stays as it is. The memo then
names that class under "Not probed", with the input that would reach it.

## Boundaries and interactions

- The names are what `class_getName`, `object_getClassName` and `objc_getClass` give on the
  target. No probe calls those functions, because they are not in `api-docs`.
- A block's description (`String(describing: o)`) includes the class name. That is
  `Foundation/NSObject` S1, not this area.

## Observed

No golden records an answer yet. The oracle has not run this area's probes.

## Not probed

- Blocks written in Objective-C or C (clang's global and stack literals, D4): the probes are
  Swift programs. Settling this would take an Objective-C file-scope literal, a capturing literal
  in a function, and their `copy`.
- The classes of blocks that the garbage-collection areas use (`_NSConcreteAutoBlock` and the
  others). They are not used on iOS (README of the port).

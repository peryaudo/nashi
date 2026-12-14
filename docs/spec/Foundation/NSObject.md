<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSObject

Spec memo for the root class `NSObject` and the protocol `NSObjectProtocol`. It covers equality
and hashing (`isEqual(_:)`, `hash`, and the Swift `==`, `hashValue` and `hash(into:)`), the
descriptions, the class tests (`isKind(of:)`, `isMember(of:)`, `superclass`, `isSubclass(of:)`,
`isProxy()`, `self()`), the questions an object answers about selectors and protocols
(`responds(to:)`, `instancesRespond(to:)`, `conforms(to:)`), sending a message by selector
(`perform(_:)` and its two variants), copying (`copy()`, `mutableCopy()`, `NSCopying`,
`NSMutableCopying`), and the four name functions `NSStringFromClass(_:)`,
`NSClassFromString(_:)`, `NSStringFromSelector(_:)` and `NSSelectorFromString(_:)`.

Every statement under "Documented behavior" summarizes the cited source in my own words.
Nothing is quoted. "Unspecified" marks what the sources leave open. Each item states the inputs
that make the open answers differ and what a probe records to tell them apart (R59). When the
oracle disagrees with a documented statement, the oracle decides (PROMPT.md §3).

“Observed” gives the oracle answers by item and public probe. The original questions below
include some inputs that the resulting probes leave open.

## Sources

Fetched 2026-12-12, one page at a time, more than one second apart. I read each
developer.apple.com reference page as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). I read the Apple open-source files at the
URLs given. `api-docs/Foundation.json` gives each symbol's exact URL under `url`.

| Tag | Source |
|---|---|
| [P] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol (overview) |
| [Peq] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isequal(_:) |
| [Phash] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/hash |
| [Pdesc] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/description |
| [Pdbg] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/debugdescription |
| [Pkind] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/iskind(of:) |
| [Pmem] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/ismember(of:) |
| [Presp] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/responds(to:) |
| [Pconf] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/conforms(to:) |
| [Pperf] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/perform(_:) |
| [Pperf1] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/perform(_:with:) |
| [Pperf2] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/perform(_:with:with:) |
| [Psup] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/superclass |
| [Pproxy] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isproxy() |
| [Pself] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/self() |
| [O] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class (abstract, the topic lists, the conformances `CVarArg`, `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`, `NSObjectProtocol`) |
| [Oinit] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/init() |
| [Ocopy] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/copy() |
| [Omcopy] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/mutablecopy() |
| [Odesc] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/description() |
| [Odbg] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/debugdescription() (declaration only) |
| [Ohash] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/hash() (declaration only) |
| [Oconf] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/conforms(to:) |
| [Osub] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/issubclass(of:) |
| [Oinst] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/instancesrespond(to:) |
| [Osup] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/superclass() |
| [Oeq] | the pages `==(_:_:)`, `hashvalue`, `hash(into:)` under [O] and the two lists `equatable-implementations` and `hashable-implementations` (declarations only; the pages have no text) |
| [C] | https://developer.apple.com/documentation/foundation/nscopying |
| [Cw] | https://developer.apple.com/documentation/foundation/nscopying/copy(with:) |
| [M] | https://developer.apple.com/documentation/foundation/nsmutablecopying |
| [Mw] | https://developer.apple.com/documentation/foundation/nsmutablecopying/mutablecopy(with:) |
| [FcS] | https://developer.apple.com/documentation/foundation/nsstringfromclass(_:) |
| [FSc] | https://developer.apple.com/documentation/foundation/nsclassfromstring(_:) |
| [FsS] | https://developer.apple.com/documentation/foundation/nsstringfromselector(_:) |
| [FSs] | https://developer.apple.com/documentation/foundation/nsselectorfromstring(_:) |
| [Ovl] | Apple's Swift overlay of the Objective-C module, swiftlang/swift at tag `swift-5.2-RELEASE`, `stdlib/public/Darwin/ObjectiveC/ObjectiveC.swift` (https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/ObjectiveC/ObjectiveC.swift), the `NSObject` extensions |
| [objc4] | apple-oss-distributions/objc4, `runtime/NSObject.mm` (https://github.com/apple-oss-distributions/objc4/blob/main/runtime/NSObject.mm), the root class methods; `runtime/objc-class.mm` (`class_respondsToSelector_inst`); `runtime/objc-sel.mm` (`sel_getName`) |

[objc4] is the runtime's own root class. On iOS, CoreFoundation and Foundation replace some of
its methods (the file says so for `description`). Where [objc4] is the only source, this memo
calls it a lead and the item stays Unspecified.

## Scope

### The declarations

42 entries of `api-docs/Foundation.json` have `"area": "Foundation/NSObject"`:

- `NSObject`, kind `class` [O], and its six conformances `NSObject:CVarArg`,
  `NSObject:CustomDebugStringConvertible`, `NSObject:CustomStringConvertible`,
  `NSObject:Equatable`, `NSObject:Hashable` and `NSObject:NSObjectProtocol` [O].
- 13 members of `NSObject`: `init()`, `copy()` and `mutableCopy()`; the class methods
  `description()`, `debugDescription()`, `hash()`, `superclass()`, `isSubclass(of:)`,
  `instancesRespond(to:)` and `conforms(to:)`; and the overlay's `==(_:_:)`, `hashValue` and
  `hash(into:)` [Oeq].
- `NSObjectProtocol`, kind `protocol` [P], with 14 requirements: `isEqual(_:)`, `hash`,
  `description`, `debugDescription` (optional), `isKind(of:)`, `isMember(of:)`,
  `responds(to:)`, `conforms(to:)`, `perform(_:)`, `perform(_:with:)`,
  `perform(_:with:with:)`, `superclass`, `isProxy()`, `self()`.
- `NSCopying` with `copy(with:)`, and `NSMutableCopying` with `mutableCopy(with:)` [C] [M].
- The functions `NSClassFromString(_:)`, `NSStringFromSelector(_:)` and
  `NSSelectorFromString(_:)` [FSc] [FsS] [FSs].

`NSStringFromClass(_:)` [FcS] keeps `"area": "Foundation/NSCoding"`, which has its compile
probe (`compile_func_NSStringFromClass`). This area covers its use in descriptions (S2–S5)
and class name lookups (R9–R10).

This item moved the `NSObject`, `NSObjectProtocol`, `NSCopying` and `NSMutableCopying` entries
listed above from `Foundation/Root` to this area. These stay in `Foundation/Root`:
`alloc`, `allocWithZone:`, `new`, `dealloc`, `class`, `copyWithZone:`, `mutableCopyWithZone:`,
`load()`, `initialize()`, `method(for:)`, `instanceMethod(for:)`, the two method-signature
methods, `forwardingTarget(for:)`, `forwardInvocation:`, `doesNotRecognizeSelector(_:)`,
`resolveClassMethod(_:)`, `resolveInstanceMethod(_:)`, and the manual-reference-counting
requirements of the protocol (`retain`, `release`, `autorelease`, `retainCount`, `zone`,
`class`). They belong to the runtime, not to this area's behavior. `Root.md` gives every entry of this
area, of `Foundation/Root` and of `Foundation/KVC` its `compileProbe`, names compile probes of
this area for the eight `Foundation/Root` members that have a Swift declaration, and records
the Objective-C-only entries of `Foundation/Root` and `Foundation/Memory` with `null`
availability (D1–D3).

### What Nashi declares

- `NSObject` and the `NSObject` protocol are declared in Objective-C in the `ObjectiveC` module
  (`Sources/ObjCRuntime/include/objc/NSObject.h`). The Swift overlay members `==`,
  `hashValue` and `hash(into:)` and the `Selector` struct are in
  `Sources/ObjCRuntime/ObjectiveC.swift`.
- `NSCopying` and `NSMutableCopying` are declared in
  `Sources/Foundation/Root/include/Foundation/NSObject.h`, and `NSZone` in `NSZone.h` next
  to it.
- `NSStringFromClass(_:)` is in `Sources/Foundation/Root/Description.swift`.
- `Sources/Foundation/Root/Names.swift` uses `objc_lookUpClass` for `NSClassFromString(_:)`
  and the runtime-backed `Selector` for both selector conversions.
- The target's objc4 supplies the root methods for identity, hashing, introspection, message
  sends and copying. `Sources/ObjCRuntime/NSObject.m` calls Foundation for the class and
  instance descriptions. The Swift printing conformances use default implementations on
  `NSObjectProtocol` so subclasses can override the Objective-C properties.

### Not in this area

- The delayed, thread and run-loop forms of `perform` (`perform(_:with:afterDelay:)`,
  `performSelector(onMainThread:...)`, `perform(_:on:...)`,
  `performSelector(inBackground:with:)`, `cancelPreviousPerformRequests`):
  `Foundation/RunLoop` and `Foundation/Threading`.
- Key-value coding and observing on `NSObject`: `Foundation/KVC`.
- The archiving members (`classForCoder`, `replacementObject(for:)`, ...): `Foundation/NSCoding`.
- `NSStringFromProtocol(_:)` and `NSProtocolFromString(_:)`: not in `api-docs` and not part of
  this item.
- `%@` formatting through `CVarArg`: `Foundation/String`. This area holds only the
  conformance entry.
- `copy()` and `mutableCopy()` of the Foundation classes (strings, collections, ...): each
  class's own area.

## Documented behavior

### Equality and hashing

- D1. `isEqual(_:)` is where a class defines what equal means. Objects that are equal must have
  equal `hash` values. A subclass that overrides one and puts its instances in collections must
  override the other too [Peq] [Phash].
- D2. `hash` is an integer meant for hash-table addressing. While an object is in a hashing
  collection, its hash must not change [Phash].
- D3. Lead [objc4]: the root `isEqual:` tests pointer identity, and the root `hash` is the
  object's address as an integer. The class-side forms (`+isEqual:` and `+hash`) do the same
  for the class object.
- D4. Swift `==` on two `NSObject` values calls `lhs.isEqual(rhs)`. `hashValue` returns `hash`.
  `hash(into:)` feeds `hash` to the hasher. Neither `hashValue` nor `hash(into:)` can be
  overridden; a subclass changes hashing by overriding `hash` [Ovl]. [Oeq] gives only the
  declarations.

### Descriptions

- D5. `description` is text that describes the receiver [Pdesc]. `debugDescription` is the text
  a debugger shows. By default it is the same as `description`, and either can be overridden
  [Pdbg].
- D6. The class method `description()` describes the class. For `NSObject` it is the class's
  name [Odesc]. [Odbg] states nothing.
- D7. Lead [objc4]: the class-side and instance-side `debugDescription` return
  `description`. objc4's own `description` returns nothing and is replaced by CoreFoundation on
  iOS. The format of an instance's `description` is undocumented (S1).

### Class tests

- D8. `isKind(of:)` is true when the receiver is an instance of the class or of a class
  descended from it. For a class-object receiver, the page says it is true only when the
  argument is a class object of the same kind. The page warns against using it to test the
  mutability of class-cluster objects [Pkind].
- D9. `isMember(of:)` is true only for an instance of exactly that class. Class objects can be
  asked too [Pmem].
- D10. Lead [objc4]: on an instance, `isKind` walks the superclass chain of the object's class.
  `isMember` compares the object's class. On a class object, both use the metaclass and its
  chain. The root metaclass's superclass is the root class, so a class object would be a kind
  of `NSObject` (C3 tests this).
- D11. `superclass` (instance) and `superclass()` (class) give the class object of the
  superclass [Psup] [Osup]. `isSubclass(of:)` is true for the class itself and for its
  descendants [Osub].
- D12. `isProxy()` is false for anything that really descends from `NSObject` [Pproxy].
  `self()` returns the receiver [Pself].

### Selectors and protocols

- D13. `responds(to:)` is true when the receiver implements or inherits a method for the
  selector. It stays false for messages the receiver would forward. Asking through `super`
  asks the whole object [Presp].
- D14. `instancesRespond(to:)` asks the same question about the class's instances. To ask
  about the class itself, send `responds(to:)` to the class [Oinst].
- D15. `conforms(to:)` on an instance works like the class method [Pconf]. A class conforms if
  it or a superclass adopts the protocol, or adopts a protocol that includes it. The answer
  comes from the declarations alone; whether the methods are implemented is not checked [Oconf].
- D16. Lead [objc4]: both `responds` forms are false for a null selector. `conformsToProtocol:`
  is false for a null protocol.

### Sending a message by selector

- D17. `perform(_:)` sends the selector's message to the receiver and returns the result as an
  `Unmanaged<AnyObject>!`. The caller chooses `takeUnretainedValue()` (most methods) or
  `takeRetainedValue()` (methods that create, such as `copy`) [Pperf].
- D18. `perform(_:with:)` and `perform(_:with:with:)` pass one or two object arguments. The
  target method should take object arguments; methods with other argument or return types
  should use `NSInvocation` [Pperf1] [Pperf2].
- D19. Lead [objc4]: for a null selector, `performSelector:` calls `doesNotRecognizeSelector:`
  first. An unknown selector goes through normal message forwarding.

### Copying

- D20. A copy is an independent object whose values equal the original's at the time of the
  copy. An immutable class with immutable contents may return the receiver itself instead [C].
- D21. `copy(with:)` makes the copy. When mutable vs. immutable applies to the receiver, the
  copy is immutable; otherwise the class decides what the copy is [Cw].
- D22. `mutableCopy(with:)` gives a mutable copy whether or not the receiver is mutable [Mw].
  Only classes with a mutable/immutable distinction should adopt `NSMutableCopying` [M].
- D23. `NSObject.copy()` calls `copy(with:)`, and `mutableCopy()` calls `mutableCopy(with:)`,
  with a `nil` zone [C] [M] [Omcopy]. `NSObject` does not adopt `NSCopying` itself. When the
  receiver has no `copy(with:)` (or `mutableCopy(with:)`), an exception is raised [Ocopy]
  [Omcopy]. Lead [objc4]: the class-side `copy` and `mutableCopy` return the class object.

### Names

- D24. `NSStringFromClass(_:)` gives the class's name [FcS].
- D25. `NSClassFromString(_:)` gives the class with that name if one is loaded, and `nil`
  otherwise [FSc].
- D26. `NSStringFromSelector(_:)` gives the selector's name as a string [FsS].
- D27. `NSSelectorFromString(_:)` registers the UTF-8 form of the name with the runtime (as
  `sel_registerName` does) and returns that selector, so an unknown name makes a new selector.
  Colons are part of the name, so `setHeight` and `setHeight:` differ [FSs]. The page's
  statements about a `nil` argument do not apply to the Swift `String` parameter.
- D28. Lead [objc4]: the runtime's name of a null selector is the text `<null selector>`.

### Initialization

- D29. `NSObject.init()` does no work and returns the receiver, never `nil` [Oinit].

## Means of observation

- Never record raw addresses or address-based hashes. They change from run to run. Record relations
  instead: equal or not, `===`, and whether a text equals a text the probe builds from the
  object's own address (`Unmanaged.passUnretained(o).toOpaque()` printed in hex) and from
  `NSStringFromClass(type(of: o))`.
- The probe's classes (`Sub: NSObject`, a subclass of `Sub`, a sibling class, a class with
  `@objc(NamedSub)`, a nested class, a generic class) are declared in the probe itself. A
  top-level class's module varies with the build. Compare its name with
  `String(reflecting: T.self)` or check for a suffix of `.T`. A private class can also have a
  file-specific discriminator. For default subclass descriptions, S2–S4 compare the text
  with the runtime class name and address in the same process. This checks the format
  without recording the discriminator or requiring a particular spelling of the private name.
- Selectors: build each with `Selector("...")` or `#selector(...)` and record names through
  `NSStringFromSelector`.
- Protocols: pass `@objc` protocol metatypes (`NSCopying.self`, the probe's own `@objc protocol
  P`) as `Protocol`.
- An Objective-C exception ends the probe's process. Each such case is under "Not probed", and
  probes record only the bounding facts named there (R66).

## Unspecified: confirm with a probe

### K: what the compiler accepts

- K1. One compile probe per entry: each member assigned to a variable of the type in its
  `api-docs` declaration. This includes the three new functions, `NSObject.==` as
  `(NSObject, NSObject) -> Bool`, `hashValue`, `hash(into:)`, and each of the six
  conformances (`NSObject() as any Hashable`, ...).
- K2. Whether a class-side call to a protocol instance method compiles:
  `Sub.isKind(of: NSObject.self)`, `Sub.responds(to: Selector("new"))`,
  `Sub.perform(Selector("new"))`, `Sub.isEqual(Sub.self)`. Record accepted or the diagnostic
  for each. The class-object forms in C3 and R4 depend on the answer.
- K3. `o.conforms(to: P.self)` with a non-`@objc` Swift protocol `P`: accepted or the
  diagnostic.

### E: equality and hashing

- E1. For `a = NSObject()` and `b = NSObject()`, record: `a.isEqual(a)`, `a.isEqual(b)`,
  `a.isEqual(nil)`, `a.isEqual("x")`, `a == a`, `a == b`, `a != b`. Answers: the identity
  rule of D3 (true, false, false, false, true, false, true) or something else.
- E2. Is `a.hash` equal to the address `Int(bitPattern: Unmanaged.passUnretained(a).toOpaque())`
  (D3)? Also record `a.hashValue == a.hash`, `a.hash == b.hash`, and whether
  `h1.combine(a.hash)` and `a.hash(into: &h2)` give equal results when the two hashers
  are finalized (the D4 forwarding). Record booleans only.
- E3. Compare `NSObject.hash()` with the class object's address from
  `Unmanaged.passUnretained(NSObject.self as AnyObject).toOpaque()`, with a second call
  and with `Sub.hash()`.
- E4. A subclass `Point: NSObject` with `x` and `y` that overrides `isEqual(_:)` (same class and
  same fields) and `hash` (`x &* 31 &+ y`). For `p1 = Point(1,2)`, `p2 = Point(1,2)` and
  `p3 = Point(2,1)`, record: `p1 == p2`, `p1 == p3`, `p1.hashValue == p1.hash`,
  `Set([p1, p2, p3]).count`, `[p1: "a"][p2]`, `p1.isEqual(p2)`, and `(p1 as NSObject) == p2`.
  This tests D4.
- E5. For a subclass that overrides only `isEqual(_:)` to accept instances of its own
  class, compare two instances with `==`, check whether their hashes differ and call
  `isEqual(_:)` with a plain NSObject. See N8 for the set count.
- E6. Optional comparisons: `Optional(a) == nil`, `Optional(a) == Optional(a)`,
  `Optional<NSObject>.none == nil`.

### S: descriptions

- S1. Does `NSObject().description` have the form `"<NSObject: 0x" + hex(address) + ">"`?
  S3 tests this by comparing the two properties and replacing the lowercase, unpadded
  hexadecimal address in `debugDescription` with `ADDR`.
- S2. The same for an instance of the probe's `Sub`: whether the text equals `"<" +
  NSStringFromClass(Sub.self) + ": 0x" + hex + ">"`.
- S3. `debugDescription` against `description` for `NSObject()`, for `Sub` that overrides only
  `description` (returning `"D"`), and for `Sub2` that overrides only `debugDescription`
  (returning `"G"`). For the debug-only subclass, compare the inherited description
  with the format in S2.
- S4. Compare `String(describing:)`, `String(reflecting:)` and `"\(o)"` with the plain
  object's properties. For the two subclasses from S3, record the override text or
  compare the conversion with S2's default format. See N10 for the limit of that comparison.
- S5. Class side: `NSObject.description()` (expected `"NSObject"` by D6),
  `NSObject.debugDescription()`, `Sub.description()` compared with `NSStringFromClass(Sub.self)`,
  and `Sub.debugDescription()` compared with `Sub.description()`.
- S6. For a subclass overriding only the class method `description()`, record both class
  methods' results and whether the inherited `debugDescription()` returns the override's
  text as D7 suggests.

### C: class tests

- C1. Classes `Sub: NSObject`, `SubSub: Sub` and `Sibling: NSObject`. For instances of
  `NSObject`, `Sub` and `SubSub`, against each of `NSObject.self`, `Sub.self`, `SubSub.self` and
  `Sibling.self`: record `isKind(of:)` and `isMember(of:)` (a 3 × 4 table of each).
- C2. `isKind(of:)` against a Swift root class `Plain` (not an `NSObject` subclass) for an
  `NSObject`: false is expected. Record it.
- C3. Class objects as receivers, by the spelling K2 allows, or else through
  `(Sub.self as AnyObject) as? NSObjectProtocol` (record whether that cast succeeds). Record
  `isKind(of:)` against `NSObject.self` and `Sub.self`, and `isMember(of:)` against `Sub.self`
  and `NSObject.self`. Answers: the metaclass rule of D10 (true, false, false, false) or D8
  read as "same class" (false, true, ...).
- C4. `superclass`: `NSObject().superclass == nil`; `Sub().superclass === NSObject.self`;
  `SubSub().superclass === Sub.self`; `NSObject.superclass() == nil`;
  `SubSub.superclass() === Sub.self`.
- C5. `isSubclass(of:)`: `NSObject` of `NSObject`, `Sub` of `NSObject`, `SubSub` of `Sub`,
  `NSObject` of `Sub`, `Sub` of `Sibling`, `Sub` of `Plain`.
- C6. `isProxy()` of `NSObject()` and `Sub()`. `self() === o`.

### R: selectors, protocols and names

- R1. `responds(to:)` of an `NSObject()` for `"description"`, `"hash"`, `"isEqual:"`, `"isEqual"`
  (no colon), `"copy"`, `"copyWithZone:"`, `"noSuchMethod"`, and `nil`.
- R2. `responds(to:)` of a `Sub()` for: the selector of an `@objc func greet()`; the selector
  `"plain"` of a method declared without `@objc`; the getter and setter of an `@objc var
  prop: Int` (`#selector(getter: Sub.prop)`, `#selector(setter: Sub.prop)`); the getter of a
  non-`@objc` `var hidden`; `"greet:"` (wrong arity).
- R3. Ask `Sub` and `NSObject` about `greet` and `description` with `instancesRespond(to:)`.
  Also ask `NSObject` about `new`, `alloc` and a nil selector (D14, D16).
- R4. Class receivers (spelling as in C3): `responds(to:)` for `"new"`, `"alloc"`,
  `"description"`, `"greet"`, and `"classHello"` (an `@objc class func`).
- R5. `conforms(to:)` with the probe's `@objc protocol Q` and `@objc protocol P: Q`, and
  `Sub: NSObject, P`, `SubSub: Sub`, `Other: NSObject` declaring nothing. Record for instances
  and classes whether `Sub` conforms to `P` and `Q` and whether `SubSub` and `Other`
  conform to `P`. Ask an `NSObject` instance about `NSObjectProtocol` and `NSCopying`.
  Ask an `Other` instance about `Lonely`, whose one required method it implements
  without declaring conformance (D15 predicts false).
- R6. `NSStringFromSelector` of `#selector(NSObject.isEqual(_:))`, of `#selector(Sub.greet)`,
  of an `@objc func greet(_ a: Any, with b: Any)`, of an `@objc(customName:) func x(_:)`, of the
  getter and setter selectors of R2, and of `Selector("a:b:")` and `Selector("")`.
- R7. `NSSelectorFromString`: `NSSelectorFromString("foo") == Selector("foo")`,
  `== #selector(Sub.greet)` for `"greet"`, and the name round trip for `"setHeight"`,
  `"setHeight:"`, `"x:y:"`, `"a b"`, `"émoji:"` and `"日本"` (record
  `NSStringFromSelector(NSSelectorFromString(s)) == s`). Also whether
  `NSSelectorFromString("setHeight") == NSSelectorFromString("setHeight:")` (false by D27).
- R8. `NSSelectorFromString("")`, in its own probe because a null selector may end the
  process: record `NSStringFromSelector` of the result. Answers: `""`, `"<null selector>"`
  (D28), or the process ends (then it moves to Not probed with this input).
- R9. `NSStringFromClass`: `NSObject.self` (`"NSObject"`); `Sub.self` compared with
  `String(reflecting: Sub.self)`; `@objc(NamedSub) class NamedSub2: NSObject` (`"NamedSub"` or
  the Swift name); a class nested in a struct and a generic class `Box<Int>: NSObject` (does it
  equal `String(reflecting:)`, does it start with `_Tt`, does it contain the module name);
  `NSString.self` and `NSMutableString.self`; `type(of: "x" as NSString)` (the cluster's
  concrete class: record only whether it equals `"NSString"`).
- R10. `NSClassFromString`, recording for each whether the result is `nil` and, if not, `===`
  to the expected class: `"NSObject"`; `"NSString"`; `"NoSuchClass_Nashi"`; `""`;
  `" NSObject"`; `"nsobject"`; `NSStringFromClass(Sub.self)` (back to `Sub`); `"Sub"`
  unqualified; `"NamedSub"` (back to `NamedSub2`); `NSStringFromClass` of the nested and the
  generic class of R9 (back to themselves); `"Swift.String"`; the name of a Swift root class
  `Plain` from `String(reflecting:)`.

### P: perform

- P1. `o.perform(Selector("description"))?.takeUnretainedValue()` cast to `String`, compared
  with `o.description`, for an `NSObject()`.
- P2. A `Sub` with `@objc func echo(_ x: Any) -> Any { x }`: `perform(#selector(echo), with:
  n)` for an `NSObject` `n` (`===` of the result to `n`), and with the string `"s"` (the result
  cast to `String` equals `"s"`; its class name by `NSStringFromClass(type(of:))` only through
  "does it start with NS or __NS").
- P3. `@objc func pair(_ a: Any, _ b: Any) -> Any { b }` through `perform(_:with:with:)`:
  `===` of the result to the second argument. Also an argument of `nil` for `with:` to a method
  `@objc func isNil(_ x: Any?) -> NSNumber` that returns whether it got `nil`.
- P4. `@objc func touch()` (no result) through `perform(_:)`: record only the side effect (a
  counter goes from 0 to 1), never the returned value (see N4).
- P5. `@objc func make() -> NSObject` through `perform` and `takeUnretainedValue()`: the result
  is an `NSObject` and the object is still alive after the call (`isKind(of: NSObject.self)`).
- P6. The class-side `perform` of K2 with `"new"`: record the class of the result through
  `isMember(of: Sub.self)` when K2 accepts it.

### Y: copying

- Y1. `Copier: NSObject, NSCopying` with a field `n` whose `copy(with:)` records whether
  `zone == nil` and returns a new `Copier` with the same `n`. `c.copy()`: record `!==` to `c`,
  that it is a `Copier`, that `n` is equal, and that `copy(with:)` was called once with a `nil`
  zone (D23).
- Y2. The same through `mutableCopy()` with `MCopier: NSObject, NSMutableCopying`.
- Y3. `Frozen: NSObject, NSCopying` whose `copy(with:)` returns `self`: `copy() === original`
  (D20).
- Y4. `Undeclared: NSObject` with `@objc func copy(with zone: NSZone?) -> Any` but no `NSCopying`
  conformance: whether `copy()` returns the made copy (the method is found by selector),
  `conforms(to: NSCopying.self)` (false by D15), `(u as AnyObject) is NSCopying`, and
  `responds(to: Selector("copyWithZone:"))`.
- Y5. Casts: `(Copier() as AnyObject) is NSCopying`, `is NSMutableCopying`;
  `(NSObject() as AnyObject) is NSCopying`; `Copier().conforms(to: NSCopying.self)`.
- Y6. Bounding facts of N1: `NSObject().responds(to: Selector("copyWithZone:"))` and
  `"mutableCopyWithZone:"`, and `NSObject.instancesRespond(to:)` for the same two.

## Boundaries and interactions of each symbol

- `==` and `hashValue` depend on overrides of `isEqual(_:)` and `hash` only (D4). `Set` and
  `Dictionary` of `NSObject` keys therefore follow those overrides (E4).
- `perform` returns a value only when the method's result is an object. Methods with no result
  or a non-object result are outside D18.
- `responds(to:)` and `conforms(to:)` consult the Objective-C runtime (D13–D15, R2, R5).
- `NSClassFromString` recovers the classes named by `NSStringFromClass` in R10,
  including the nested class and generic specialization.

## Observed

These are the public goldens under `conformance/goldens/Foundation/NSObject/`. Probe names
omit the `.json` suffix.

### Declarations, equality and hashing

- K1. Of the 42 `compile_*` probes, 36 record `compiled` as true and six record
  `conforms` as true.
- K2. `k2_class_is_kind`, `k2_class_responds`, `k2_class_perform` and `k2_class_is_equal`
  accept the four direct class calls. The class is a kind of NSObject, responds to
  `new`, makes an instance of itself and compares equal to itself.
- K3. `k3_swift_protocol` asks about NSCopying on a class without that adoption and gets
  false. It does not try a Swift-only protocol.
- E1–E3. `e1_identity_basic` gives the identity answers of D3 for both equality spellings.
  In `e2_hash_relations` the hash is the object's address, differs between the two objects,
  equals `hashValue` and gives the same final hash when combined directly as via
  `hash(into:)`. In `e3_class_hash` the root class hash is its address, is stable and differs
  from the subclass hash.
- E4–E6. In `e4_point_override` the equal points compare equal even as NSObject, their
  dictionary lookup succeeds, the three points form two set entries and the first point's
  hash is 33. In `e5_equal_only_override` the two instances compare equal with different
  hashes and a plain NSObject does not compare equal. In `e6_optional_compare` two nils
  and two references to the same object compare equal. Distinct objects and mixed
  nil/non-nil pairs compare unequal.

### Descriptions

- S1–S2. `s3_debug_default` records equal descriptions and the masked text
  `<NSObject: 0xADDR>`. `s2_sub_description` matches the class name from `NSStringFromClass`
  and the instance address in lowercase, unpadded hexadecimal with the `0x` prefix.
- S3. `s3_override_description` gets `D` for both properties. In `s3_override_debug`,
  `description` matches the default format from S2 and `debugDescription` is `G`.
- S4. In `s4_string_conversions`, describing and interpolating a plain object match
  its description, and reflecting it matches its debug description. With only a
  description override, describing and interpolating give `D`. Reflection differs
  from the default format (see N10). With only a debug override, describing and
  interpolating match the default format and reflecting gives `G`.
- S5. `s5_class_description` gets NSObject for both root class methods. The subclass's two
  answers equal its `NSStringFromClass` name.
- S6. In `s6_class_description_override`, the subclass's `description()` and inherited
  `debugDescription()` both return `S6-custom-class-text`, confirming D7 for the class methods.

### Class tests

- C1–C3. `c1_kind_table` includes the class itself and every ancestor. `c1_member_table`
  includes just the exact class. Both checks are false for the Swift root in
  `c2_plain_root`. In `c3_class_receivers` the class casts to NSObjectProtocol, is a kind
  of NSObject but not of Sub, and is a member of neither. This follows D10 and rules out
  interpreting D8's “same kind” as the class itself.
- C4–C6. `c4_superclass` gets nil at the root and the direct parent otherwise, for
  both class and instance calls. `c5_is_subclass` includes the root itself and the
  tested ancestors, excluding a descendant, a sibling and a Swift root. In
  `c6_proxy_self` both objects report false for proxy and return themselves.

### Selectors, protocols and names

- R1–R4. `r1_responds_nsobject` finds description, hash, isEqual: and copy. The missing
  colon, unknown method, copyWithZone: and nil all give false. `r2_responds_sub` finds
  the exposed method and property accessors only with their correct selectors.
  `r3_instances_respond` finds inherited description and the subclass's greet on its
  instances, with false for nil, new and alloc. `r4_class_responds` casts the class
  successfully and finds new, alloc, description and classHello, excluding greet.
- R5. In `r5_conforms`, both class and instance queries find P and its parent Q on Sub,
  find P on SubSub and exclude P on Other. An Other instance implements the method
  of Lonely but reports false for that protocol. The root instance reports
  NSObjectProtocol and lacks NSCopying.
- R6–R8. `r6_selector_names` gives `isEqual:`, `greet`, `greet:with:`, `customName:`,
  `prop`, `setProp:`, `a:b:` and the empty name. `r7_selector_from_string` agrees with
  Selector and #selector, distinguishes the trailing colon and round-trips all six inputs,
  including spaces and non-ASCII text. `r8_empty_selector` round-trips the empty string.
- R9. `r9_class_names` gives NSObject, NSString and NSMutableString by those names.
  The literal's concrete class has a different name from NSString. The top-level Swift
  name equals its module-qualified reflection, the explicit Objective-C name is
  NamedSubR9, and the nested and generic names begin with `_Tt` and differ from reflection.
- R10. `r10_class_from_string` recovers NSObject, NSString, the qualified subclass,
  the explicitly named class, the nested and generic classes, and the Swift root by
  its reflected name. The unknown, empty, space-prefixed, lowercase, unqualified subclass
  and Swift.String names give nil.

### Sending messages and copying

- P1–P3. `p1_perform_description` gets the receiver's description.
  `p2_perform_with` returns the same object and preserves the string value.
  `p3_perform_with_with` returns the second object and `p3_nil_argument` distinguishes
  nil from an object.
- P4–P6. `p4_perform_side_effect` increments the counter from zero to one.
  `p5_perform_make` gets a distinct object of kind NSObject. `p6_class_perform`
  gets a member of the subclass from new through the protocol cast.
- Y1–Y3. `y1_copy_calls_copy_with` and `y2_mutable_copy` each make one call with a nil
  zone and return a distinct instance of the expected type with the same field value.
  `y3_frozen_copy` returns the receiver.
- Y4–Y6. `y4_undeclared_copy` records neither conformance nor a successful cast nor a
  response to copyWithZone:. `y5_copying_casts` finds NSCopying on Copier by cast and
  conformance, excludes NSMutableCopying and finds no NSCopying on NSObject.
  `y6_zone_selectors` finds neither zone selector on NSObject instances by either query.

## Not probed

Each case is left out on purpose. The inputs that would settle it are named.

- N1. `copy()` or `mutableCopy()` of an object whose class has no `copy(with:)` /
  `mutableCopy(with:)` (an `NSObject()`). [Ocopy] says an exception is raised, which ends the
  process. Bounding probes: Y6, which records that the receiver does not respond to the zone
  selectors.
- N2. `perform(_:)` with a selector the receiver does not respond to (`"noSuchMethod"`) and with
  a `nil` selector (D19): the process ends. Bounding probes: R1, which records `responds(to:)`
  as false for both.
- N3. `perform` of a method with non-object arguments or results (an `Int` argument, a `Double`
  result). [Pperf1] sends these to `NSInvocation`; the result is undefined.
- N4. The value `perform` returns for a method with no result (P4): undefined. The register it
  reads holds whatever the method left there.
- N5. `isKind(of:)` on class-cluster objects as a mutability test, which [Pkind] warns against.
  The concrete classes are the business of each class's area.
- N6. `responds(to:)` through forwarding (`forwardingTarget(for:)`) is `Foundation/Root`: an
  object that forwards `"greet"` to a `Sub`, `responds(to:)` false by D13, and a send that
  succeeds.
- N7. `NSSelectorFromString` with a string that cannot be UTF-8 (unpaired surrogates cannot occur
  in a Swift `String`), and the out-of-memory case of [FSs].
- N8. K3's non-`@objc` protocol, E5's set count with inconsistent hashes, P2's concrete
  class for the echoed string and Y4's actual copy call are absent from those goldens.
- N9. An embedded NUL in `"NSObject\0suffix"` or `"name\0suffix"` would distinguish a
  rejected or preserved name from the UTF-8 C string prefix used by the runtime calls here.
- N10. For the description-only subclass in S4, recording `String(reflecting: d)`
  directly would distinguish `D` (consistent with S3) from any other nondefault text.
- N11. Nashi preserves the empty string in its Swift printing conformances when an
  Objective-C override returns nil. To check this, pass a subclass returning nil from
  both `-description` and `-debugDescription` to `String(describing:)` and `String(reflecting:)`.

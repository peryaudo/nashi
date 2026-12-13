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

The oracle has not yet run any probe of this area, so no item has an answer.
"Observed" is empty until goldens exist (R70).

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
probe (`compile_func_NSStringFromClass`). This area still specifies how it behaves (N items).

This item moved the `NSObject`, `NSObjectProtocol`, `NSCopying` and `NSMutableCopying` entries
listed above from `Foundation/Root` to this area. These stay in `Foundation/Root`:
`alloc`, `allocWithZone:`, `new`, `dealloc`, `class`, `copyWithZone:`, `mutableCopyWithZone:`,
`load()`, `initialize()`, `method(for:)`, `instanceMethod(for:)`, the two method-signature
methods, `forwardingTarget(for:)`, `forwardInvocation:`, `doesNotRecognizeSelector(_:)`,
`resolveClassMethod(_:)`, `resolveInstanceMethod(_:)`, and the manual-reference-counting
requirements of the protocol (`retain`, `release`, `autorelease`, `retainCount`, `zone`,
`class`). They belong to the runtime, not to this area's behavior.

### What Nashi declares

- `NSObject` and the `NSObject` protocol are declared in Objective-C in the `ObjectiveC` module
  (`Sources/ObjCRuntime/include/objc/NSObject.h`). The Swift overlay members `==`,
  `hashValue` and `hash(into:)` and the `Selector` struct are in
  `Sources/ObjCRuntime/ObjectiveC.swift`.
- `NSCopying` and `NSMutableCopying` are declared in
  `Sources/Foundation/Root/include/Foundation/NSObject.h`, and `NSZone` in `NSZone.h` next
  to it.
- `NSStringFromClass(_:)` is in `Sources/Foundation/Root/Description.swift`.
- `NSClassFromString(_:)`, `NSStringFromSelector(_:)` and `NSSelectorFromString(_:)` were
  declared by this item in `Sources/Foundation/Root/Names.swift`. Their bodies are
  `nashiUnimplemented`.
- `docs/known-gaps.md` lists the class methods `description()` and `debugDescription()` as
  traps.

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

- Never record raw addresses or hash values; they change from run to run. Record relations
  instead: equal or not, `===`, and whether a text equals a text the probe builds from the
  object's own address (`Unmanaged.passUnretained(o).toOpaque()` printed in hex) and from
  `NSStringFromClass(type(of: o))`.
- The probe's classes (`Sub: NSObject`, a subclass of `Sub`, a sibling class, a class with
  `@objc(NamedSub)`, a nested class, a generic class) are declared in the probe itself. A
  module-qualified name differs between the oracle build and the Linux build only in the module
  name. So a probe never records a module-qualified name as plain text. It records whether the
  name equals `String(reflecting: T.self)` or ends with `.T`.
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
  `var h = Hasher(); h.combine(a.hash); h.finalize()` equals `a.hashValue` hashed the same way
  (the D4 forwarding). Record booleans only.
- E3. Class side: `NSObject.hash()` against the class object's address
  (`ObjectIdentifier(NSObject.self)` as an integer, and
  `Unmanaged.passUnretained(NSObject.self as AnyObject)`), and `Sub.hash() == NSObject.hash()`.
- E4. A subclass `Point: NSObject` with `x` and `y` that overrides `isEqual(_:)` (same class and
  same fields) and `hash` (`x &* 31 &+ y`). For `p1 = Point(1,2)`, `p2 = Point(1,2)` and
  `p3 = Point(2,1)`, record: `p1 == p2`, `p1 == p3`, `p1.hashValue == p1.hash`,
  `Set([p1, p2, p3]).count`, `[p1: "a"][p2]`, `p1.isEqual(p2)`, and `(p1 as NSObject) == p2`.
  This tests D4.
- E5. A subclass that overrides only `isEqual(_:)` to return `true` for any `Sub`: `a == b` for
  two instances, and `Set([a, b]).count` (1 or 2; the count depends on the unchanged hash). Record
  the count only if three runs with different seeds agree; otherwise this belongs under
  Not probed.
- E6. Optional comparisons: `Optional(a) == nil`, `Optional(a) == Optional(a)`,
  `Optional<NSObject>.none == nil`.

### S: descriptions

- S1. The text of `NSObject().description`: whether it equals `"<NSObject: 0x" + hex(address)
  + ">"` with lowercase hex and no zero padding. Also check the variants: uppercase hex, padded
  to 16 digits, no `0x`. Record which matches (one of them or none) and, with the hex digits of
  the address replaced by `ADDR`, the masked text.
- S2. The same for an instance of the probe's `Sub`: whether the text equals `"<" +
  NSStringFromClass(Sub.self) + ": 0x" + hex + ">"`.
- S3. `debugDescription` against `description` for `NSObject()`, for `Sub` that overrides only
  `description` (returning `"D"`), and for `Sub2` that overrides only `debugDescription`
  (returning `"G"`). For each, record both texts (with masking when they come from the
  default).
- S4. `String(describing:)`, `String(reflecting:)` and `"\(o)"` against `description` and
  `debugDescription` for the three objects of S3 (the `CustomStringConvertible` and
  `CustomDebugStringConvertible` conformances of [O]).
- S5. Class side: `NSObject.description()` (expected `"NSObject"` by D6),
  `NSObject.debugDescription()`, `Sub.description()` compared with `NSStringFromClass(Sub.self)`,
  and `Sub.debugDescription()` compared with `Sub.description()`.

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
- R3. `instancesRespond(to:)`: `Sub` and `NSObject` for `greet`; `NSObject` for
  `"description"`, `"new"` and `"alloc"` (class methods; D14 says the answer about instances
  should be false for them).
- R4. Class receivers (spelling as in C3): `responds(to:)` for `"new"`, `"alloc"`,
  `"description"`, `"greet"`, and `"classHello"` (an `@objc class func`).
- R5. `conforms(to:)` with the probe's `@objc protocol Q` and `@objc protocol P: Q`, and
  `Sub: NSObject, P`, `SubSub: Sub`, `Other: NSObject` declaring nothing. Record for instances
  and (through `Sub.conforms(to:)`) for classes: `Sub` to `P`, `Sub` to `Q`, `SubSub` to `P`,
  `Other` to `P`, `NSObject` to `NSObjectProtocol.self`, `NSObject` to `NSCopying.self`, and an
  `@objc protocol Lonely` whose one required method `Other` implements while not declaring
  `Lonely` (D15 says false).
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
- `responds(to:)` and `conforms(to:)` see only what the Objective-C runtime sees. Swift members
  without `@objc` and non-`@objc` protocols are invisible to them (R2, K3).
- `NSClassFromString` and `NSStringFromClass` are expected to be inverses for every class a
  probe declares (R9, R10). Whether that holds for nested and generic Swift classes is open.

## Observed

None yet. The oracle has not run this area's probes. Answers are added here, with the public
probes whose goldens show them, after the oracle runs.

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

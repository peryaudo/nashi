<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/Root and Foundation/Memory, and the compile probes of the root class

Spec memo of item `Foundation/NSObject` (compile-probe pass). It covers the `api-docs/Foundation.json`
entries in area `Foundation/Root` (24) and `Foundation/Memory` (4). It also records which compile
probe each entry of `Foundation/NSObject` (42) and `Foundation/KVC` (40) names. The
behavior of `Foundation/NSObject` is in `NSObject.md`, and the behavior of `Foundation/KVC` is in
`KVC.md`. This memo adds only the probe names to them.

This rewrites the memo of the abandoned branch `item/Foundation_RootCompileProbes` (7de8500d7) for
the current main. One change: main now has the `Foundation/KVC` compile probes with goldens. So
`NSObject.setValue(_:forKey:)` names `Foundation/KVC/compile_NSObject_setValue_forKey` and gets
no second probe in this area.

Everything under "Documented" is my own summary of the cited page; nothing is quoted. The interface
languages and declarations of a page come from the page data the documentation site serves at
`https://developer.apple.com/tutorials/data/documentation/<path>.json`, for the page
`https://developer.apple.com/documentation/<path>`. Each "Unspecified: confirm with a probe" item
says which result tells the open answers apart (R59). This memo states no oracle answer except one
a cited golden records (R70).

## Sources

The pages were fetched on 2026-12-13, one at a time and at least one second apart. The page of
each symbol is the `url` of its entry.

| Tag | Source |
|---|---|
| [O] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class |
| [Oalloc] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/alloc |
| [OallocZ] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/allocwithzone: |
| [Onew] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/new |
| [Oclass] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/class |
| [OcopyZ] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/copywithzone: |
| [OmcopyZ] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/mutablecopywithzone: |
| [Odealloc] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/dealloc |
| [OfwdInv] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/forwardinvocation: |
| [OmsigI] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/instancemethodsignatureforselector: |
| [Omsig] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/methodsignatureforselector: |
| [Odnr] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/doesnotrecognizeselector(_:) |
| [Ofwd] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/forwardingtarget(for:) |
| [Oinit] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/initialize() |
| [Oload] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/load() |
| [Oimp] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/method(for:) |
| [OimpI] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/instancemethod(for:) |
| [OresC] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/resolveclassmethod(_:) |
| [OresI] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/resolveinstancemethod(_:) |
| [Pretain] | https://developer.apple.com/documentation/objectivec/nsobject-c.protocol/retain |
| [Prelease] | https://developer.apple.com/documentation/objectivec/nsobject-c.protocol/release |
| [Pauto] | https://developer.apple.com/documentation/objectivec/nsobject-c.protocol/autorelease |
| [Pcount] | https://developer.apple.com/documentation/objectivec/nsobject-c.protocol/retaincount |
| [Pzone] | https://developer.apple.com/documentation/objectivec/nsobject-c.protocol/zone |
| [Pclass] | https://developer.apple.com/documentation/objectivec/nsobject-c.protocol/class |
| [AP] | https://developer.apple.com/documentation/foundation/nsautoreleasepool |
| [APadd] | https://developer.apple.com/documentation/foundation/nsautoreleasepool/addobject:-c.method |
| [APaddC] | https://developer.apple.com/documentation/foundation/nsautoreleasepool/addobject:-c.type.method |
| [APdrain] | https://developer.apple.com/documentation/foundation/nsautoreleasepool/drain |
| [G] | the goldens `conformance/goldens/Foundation/NSObject/compile_*.json` and `conformance/goldens/Foundation/KVC/compile_*.json` (oracle runs of the items `Foundation/NSObject` and `Foundation/KVC`) |

## D1. Entries whose page documents no Swift interface (20)

The page data of each entry below names Objective-C as its only interface language. Each page gives
only an Objective-C declaration and has no Swift variant. Example: [Oalloc] has one declaration,
for language `occ`, and lists iOS 2.0. In contrast, [Oload] and [Oinit] have both a `swift` and an
`occ` variant.

- `Foundation/Root`, class `NSObject`: `alloc` [Oalloc], `allocWithZone:` [OallocZ], `new` [Onew],
  the class method `class` [Oclass], `copyWithZone:` [OcopyZ], `mutableCopyWithZone:` [OmcopyZ],
  `dealloc` [Odealloc], `forwardInvocation:` [OfwdInv], `instanceMethodSignatureForSelector:`
  [OmsigI] and `methodSignatureForSelector:` [Omsig].
- `Foundation/Root`, the requirements `NSObjectProtocol.retain` [Pretain], `release` [Prelease],
  `autorelease` [Pauto], `retainCount` [Pcount], `zone` [Pzone] and `class` [Pclass]. These are
  documented on the page of the Objective-C protocol (`nsobject-c.protocol`).
- `Foundation/Memory`: the class `NSAutoreleasePool` [AP], its instance method and its class method
  `addObject:` [APadd] [APaddC], and `drain` [APdrain]. [AP] says that code built with automatic
  reference counting cannot use the class and uses an autorelease-pool block instead. The page
  does not mention Swift.

Decision: `api-docs` records what Swift source can name, and a Swift compile probe verifies each
entry (PROMPT.md §7.5). An entry with no Swift declaration has no Swift signature to verify. So
these 20 entries now have `null` for every platform in `availability`, keep `"deprecated": false`,
and name no compile probe. `api-docs` already uses this form for page-listed symbols that Swift
source cannot use (`NSNumber.md` K3; `NSCoding.md`; `NSArray.md`). The entries keep their area,
kind, Objective-C declaration and URL. Nashi already declares each of them in Objective-C and
marks it unavailable to Swift: through `OBJC_SWIFT_UNAVAILABLE`, or through `OBJC_ARC_UNAVAILABLE`
for the reference-counting requirements. This item adds no Swift declaration. Whether Nashi's
runtime answers these selectors when a program asks (for example `responds(to:)`) is behavior of
`Foundation/NSObject` (`NSObject.md`), and this decision does not change it.

- Unspecified: confirm with a probe (U1). Does the oracle's Swift compiler refuse each of the 20
  names? Take a program that names one of them without calling it, for example
  `_ = NSObject.alloc`, `_ = NSObject.new`, `_ = NSObject().retainCount`, `_ = NSObject().zone`,
  `_ = NSObject().dealloc`, `_ = NSObject.methodSignature(for:)` or `_ = NSAutoreleasePool.self`.
  Either the build fails with an error that names the member, or it succeeds. A failure confirms
  D1. A success gives the Swift spelling and type, and then the entry gets them, gets its
  availability back, and names a compile probe. A failed build has no golden. So the oracle's
  diagnostics for a separate program settle this question, not a probe in the passing set.

## D2. `Foundation/Root` entries with a Swift declaration (8) and their compile probes

Each page below has a Swift variant whose declaration equals the entry's `declaration`, and lists
iOS 2.0 as the introduction. Nashi declares each member in Objective-C on `NSObject`, without a
Swift-unavailable mark, so this item writes no declaration. Each entry now names a compile probe
of `Foundation/NSObject`, which the probe author still has to write:

| Entry | Page | Probe id (`Foundation/NSObject/…`) | What the probe names, without calling it |
|---|---|---|---|
| `NSObject.doesNotRecognizeSelector(_:)` | [Odnr] | `compile_NSObject_doesNotRecognizeSelector` | the instance method, as `(Selector?) -> Void` |
| `NSObject.forwardingTarget(for:)` | [Ofwd] | `compile_NSObject_forwardingTarget_for` | the instance method, as `(Selector?) -> Any?` |
| `NSObject.initialize()` | [Oinit] | `compile_NSObject_initialize` | the class method, as `() -> Void` |
| `NSObject.load()` | [Oload] | `compile_NSObject_load` | the class method, as `() -> Void` |
| `NSObject.method(for:)` | [Oimp] | `compile_NSObject_method_for` | the instance method, as `(Selector?) -> IMP?` |
| `NSObject.instanceMethod(for:)` | [OimpI] | `compile_NSObject_instanceMethod_for` | the class method, as `(Selector?) -> IMP?` |
| `NSObject.resolveClassMethod(_:)` | [OresC] | `compile_NSObject_resolveClassMethod` | the class method, as `(Selector?) -> Bool` |
| `NSObject.resolveInstanceMethod(_:)` | [OresI] | `compile_NSObject_resolveInstanceMethod` | the class method, as `(Selector?) -> Bool` |

Each probe has the form of the existing compile probes of the area (for example
`compile_NSObject_isSubclass_of.swift`). It holds a closure of the stated function type, whose body
is the call, and assigns the closure to `_`. It records one value, `compiled` = `true`. The closure
is never called, for these reasons: `doesNotRecognizeSelector(_:)` always ends in an exception
[Odnr]; `initialize()` and `load()` are messages that the runtime sends [Oinit] [Oload]; and a
resolve hook may add methods. The pages spell the parameters as `Selector!` and the results as
`IMP!`, which are implicitly unwrapped optionals, so a closure of the optional type accepts them.
The probes use only public names (§2.3a): `NSObject`, `Selector`, `IMP` and the member. The
abandoned branch has text for these probes that can still be used (`git show
7de8500d7:conformance/probes/Foundation/NSObject/<id>.swift`). Do not use its
`compile_NSObject_setValue_forKey`, because KVC already has that probe.

- Unspecified: confirm with a probe (U2). Can Swift source name the class methods `initialize()`
  and `load()` of `NSObject` at all? [Oload] says only that the runtime does not call a Swift
  class's own `load`. Neither page says whether a reference from Swift builds.
  `compile_NSObject_initialize` and `compile_NSObject_load` decide it: either the oracle's build
  succeeds (the golden records `compiled` = `true`), or the build fails and the entry is treated
  as in D1.
- Unspecified: confirm with a probe (U3). Is the type name `IMP` visible after only
  `import Foundation`? The pages spell the result `IMP!` and do not name the module that declares
  `IMP`. `compile_NSObject_method_for` and `compile_NSObject_instanceMethod_for` decide it: they
  write `IMP?` and import only Foundation and ProbeKit. Either the build succeeds, or it fails
  with an error about `IMP`.

## D3. Compile probes of the `Foundation/NSObject` and `Foundation/KVC` entries

Each entry of `Foundation/NSObject` (42) and of `Foundation/KVC` (40,
including `NSObject.setValue(_:forKey:)`) now names the probe whose second line says that it probes
the entry. The NSObject probes are under `conformance/probes/Foundation/NSObject/` and the KVC
probes under `conformance/probes/Foundation/KVC/`. Every one of these probes has a golden [G].
Whether each one passes on the target is for the judge to print, not for this memo to state.
The two KVC operator members (`NSKeyValueOperator.==(_:_:)` and `hash(into:)`) are named the same way.

## Documented behavior of the D2 members (own words)

- `doesNotRecognizeSelector(_:)` [Odnr]: the runtime calls it when an object can neither handle nor
  forward a message. The root class's version raises an invalid-argument exception. An override
  must not return normally.
- `forwardingTarget(for:)` [Ofwd]: lets an object name another object to receive a message that it
  does not handle itself. This happens before full forwarding. A nil result, which is the root
  class's, means no redirection. The result must not be the object itself.
- `initialize()` [Oinit]: the runtime sends it once to a class just before the class, or a class
  that inherits from it, receives its first message. Superclasses get it before subclasses.
  Concurrent senders wait until the first one finishes. An inherited implementation can run more
  than once, when a subclass has none of its own or calls the superclass's.
- `load()` [Oload]: sent when a class or category is added to the runtime, if that class or
  category implements the method. A class gets it after its superclasses do, and a category after
  its class. The runtime does not call a Swift class's own `load` automatically.
- `method(for:)` [Oimp] and `instanceMethod(for:)` [OimpI]: return the address of the
  implementation for a selector. `method(for:)` gives the receiver's method: an instance method
  for an instance receiver, a class method for a class receiver. `instanceMethod(for:)` gives the
  method of the class's instances.
- `resolveInstanceMethod(_:)` [OresI] and `resolveClassMethod(_:)` [OresC]: hooks in which a class
  can add a method for a selector and then answer whether it did. They run before forwarding, and
  also when `responds(to:)` or `instancesRespond(to:)` asks about the selector.

This item does not probe behavior; its goal is the compile probes. The following are not probed,
with the inputs that would settle them:
- `NSObject().forwardingTarget(for: NSSelectorFromString("x"))`: is the result nil or not?
- `NSObject.resolveInstanceMethod(NSSelectorFromString("x"))` and
  `NSObject.resolveClassMethod(NSSelectorFromString("x"))`, for a selector no class implements:
  is each result true or false?
- `NSObject().method(for: NSSelectorFromString("description")) != nil`, and the same comparison
  with `NSObject.instanceMethod(for:)`.
- `NSObject().doesNotRecognizeSelector(NSSelectorFromString("x"))`: does the process end? If
  Apple's code crashes, record only that the process ended (R66).

<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSSet

Spec memo for the classes `NSSet`, `NSMutableSet` and `NSCountedSet` (creation, membership by
equality, the members and their order, enumeration with blocks, enumerators and iterators,
comparing sets, deriving new sets, the key-value members, the text descriptions, mutation, the
counts of a counted set, `isEqual`, hashing and copying, archiving), for the class `NSNull`
(the one object that stands for an absent value inside a collection), and for the bridging
between Swift's `Set` and `NSSet`, members included (PROMPT.md §7.6 step 2). `NSOrderedSet` and
`NSIndexSet` are areas of their own.

Every statement under "Documented behavior" is an own-words summary of the cited source; nothing
is quoted. "Unspecified" marks what the sources do not say; each such item states the inputs that
make the open answers differ and the value that tells them apart. The statements that rest on an
observation are those of "What the oracle's build refused", "Ended the process" and "What the
first run answered", from the oracle's first run of this area unless a line names a later one
(the goldens of `conformance/goldens/Foundation/NSSet/`), and the goldens cited under "Not
probed" and "Construction orders"; each names the public probes whose goldens it rests on.
Where the memo names what the oracle found for `Foundation/NSDictionary` or
`Foundation/NSArray`, it says so, and that is a fact about those classes only; for sets it is a
reason to keep a case apart, not an answer. Where a documented statement and a golden disagree,
the golden decides, and the statement is then marked so.

This area began as a baseline (PROMPT.md §7.6, "Baseline areas"). The backlog item
`Foundation/NSSetCarrier` implements the classes from this memo and the public probes, and
`Foundation/NSSetListing` lists the area in `conformance/TARGET_AREAS.txt`.

The reference pages say that a set is an unordered collection of distinct objects, that
membership is decided with `isEqual(_:)`, that an array or a C array with repeated objects gives
a set that holds each once, that `allObjects` has no defined order and `anyObject()` picks at
the set's convenience, how `isEqual(to:)`, `isSubset(of:)` and `intersects(_:)` compare, that
`value(forKey:)` answers a set that leaves out the members answering `nil`, how
`description(withLocale:)` renders each member, what each mutating member of `NSMutableSet`
does to the receiver, that a counted set keeps one counter per distinct object which `add(_:)`
raises and `remove(_:)` lowers, that its `count` counts distinct objects and its enumerator
gives each object once, and that `NSNull` is a singleton. The archived "Collections Programming
Topics" adds that members are kept by strong reference and not copied, that members must
implement `hash` and `isEqual:` and must not change their hash while inside a set, how
`union(_:)`, `intersect(_:)` and `minus(_:)` treat the counts of a counted set, how the copying
members treat the mutability of each level, that an enumerator raises when its collection is
changed under it, and that an exhausted enumerator stays exhausted. The archived "Number and
Value Programming Topics" adds that the null object is not `nil` and not `false` and is tested
by comparing objects. The Swift page of `Set` says which element types bridge and when bridging
copies; the open-source overlay file gives the bodies of the five members Swift adds to `NSSet`.
No source gives the order in which members come out, which of two equal objects a set keeps,
how numbers, strings and booleans of different classes compare as members, what `remove(_:)`
of `NSMutableSet` does with an absent object, what `count(for:)` answers for one, whether
equality and the copies of a counted set take the counts into account, the result class or
identity of copies, the value of `hash`, the exact text of any description (that of `NSNull`
aside, which a guide's sample shows inside an array), what `.reverse` and `.concurrent` mean
for a set, what the members without a stated exception do at their edges (a negative capacity, a
`nil` C array), or how `NSNull` is obtained, compared, hashed, copied and archived in Swift.

## Sources

Fetched 2026-12-07, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the archived guides were read as the HTML
pages named; the overlay file was read from its repository at the tag named. The exact URL of
each symbol is in `api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [NS] | https://developer.apple.com/documentation/foundation/nsset (overview: the three set classes, static and dynamic sets, when to prefer a set to an array, the three primitive methods; lists of members and conformances) |
| [NSm] | the member pages under [NS] that `api-docs` lists for `NSSet`: `init()`, `init(object:)`, `init(objects:count:)-7kift`, `init(objects:count:)-65ni4`, `init(objects:)`, `init(array:)`, `init(set:)-1xovx`, `init(set:)-7a7ws`, `init(set:copyitems:)`, `init(coder:)`, `count`, `allobjects`, `anyobject()`, `contains(_:)`, `member(_:)`, `objectenumerator()`, `enumerateobjects(_:)`, `enumerateobjects(options:using:)`, `objects(passingtest:)`, `objects(options:passingtest:)`, `issubset(of:)`, `intersects(_:)`, `isequal(to:)`, `adding(_:)`, `addingobjects(from:)-2i31h`, `addingobjects(from:)-544m9`, `value(forkey:)`, `setvalue(_:forkey:)`, `description`, `description(withlocale:)`, `sequence-implementations`, `makeiterator()`, `underestimatedcount`; and, read to place them outside the area, `filtered(using:)`, `sortedarray(using:)`, `addobserver(_:forkeypath:options:context:)`, `removeobserver(_:forkeypath:)`, `init(collectionviewindexpath:)`, `enumerateindexpaths(options:using:)` |
| [MS] | https://developer.apple.com/documentation/foundation/nsmutableset (overview: the two primitive methods; lists of members and conformances) |
| [MSm] | the member pages under [MS]: `init()`, `init(capacity:)`, `init(coder:)`, `init(objects:count:)`, `add(_:)`, `addobjects(from:)`, `remove(_:)`, `removeallobjects()`, `union(_:)`, `minus(_:)`, `intersect(_:)`, `setset(_:)`; and, read to place it outside the area, `filter(using:)` |
| [CS] | https://developer.apple.com/documentation/foundation/nscountedset (overview: the counter of each distinct object, what `count` means, subclassing; lists of members and conformances) |
| [CSm] | the member pages under [CS]: `init(capacity:)`, `init(array:)`, `init(set:)`, `add(_:)`, `remove(_:)`, `count(for:)`, `objectenumerator()` |
| [NN] | https://developer.apple.com/documentation/foundation/nsnull (abstract and overview; lists of members and conformances) and its one member page `init(coder:)` |
| [SwS] | https://developer.apple.com/documentation/swift/set (section "Bridging Between Set and NSSet") |
| [SwR] | https://developer.apple.com/documentation/swift/expressiblebyarrayliteral/init(arrayliteral:) ; https://developer.apple.com/documentation/swift/customreflectable/custommirror (fetched to confirm that the pages the two requirement entries cite exist; their text is not used) |
| [G-Se] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Collections/Articles/Sets.html (archived "Collections Programming Topics", chapter "Sets": fundamentals, mutable sets, counted sets, using sets) |
| [G-Cp] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Collections/Articles/Copying.html (chapter "Copying Collections": shallow and deep copies, copying and mutability) |
| [G-En] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Collections/Articles/Enumerators.html (chapter "Enumeration": fast enumeration, block enumeration, enumerators) |
| [G-Nu] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/NumbersandValues/Articles/Null.html (archived "Number and Value Programming Topics", chapter "Using NSNull") |
| [Ov] | https://github.com/apple/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/NSSet.swift (Apple's official open source, Apache-2.0 with the runtime library exception: the Swift overlay of `NSSet` as last published in source form) |

Two paths answered 404 and have no page: `foundation/nsset/init(arrayliteral:)` and
`foundation/nsnull/init()`.

The guides [G-*] were last updated in 2008 and 2010 and written for Objective-C; they name the
methods by their selectors (`member:` is `member(_:)`, `countForObject:` is `count(for:)`,
`unionSet:` is `union(_:)`, `intersectSet:` is `intersect(_:)`, `minusSet:` is `minus(_:)`,
`isEqualToSet:` is `isEqual(to:)`, `initWithSet:copyItems:` is `init(set:copyItems:)`,
`copyWithZone:` is `copy(with:)`). Their statements about retain and release messages describe
memory management and are not taken as behavior. [G-Cp] states its rules for
`initWithArray:copyItems:`; the page of `init(set:copyItems:)` repeats the same rules for sets,
and they are cited together.

[Ov] is the source of the overlay as of Swift 5.4, the last release that carried it in the
compiler's repository; the overlay the oracle's runtime ships may differ. Its facts are taken as
what is known of the members that have no text on their pages, each is marked [Ov] where used,
and each has an item under "Unspecified" that confirms it on the oracle. Nothing of its text is
copied; `NSEnumerator`, `NSFastEnumerationIterator` and `NSEnumerationOptions` are specified in
`docs/spec/Foundation/NSDictionary.md` from their own pages, which were not fetched again.

## Scope

### The declarations

114 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSSet"`:

- `NSSet`, kind `class` [NS]; 34 members: the initializers `init()`, `init(object:)`,
  `init(objects:count:)` (two: the designated one, whose pointer is optional, and a `convenience`
  one, whose pointer is not), `init(objects:)`, `init(array:)`, `init(set:)` (two: one taking
  `Set<AnyHashable>`, one taking `NSSet`), `init(set:copyItems:)`, `init(coder:)`, and
  `init(arrayLiteral:)`, recorded as the requirement of `ExpressibleByArrayLiteral` (no page of
  its own; the declaration is that of [Ov]); `count`, `allObjects`, `anyObject()`,
  `contains(_:)`, `member(_:)`, `objectEnumerator()`, `enumerateObjects(_:)`,
  `enumerateObjects(options:using:)`, `objects(passingTest:)`, `objects(options:passingTest:)`;
  `isSubset(of:)`, `intersects(_:)`, `isEqual(to:)`; `adding(_:)`, `addingObjects(from:)` (two:
  one taking `Set<AnyHashable>`, one taking `[Any]`); `value(forKey:)`, `setValue(_:forKey:)`;
  `description`, `description(withLocale:)`; `makeIterator()`, `underestimatedCount`;
  `customMirror`, recorded as the requirement of `CustomReflectable` (no page of its own; [Ov]
  declares it); and 14 conformances: `CVarArg`, `CustomDebugStringConvertible`,
  `CustomReflectable`, `CustomStringConvertible`, `Equatable`, `ExpressibleByArrayLiteral`,
  `Hashable`, `NSCoding`, `NSCopying`, `NSFastEnumeration`, `NSMutableCopying`,
  `NSObjectProtocol`, `NSSecureCoding`, `Sequence`.
- `NSMutableSet`, kind `class` [MS]; 12 members: `init()`, `init(capacity:)`, `init(coder:)`,
  `init(objects:count:)`; `add(_:)`, `addObjects(from:)`, `remove(_:)`, `removeAllObjects()`,
  `union(_:)`, `minus(_:)`, `intersect(_:)`, `setSet(_:)`; and 15 conformances: the 14 of
  `NSSet` and `SendableMetatype` (the page's `Sendable` is refused by the compiler and has no
  entry, K3).
- `NSCountedSet`, kind `class` [CS]; 7 members: `init(capacity:)`, `init(array:)`, `init(set:)`;
  `add(_:)`, `remove(_:)`, `count(for:)`, `objectEnumerator()`; and the same 15 conformances.
- `NSNull`, kind `class` [NN]; 2 members: `init(coder:)` and `init()` (see the decisions below);
  and 11 conformances: `CVarArg`, `CustomDebugStringConvertible`, `CustomStringConvertible`,
  `Equatable`, `Hashable`, `NSCoding`, `NSCopying`, `NSObjectProtocol`, `NSSecureCoding`,
  `Sendable`, `SendableMetatype`.

Each entry names a compile probe under `compileProbe`, as the entries of the earlier areas do;
the probes themselves are the probe author's stage. Nothing is declared under `Sources/`: the
area is a baseline area, and the declarations are owed by `Foundation/NSSetCarrier` (ADR-0055).

### Decisions taken from the pages

- Availability is as each page gives it. From iOS 2.0: the four classes and most members. From
  4.0: the block members (both `enumerateObjects`, both `objects(...passingTest:)`). From 8.0:
  the members Swift adds (`init(objects:)`, `init(set:)` taking `NSSet`, `makeIterator()`,
  `underestimatedCount`). `adding(_:)` and both `addingObjects(from:)` are from iOS 2.0 with
  macOS 10.5 and Mac Catalyst 13.1, as their pages give them. No member of the area is marked
  deprecated on its page.
- `init(arrayLiteral:)` and `customMirror` of `NSSet` have no page. [NS] lists the conformances
  they are the requirements of, and [Ov] gives both declarations; the entries cite the pages of
  the requirements [SwR] and carry the availability of the class, as the entry of
  `NSArray.customMirror` does. Whether a literal with members of different types builds is item
  K2, and the entry is corrected by the compiler's answer.
- `NSNull.init()`. [NN] lists one initializer, `init(coder:)`, and no page exists for `init()`
  or for a Swift form of the class method that [G-Nu] uses in Objective-C to obtain the object.
  [NN] says `NSNull` inherits from `NSObject`, whose `init()` has a page and an entry
  (`NSObject.init()`); the entry `NSNull.init()` cites that page and says nothing more than
  that the inherited initializer is spelled `NSNull()`. Whether it builds is item K1; if the
  oracle's build refuses it, the entry is removed and the way to obtain the object goes to
  `docs/known-gaps.md` as an API without a page. What `NSNull()` answers (the singleton or a new
  object) is item Z1. The Objective-C class method has no entry.
- `init(objects:count:)` has three pages: the designated initializer of `NSSet` (pointer
  optional), a `convenience` one of `NSSet` (pointer not optional), and one of `NSMutableSet`
  (pointer not optional, no text). All three are entries; which a call resolves to is item K4.
- `NSCountedSet` has pages for three initializers only. The entries follow the pages; which of
  the initializers of its superclasses a counted set can be made with (`NSCountedSet()`,
  `NSCountedSet(object:)`, `NSCountedSet(objects:)`, an array literal) is item K6 and adds no
  entry.
- The declarations are kept as the pages spell them: `@nonobjc` on `init(set:)` taking `NSSet`
  and on `underestimatedCount`, the default arguments `= []` of the options parameters, the
  results of type `Set<AnyHashable>` where the Objective-C methods answer a set (`adding(_:)`,
  both `addingObjects(from:)`, both `objects(...passingTest:)`), the parameters of type
  `Set<AnyHashable>` (`isSubset(of:)`, `intersects(_:)`, `isEqual(to:)`, `union(_:)`,
  `minus(_:)`, `intersect(_:)`, `setSet(_:)`, `init(set:)`, `init(set:copyItems:)`), the result
  `Any` of `value(forKey:)`.
- [NS] lists `Copyable` and `Escapable` among the conformances of `NSSet`, and [NN] lists them
  and `CAAction` for `NSNull`. None is an entry: the first two are what every type has, as in the
  earlier areas, and `CAAction` belongs to QuartzCore. [NS] lists no `Sendable` for `NSSet`;
  [MS] and [CS] list `Sendable` and `SendableMetatype` for the two mutable classes, and [NN]
  lists both for `NSNull`. The entries follow the pages. For `NSMutableDictionary` and
  `NSMutableArray` the oracle's build refused the `Sendable` conformance
  (`docs/spec/Foundation/NSDictionary.md` and `NSArray.md`, "What the oracle's build refused");
  for sets that is item K3, and each `Sendable` compile probe stands apart from everything else
  so that a refusal costs one probe and corrects one entry. The oracle's build refused it for
  `NSMutableSet` and `NSCountedSet` ("What the oracle's build refused"); those two entries are
  removed, and `NSNull:Sendable` stays.
- `NSEnumerator`, `NSFastEnumerationIterator`, `NSEnumerationOptions` are entries of
  `Foundation/NSDictionary`; the members here that take or return them rest on those entries.
  `NSCoder`, `ObjCBool`, `Mirror`, `Set` and `AnyHashable` are used as the types of parameters
  and results and are not entries of this area.

### Not in this area

- `filtered(using:)` of `NSSet` and `filter(using:)` of `NSMutableSet` [NSm], [MSm]: they take an
  `NSPredicate`; they belong to the area that takes that class.
- `sortedArray(using:)` [NSm]: it takes `[NSSortDescriptor]`; the area that takes that class.
- The three key-value observing members of [NSm] (`addObserver(_:forKeyPath:options:context:)`,
  `removeObserver(_:forKeyPath:context:)`, `removeObserver(_:forKeyPath:)`): the pages say only
  that the call raises because sets are not observable; `Foundation/KVO`.
- `init(collectionViewIndexPath:)`, `init(collectionViewIndexPaths:)` and
  `enumerateIndexPaths(options:using:)` [NSm]: the pages give them for macOS alone (from 10.11)
  with no text; they are not available on iOS.
- `makeObjectsPerformSelector:` and `setWithObjects:` with a `nil` terminator, which [G-Se]
  mentions: no Swift page.
- `NSOrderedSet`, `NSMutableOrderedSet`, `NSIndexSet`: areas of their own. `NSHashTable`, which
  [NS] and [G-Se] name as an alternative: another type.
- `CFSet`, `CFMutableSet`, `CFBag`, `CFNull` and toll-free bridging [NS], [MS], [CS], [NN]: Core
  Foundation.
- `NSEnumerator`, `NSFastEnumerationIterator`, `NSEnumerationOptions` as types:
  `Foundation/NSDictionary`. Here they are reached through the members of the set classes, and
  what a set's enumerators answer is specified here. `NSFastEnumeration` and
  `countByEnumerating(with:objects:count:)`: entries of `Foundation/Bridge`; here fast
  enumeration is reached only through `for`-`in`, `makeIterator()` and
  `NSFastEnumerationIterator`.
- `NSArray`, `NSDictionary`, `NSNumber`, `NSString`, `NSKeyedArchiver`, `NSKeyedUnarchiver`,
  `JSONSerialization`: used here as members and as tools. Z8 calls
  `jsonObject(with:)` and `data(withJSONObject:)`; the members of `JSONSerialization` belong to
  `Foundation/JSONSerialization` (`docs/spec/Foundation/JSONSerialization.md`; see also "For the
  implementer").
- Key-value coding beyond what `value(forKey:)` and `setValue(_:forKey:)` of `NSSet` say (key
  paths, the collection operators): `Foundation/KVC`.
- Subclassing the set classes ([NS], [MS], [CS] "Subclassing Notes"): what a subclass must
  override is recorded as D5; no behavior of a subclass of the probe's own is specified.

## Documented behavior

### Sets and members

- D1. A set is an unordered collection of distinct objects. `NSSet` is static: its members are
  fixed when it is made. `NSMutableSet` is dynamic: members can be added and removed at any
  time. `NSCountedSet`, a subclass of `NSMutableSet`, lets one object be added more than once and
  keeps a counter for it [NS], [MS], [CS], [G-Se]. The mutability of the set says nothing of the
  mutability of a member: a member that can change can be changed while it sits in an immutable
  set [G-Se].
- D2. Whether an object is in a set is decided by `isEqual(_:)` [NSm: `contains(_:)`,
  `member(_:)`]. Members must implement `hash` and `isEqual:` [G-Se]. A member whose `hash`
  depends on its state must not be changed while it is in a set [G-Se].
- D3. Adding an object to a set keeps a strong reference to it; the object is not copied, except
  by `init(set:copyItems:)` with `true` [G-Se].
- D4. `nil` is not a member; `NSNull` exists to stand for an absent value in a collection that
  cannot hold `nil` [NN], [G-Nu]. In Swift the parameters that take a member are of type `Any`,
  not optional, so no call can pass `nil`.
- D5. A subclass of `NSSet` must override `count`, `member(_:)` and `objectEnumerator()`; a
  subclass of `NSMutableSet` also `add(_:)` and `remove(_:)` [NS], [MS]. `NSCountedSet` is not a
  class cluster and has no primitive methods; a subclass that changes how objects are stored
  overrides `add(_:)`, `remove(_:)`, `objectEnumerator()` and `count(for:)` and the primitives of
  its superclasses [CS].
- D6. A set tests membership faster than an array does [NS]; with a good hash function reading,
  adding and removing a member take constant time, with a poor one up to linear time [G-Se].
  No timing is specified here.

### Creating

- D7. `init()` gives a set and is a designated initializer of `NSSet`; `NSMutableSet` has its own
  `init()`, designated too [NSm], [MSm]. Neither page says that the set is empty (item C1).
- D8. `init(object:)` gives a set whose one member is the object [NSm].
- D9. `init(objects:count:)` takes the first `cnt` objects of a C array; an object that occurs
  more than once among them is in the set once. The form with an optional pointer is a
  designated initializer of `NSSet` [NSm]. The page of `NSMutableSet.init(objects:count:)` has no
  text [MSm].
- D10. `init(array:)` gives a set of the objects of the array; an object that occurs more than
  once is in the set once [NSm].
- D11. `init(set:)` gives a set of the members of the other set, in both forms [NSm]. The form
  taking an `NSSet` reads the members of that set and hands them to `init(objects:count:)`
  [Ov].
- D12. `init(set:copyItems:)` with `true` sends `copy(with:)` to each member and adds the copies;
  every member must adopt `NSCopying` [NSm], and one that does not is a runtime error [G-Cp].
  With `false` the new set holds the same objects. With `true` the first level below the set
  becomes immutable; with `false` it keeps its mutability; deeper levels keep theirs either way
  [NSm], [G-Cp]. The new set itself has the mutability of the class it was made as [G-Cp].
  The golden of `c7_copyitems_true_two_levels` disagrees with the clause on deeper levels: the
  object read at the second level is neither an `NSMutableString` nor the original (C7); the
  golden decides.
- D13. `init(objects:)` and `init(arrayLiteral:)` have no text; both hand their arguments, as an
  array, to `init(array:)` [Ov], so D10 applies.
- D14. `init(coder:)` of `NSSet`, of `NSMutableSet` and of `NSNull` has no text [NSm], [MSm],
  [NN].
- D15. `NSMutableSet.init(capacity:)` gives a mutable set with room for that many members; the
  number only sizes the first allocation, and the set grows as needed. It is a designated
  initializer [MSm].
- D16. `NSCountedSet.init(capacity:)` is the designated initializer of the class; the capacity is
  a hint, the count of a new counted set is 0, and the set grows and shrinks as objects come and
  go. `init(array:)` and `init(set:)` give a counted set with the contents of the array or the
  set [CSm]. No page says what counts the objects of an array with repeats get (item C11).

### Reading

- D17. `count` is the number of members [NSm]. For a counted set it is the number of distinct
  objects, not the sum of the counters [CS].
- D18. `allObjects` is an array of the members, empty for an empty set, in no defined order
  [NSm].
- D19. `anyObject()` answers one of the members, or `nil` for an empty set; which one is up to
  the set and is not promised to be random [NSm], [G-Se].
- D20. `contains(_:)` answers whether an object equal to the argument, by `isEqual(_:)`, is in
  the set [NSm].
- D21. `member(_:)` answers the object of the set that is equal to the argument, or `nil` when
  there is none [NSm], [G-Se].
- D22. `count(for:)` of a counted set answers the counter of the object: how many times it is in
  the set [CSm], that is, how many times it was added [G-Se].

### Enumerating

- D23. `objectEnumerator()` answers an enumerator that gives each member [NSm]; for a counted set
  each object once, whatever its counter [CSm]. The set must not be changed while it is
  enumerated; to change it, enumerate `allObjects` instead [NSm], [CSm]. An enumerator raises
  when its collection is changed during enumeration [G-En]. `nextObject()` answers `nil` once
  the members are used up, and an exhausted enumerator cannot be started again; an enumerator
  keeps its collection alive [G-En].
- D24. `enumerateObjects(_:)` and `enumerateObjects(options:using:)` call the block once for each
  member, with the member and a pointer to a stop flag; setting the flag to `true` ends the
  enumeration, and the block must only ever set it to `true` [NSm]. The page of the second says
  only that the options are a bit mask.
- D25. `objects(passingTest:)` and `objects(options:passingTest:)` answer the set of the members
  for which the block answers `true`; the block gets the same two arguments as in D24 [NSm].
- D26. In Swift the set classes are `Sequence`s [NS]. `makeIterator()` answers an
  `NSFastEnumerationIterator` [NSm] made from the set itself [Ov]; `underestimatedCount` is at
  most the number of elements [NSm].

### Comparing, deriving, copying

- D27. `isEqual(to:)` answers `true` when the two sets have the same number of members and every
  member of one is in the other; `isSubset(of:)` when every member of the receiver is in the
  other set; `intersects(_:)` when at least one member of the receiver is in the other set. All
  three test members with `isEqual(_:)` [NSm].
- D28. `adding(_:)` answers a new set of the receiver's members and the object;
  `addingObjects(from:)` a new set of the receiver's members and those of the other set or of
  the array [NSm]. In Swift each result is a `Set<AnyHashable>`.
- D29. All four classes adopt `NSCopying`, `NSCoding` and `NSSecureCoding`; the three set classes
  also `NSMutableCopying` [NS], [MS], [CS], [NN]. `copy(with:)` of a collection is shallow, and
  makes the surface level immutable while every deeper level keeps its mutability [NSm:
  `init(set:copyItems:)`], [G-Cp].

### The key-value members

- D30. `value(forKey:)` answers a set of the results of asking each member for the value of the
  key. A member that answers `nil` adds nothing, so the result can have fewer members than the
  receiver; the page contrasts this with `NSArray`, which puts `NSNull` there [NSm]. The Swift
  result is of type `Any`.
- D31. `setValue(_:forKey:)` sends the same message, with the value and the key, to each member
  [NSm].

### Describing

- D32. `description` is a string that shows the contents of the set in the form of a property
  list [NSm].
- D33. `description(withLocale:)` shows the contents the same way and renders each member by
  asking it for its description with that locale when the member answers that message, and for
  its `description` otherwise; the locale may be a dictionary or a locale object [NSm].
- D34. `customMirror` is the mirror of the set bridged to a Swift `Set<NSObject>` [Ov].

### Changing a mutable set

- D35. `add(_:)` adds the object when no equal object is a member [MSm]. `addObjects(from:)` adds
  each object of the array that is not a member yet [MSm].
- D36. `remove(_:)` removes the object from the set [MSm]. The page does not say what happens
  when the object is not a member (item M3).
- D37. `removeAllObjects()` leaves the set empty [MSm].
- D38. `union(_:)` adds each member of the other set that the receiver lacks; `minus(_:)` removes
  each member of the other set that the receiver has; `intersect(_:)` removes each member of the
  receiver that is not in the other set; `setSet(_:)` empties the receiver and then adds each
  member of the other set [MSm], [G-Se].

### Counted sets

- D39. `add(_:)` of a counted set raises the counter of the object when an equal object is a
  member, and makes it a member otherwise [CSm].
- D40. `remove(_:)` of a counted set lowers the counter of the object when it is a member, takes
  the object out of the set when the counter reaches 0, and does nothing when the object is not
  a member [CSm]. An object must be removed as many times as it was added before it is gone
  [CS], [G-Se].
- D41. Of the inherited members [G-Se] says: `union(_:)` adds every member of the other set even
  when the receiver has it already; `intersect(_:)` removes what the other set lacks and, for an
  object that either set holds more than once, leaves it as many times as the set with fewer
  instances holds it; `minus(_:)` removes one instance of an object that the receiver holds more
  than once. In Swift the other set is a `Set<AnyHashable>`, which holds each member once; what
  that makes of these three rules is items M6 to M8.

### Bridging

- D42. `Set` and `NSSet` convert to each other with `as` when the element type is a class, an
  `@objc` protocol, or a type that bridges to a Foundation type [SwS].
- D43. From `Set` to `NSSet` takes constant time and space. When the element type is neither a
  class nor an `@objc` protocol the elements are bridged when each is first reached, so the
  first operation that reads the contents can take linear time [SwS].
- D44. From `NSSet` to `Set` first sends `copy(with:)` to the set to get an immutable copy and
  then does constant work. An immutable `NSSet` answers itself to `copy(with:)`; the cost of
  copying a mutable one is not stated. The `Set` and the `NSSet` then share storage, copied when
  one of them is written [SwS].
- D45. How the conversion from `NSSet` proceeds, as [Ov] writes it: when the element type is a
  class or `@objc` protocol the `Set` wraps the copy of D44. When the element type is `String`
  the members are read one by one and inserted into a new `Set`, because `String` and `NSString`
  differ in what they call equal; two members that are different as `NSString` and equal as
  `String` become one element. For every other element type a new `Set` is built from the
  members, each cast by force to the element type. The conditional cast (`as?`) goes through
  `Set<NSObject>` and answers `nil` when a member does not convert. An absent `NSSet` converts to
  an empty `Set`. An `NSSet` placed in an `AnyHashable` is represented by its conversion to
  `Set<AnyHashable>`.

### NSNull

- D46. `NSNull` is a singleton: one object that stands for a null value in collections that do
  not allow `nil` [NN], [G-Nu].
- D47. The null object means that a value is absent; it is not a logical value, so it is not
  `false`, and although it means what `nil` means it is not equal to `nil`. Whether a value is
  null is tested by comparing it with the null object directly [G-Nu].
- D48. The sample of [G-Nu] logs an array whose one element is the null object, and the element
  appears there as `<null>`. That is a statement about the text an array gives for the element
  in Objective-C; what `description` of the object answers in Swift is item Z5.

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- **Record Swift values only.** `Bool`, `Int`, `String`, `Double`, and arrays and string-keyed
  dictionaries of them. Never hand an `NSSet`, an `NSString`, an `NSNumber`, an `NSNull`, an
  `AnyHashable`, a `Set<AnyHashable>` or a value of type `Any` to the recorder. A member is
  recorded by converting it in the probe: `as? String` for a string, `(x as? NSNumber)?.intValue`
  or `.doubleValue` for a number, `is NSNull` as a `Bool`; an absent value as `nil` through an
  optional, or, where an item asks, as a `Bool` "is nil" first.
- **Order.** The order of members is undefined (D18). Wherever an item does not ask about order,
  a probe sorts what it records (strings by `<`, numbers by value). The items that ask about
  order (A2) record it as it comes; an order that varies between the oracle's runs is
  quarantined there and not elsewhere (PROMPT.md §7.2). Agreement between two orders (A1) is
  recorded as a `Bool` computed in the probe, not as the orders.
- **Sets made for order items.** Only sets made with `init(array:)` or `add(_:)` from `NSString`
  or `NSNumber` members are used where order is recorded, never one bridged from a Swift `Set`,
  whose order follows Swift's per-process hashing.
- **Hash values** are recorded as equalities between two hashes, never as numbers.
- **Identity** is observed with `===` on two `AnyObject`s that are both alive at that point; every
  object whose identity matters is kept in a constant to the end of the probe. Where an item
  asks which of two equal objects a set holds, the two are `NSMutableString`s of the same text
  (equal, not identical) or two instances of the probe's own class, and the answer is the pair
  of `Bool`s "is the first", "is the second".
- **The probe's own classes.** A member class of the probe is a `final class` inheriting from
  `NSObject`, with `isEqual(_:)` and `hash` overridden to compare and hash one stored integer;
  where an item copies members it adopts `NSCopying` with a counter of `copy(with:)` calls kept
  in the instance, and its `copy(with:)` answers a new instance or `self` as the item says.
  Counters of `isEqual(_:)` and `hash` calls, where an item asks who was asked, are kept in the
  instance too, never in a global. No probe records the name of such a class.
- **Class and mutability** of a result are recorded only through `isKind(of:)` or `is` with a
  public class the probe names (`NSSet`, `NSMutableSet`, `NSCountedSet`, `NSMutableString`,
  `NSNumber`, `NSString`, `NSNull`), never through `type(of:)` or a class name, which give
  private class names.
- **Results of type `Set<AnyHashable>`** are recorded as their count and their members converted
  and sorted. Arguments of that type are written as Swift set literals or made with
  `as! Set<AnyHashable>` from an `NSSet` the probe built, as the item says; the two ways are
  different cases.
- **Booleans and numbers stored as members.** `true` placed where the API takes `Any` becomes an
  `NSNumber`; an item that cares records both `intValue` and whether `as? Bool` succeeds.
- **Text** that a set produces is recorded as the string, and also as the array of its UTF-16
  code units where an item involves anything outside ASCII or any white space. Text outside
  ASCII is written in the probe with `\u{...}` escapes. A description of a set with more than
  one member depends on the order; such a probe records the description only where the item
  asks for it, and otherwise a set of one member.
- **Locales** are passed explicitly (`Locale(identifier: "en_US_POSIX")`, `"de_DE"`, or `nil`);
  nothing depends on the user's locale or time zone.
- **Errors** are recorded as `domain` and `code` of `error as NSError`, never their text; whether
  a call threw is recorded as a `Bool` under its own key before anything that depends on it.
- **Blocks.** The number of calls of a block is counted in a local variable; with `.concurrent`
  the probe guards its collection with an `NSLock` and records only counts and sorted contents,
  never the thread or the order.
- **May end the process.** Items so marked can raise an Objective-C exception, which Swift cannot
  catch, or trap. Each such call is alone in its probe, made after every other value of its case
  has been recorded. If it ends the process, the memo records only that the process ended, the
  precondition and the bounding probes, never the text of the failure. The calls that the pages
  say raise are not made at all (see "Not probed").
- **Building on Linux.** A baseline probe is built on Linux against the toolchain's Foundation.
  Members that module may lack or spell differently are found by building, not from this memo.
- An item is a group for reference, not one behavior. Each case an item lists (one input, one
  member on one kind of receiver) is a behavior with an answer of its own, and a probe of its
  own.

## What the oracle's build refused

The oracle's first build of this area (PROMPT.md §7.2 step 1) refused these spellings. Each is a
fact of the compiler, not of the pages, and the compiler decides what source can use. The probes
were removed; nothing else of their items depended on them.

- K3. `NSSet`, `NSMutableSet` and `NSCountedSet` where `Sendable` is required (probes
  `k3_sendable_nsset`, `k3_sendable_nsmutableset`, `k3_sendable_nscountedset`,
  `compile_NSMutableSet_conforms_sendable`, `compile_NSCountedSet_conforms_sendable`, removed):
  refused, the conformance of `NSSet` to `Sendable` being unavailable and the two subclasses
  inheriting it, as `NSMutableDictionary` and `NSMutableArray` do. The pages [MS] and [CS] list
  the conformance; the entries `NSMutableSet:Sendable` and `NSCountedSet:Sendable` are removed.
  `SendableMetatype` keeps its entries and compile probes for both classes, and `NSNull` builds
  where `Sendable` is required (`k3_sendable_nsnull`, `compile_NSNull_conforms_sendable`).
- K10. An `NSSet` variable passed to `union(_:)` of an `NSMutableSet` without a cast, and with
  `as Set<AnyHashable>` (probes `k10_union_nsset_plain`, `k10_union_nsset_as`, removed):
  refused, `NSSet` not being convertible to `Set<AnyHashable>` without a forced cast. The form
  with `as!` builds (`k10_union_nsset_forced`), and literals build for the four members
  (`k10_union_literal`, `k10_minus_literal`, `k10_intersect_literal`, `k10_setset_literal`).
- A2, a later run (2026-12-08). `mutablecopy()`, all in lower case, on an `NSCountedSet` (probes
  `a2_counted_added{12,13,21}_removed_to{7,3,4}_mutablecopy_order`): refused, the class having no
  member of that name. It is an error of the probes, not a fact about the API: the member is
  `mutableCopy()` (https://developer.apple.com/documentation/objectivec/nsobject-swift.class/mutablecopy(),
  whose address alone is in lower case), which `a2_counted_mutablecopy_7_order` calls on the same
  class and builds. These probes were corrected by the spelling, not removed; what they ask is
  answered ("Construction orders").

## Unspecified: confirm with a probe

The items stay as worded before the oracle's first run; their answers are under "What the first
run answered".

### K: what the compiler decides

- K1. Whether `NSNull()` builds (no page for the initializer; `NSObject` gives `init()`), and
  whether `let n: NSNull = NSNull()` then `is NSNull` at run time (a `Bool`).
- K2. Whether these build, each in its own probe: `let s: NSSet = ["a", "b"]`;
  `let s: NSSet = [1, "a", 2.5]` (members of different types, which the declaration of [Ov]
  with `Any...` allows); `let s: NSSet = []`; `let m: NSMutableSet = ["a"]`;
  `let c: NSCountedSet = ["a", "a"]`. For the last two, whether the object
  `isKind(of: NSMutableSet.self)` and `isKind(of: NSCountedSet.self)` at run time, and for the
  counted one `count` and `count(for: "a")`.
- K3. Whether a value of each class can be passed where `Sendable` is required (a generic
  function of the probe with `T: Sendable`): `NSMutableSet`, `NSCountedSet`, `NSNull`, each in
  its own compile probe; and, as the opposite case, `NSSet`, for which [NS] lists no `Sendable`
  (a probe that would not build is not kept; the diagnostics of the oracle's build are the
  answer).
- K4. Which `init(objects:count:)` a call resolves to and whether both build: a call passing an
  `UnsafePointer<AnyObject>` from `withUnsafeBufferPointer` of an `[AnyObject]`; a call passing
  `nil` with count 0 (the designated form alone accepts it); the same two calls on
  `NSMutableSet` and on `NSCountedSet`.
- K5. Which `init(set:)` a call resolves to and whether each builds: with a Swift set literal
  `["a", "b"]`; with a `Set<String>` variable; with an `NSSet` variable; with an `NSMutableSet`
  variable; the same on `NSMutableSet(set:)` and `NSCountedSet(set:)`.
- K6. Whether a counted set and a mutable set can be made with the initializers of their
  superclasses, each in its own probe: `NSCountedSet()`, `NSCountedSet(object:)`,
  `NSCountedSet(objects: "a", "a")`, `NSCountedSet(set:copyItems:)`, `NSMutableSet(array:)`,
  `NSMutableSet(object:)`, `NSMutableSet(objects:)`, `NSMutableSet(set:copyItems:)`; for each
  that builds, `isKind(of:)` of the class named and `count`.
- K7. Whether `for x in s` builds on an `NSSet` with `x` of type `Any`; whether
  `for x in s.objectEnumerator()` does; whether `s.map { $0 }`, `s.filter { _ in true }` and
  `Array(s)` build and give `[Any]` (the counts).
- K8. Whether `s.contains("a")` builds on an `NSSet` without an ambiguity between the member of
  the class and the members `Sequence` gives; whether `s.contains(where: { _ in true })` builds.
- K9. Whether the results bind to their documented types without a cast:
  `let r: Set<AnyHashable> = s.adding("a")`, `let o: Set<AnyHashable> = s.objects(passingTest:
  { _, _ in true })`, `let v: Any = s.value(forKey: "k")`, `let a: [Any] = s.allObjects`.
- K10. Whether `m.union(["a", "b"])`, `m.minus(["a"])`, `m.intersect(["a"])` and
  `m.setSet(["a"])` build with literals; whether passing an `NSSet` variable to them builds
  without a cast, with `as Set<AnyHashable>`, or only with `as!`.
- K11. Whether `NSSet.supportsSecureCoding` and `NSNull.supportsSecureCoding` build and what
  each answers (a `Bool`). Both report true (`k11_supports_secure_coding_nsset`,
  `k11_supports_secure_coding_nsnull`).

### C: creating

- C1. `NSSet()` and `NSMutableSet()`: `count` (0, or not), `allObjects.count`, whether
  `anyObject()` is `nil`.
- C2. `init(object:)` with a string, with `NSNull()`, with an `NSArray`: `count`; whether
  `anyObject()` is `===` to the object passed (for the `NSArray` and for an `NSMutableString`).
- C3. `init(array:)` with two equal objects that are not identical (two `NSMutableString`s of
  `a`; two instances of the probe's class with the same integer): `count`; which of the two the
  set holds (`anyObject() === first`, `=== second`, two `Bool`s). The same for
  `init(objects:)`, the literal, and `init(objects:count:)`.
- C4. `init(array:)` with objects that may or may not be equal as members, `count` for each
  pair: `NSNumber(value: 1)` and `NSNumber(value: 1.0)`; `NSNumber(value: 1)` and
  `NSNumber(value: true)`; `NSNumber(value: 0.0)` and `NSNumber(value: -0.0)`; two
  `NSNumber(value: Double.nan)`; `NSNumber(value: 1)` and the string `"1"`; an `NSString` and an
  `NSMutableString` of `a`; `"\u{e9}"` and `"e\u{301}"` as `NSString`s; `"a"` and `"A"`; two
  `NSNull()`; two empty `NSArray`s; an `NSArray` and an `NSMutableArray` of the same strings; an
  `NSSet` and an `NSMutableSet` of the same strings.
- C5. `init(objects:count:)`: with a buffer of three distinct strings and count 3, 2, 1 and 0
  (`count`, the sorted members); with a `nil` pointer and count 0 on the designated form
  (`count`); with a buffer holding the same object three times (`count`).
- C6. `init(set:)`: from a Swift `Set<String>` of three; from an empty Swift set; from an
  `NSSet` (whether the result is `===` to the source; `isEqual(_:)` with it); from an
  `NSMutableSet`, then the source gets another member (the count of the new set); from an
  `NSCountedSet` holding `a` twice (`count`). Whether `NSSet(set:)` `isKind(of:
  NSMutableSet.self)`; whether `NSMutableSet(set:)` does.
- C7. `init(set:copyItems:)` on a set of two instances of the probe's copying class. With
  `true`: the number of `copy(with:)` calls on each; whether the member of the new set is `===`
  to the original (a class whose copy is a new instance) and when `copy(with:)` answers `self`.
  With `false`: the number of calls (0, or not) and `===`. With `true` on a set holding an
  `NSMutableString`: whether the member of the new set `isKind(of: NSMutableString.self)`, and
  its text after the original string is appended to. With `true` on a set holding an
  `NSMutableArray` that holds an `NSMutableString`: `isKind(of: NSMutableArray.self)` of the
  first level and `isKind(of: NSMutableString.self)` of the second (D12).
- C8. `init(objects:)` with no argument, with three distinct strings, with `1, "a", 2.5, true`
  (the count; for each member whether it `is NSNumber` or `is NSString`).
- C9. `NSMutableSet(capacity:)` with 0, 1 and 1000: `count` (0); then 5 members added to the set
  of capacity 1: `count`. `NSCountedSet(capacity:)` with 0 and 1000: `count`. With -1, each
  class in its own probe: the count, or the call ends the process. May end the process (for
  `NSMutableDictionary(capacity: -1)` the oracle's process ended,
  `docs/spec/Foundation/NSDictionary.md`; that is not a fact about sets).
- C10. Whether two empty immutable sets are one object: `NSSet() === NSSet()`;
  `NSSet() === NSSet(array: [])`; and that two `NSMutableSet()` are not (`===`, a `Bool` each).
- C11. `NSCountedSet(array:)` with `a, b, a, a`: `count` (2: the distinct objects, D17),
  `count(for: "a")` (3 if each occurrence raises the counter, 1 if the array is treated as
  `NSSet(array:)` treats it), `count(for: "b")`. With an empty array. `NSCountedSet(set:)` with
  a Swift set of two: `count`, `count(for:)` of each (1). `NSCountedSet(set:)` given another
  counted set that holds `a` three times, passed as `as! Set<AnyHashable>`: `count(for: "a")`
  (3, or 1).
- C12. `NSSet(array:)` of the integers 0 to 9999 as `NSNumber`s: `count`; of 10000 copies of one
  string: `count`.
- C13. A value of a Swift struct of the probe (`Hashable`, not a class, not bridged) as a
  member: `NSSet(array: [P(1), P(1), P(2)])`: `count` (2 when the boxes compare by the struct's
  `==`, 3 when by identity); whether `anyObject() as? P` gives a struct back. The same with a
  struct that is not `Hashable`: `count` for two values with equal fields.

### L: membership

- L1. `contains(_:)` and `member(_:)` on a set of the strings `a`, `b`, `c`: with `b` (present),
  with `z` (absent), with the empty string, on an empty set. `contains` a `Bool`, `member` as
  "is nil" and the text.
- L2. Which object `member(_:)` answers: the set holds an `NSMutableString` of `a`; asked with
  another `NSMutableString` of `a`: whether the result is `===` to the member held, and whether
  it is `===` to the argument (two `Bool`s; D21 says the first).
- L3. Membership across classes, `contains` on a set of one member, a `Bool` each: the member
  `NSNumber(value: 1)` asked with `NSNumber(value: 1.0)`, `NSNumber(value: true)`,
  `NSNumber(value: Int8(1))`, the Swift `1`, the Swift `1.0`, the Swift `true`, the string `"1"`;
  the member `NSString` `a` asked with the Swift `"a"`, an `NSMutableString` of `a`, `"A"`; the
  member `"\u{e9}"` asked with `"e\u{301}"`; the member `NSNull()` asked with `NSNull()`; the
  member `NSNumber(value: Double.nan)` asked with the same object and with another `NSNumber`
  of NaN.
- L4. Who is asked. A set of one instance of the probe's class (integer 1), asked `contains`
  with another instance of the same integer: the counts of `hash` and of `isEqual(_:)` calls on
  the member and on the argument after the one call (four integers; they tell whether the
  argument or the member receives `isEqual(_:)`, and whether the member's hash is read again or
  was kept from insertion). Asked with an instance of another integer whose `hash` is made the
  same: `contains` (`false`), and the same four counts. Asked with the very object that is the
  member: the counts (whether identity is tried before `isEqual(_:)`).
- L5. Two instances of the probe's class with the same `hash` and `isEqual(_:)` answering
  `false`: both added: `count` (2). Two instances with equal integers added: `count` (1).
- L6. `anyObject()`: on a set of one member, `===` to it; on a set of the numbers 1 to 8,
  whether the object is a member (`contains`), whether two calls answer the same object
  (`===`), whether it is `===` to `allObjects[0]` and to the first object of
  `objectEnumerator()`; after that object is removed from a mutable set, whether the next
  answer is another member.
- L7. `count(for:)` of a counted set: for an object never added (0, or not); for a member added
  once, three times; asked with an equal object that is not identical; asked with
  `NSNumber(value: 1.0)` when `NSNumber(value: 1)` was added twice (L3 decides whether they are
  one member; here the counter).
- L8. `contains` and `member` on a counted set holding `a` three times: `true`, and one object.
  `allObjects.count` of that set (1 when each object appears once, 3 when repeated).

### A: the members and their order

- A1. For a set of the numbers 1 to 8 made with `init(array:)`: whether the order of
  `allObjects` equals the order of `objectEnumerator()`, of `for`-`in`, of
  `enumerateObjects(_:)`, of `objectEnumerator().allObjects`, and of a second read of
  `allObjects` (a `Bool` each, computed in the probe). The same for a set of the strings `a` to
  `h`, and for an `NSMutableSet` and an `NSCountedSet` of the same members.
- A2. The order itself, recorded as it comes: `allObjects` of the set of the `NSNumber`s 1 to 8
  made from the array in ascending order, and from the array in descending order (whether the
  two orders are equal, a `Bool`, and each order); of the strings `a` to `h`; of a mutable set
  to which the numbers were added one by one; of that set after 3 is removed and added again.
  An order that varies between runs is quarantined (PROMPT.md §7.2).
- A3. `allObjects` is a copy taken at the call: an `NSMutableSet` of three, its `allObjects`
  kept, then a member added and one removed: the kept array's count (3). `allObjects` of an
  empty set: the count (0 by D18).

### E: enumerating

- E1. `enumerateObjects(_:)` on a set of the numbers 1 to 5: the number of calls and the sorted
  members passed. On an empty set: the number of calls (0). On a counted set holding `a` three
  times and `b` once: the number of calls (2, or 4).
- E2. The stop flag: set to `true` in the first call, on a set of five: the number of calls (1).
  Set in the third call: the number of calls (3). For `enumerateObjects(options: [], using:)`
  the same.
- E3. The options. `enumerateObjects(options: .reverse, using:)` on the set of A1: the number of
  calls, the sorted members, and whether the order is the reverse of the order of
  `enumerateObjects(_:)`, the same as it, or neither (two `Bool`s). With `.concurrent`: the
  number of calls and the sorted members, collected under a lock. With `[.concurrent,
  .reverse]`: the same two. With `.concurrent` and the stop flag set in every call: whether the
  number of calls is at least 1 and at most 5 (a `Bool`; the number itself is not recorded).
- E4. `objectEnumerator()` on a set of three: the number of non-`nil` answers of `nextObject()`
  (3); the answer after that, twice ("is nil"); `allObjects.count` of a new enumerator (3);
  `allObjects.count` after one `nextObject()` (2), then `nextObject()` ("is nil"). On an empty
  set: the first `nextObject()` ("is nil"). On a counted set holding `a` three times: the
  number of answers (1 by D23).
- E5. An enumerator outlives the variable of its set (D23): the enumerator made inside a scope
  whose set is not referenced afterwards; the number of answers outside the scope.
- E6. `for`-`in` and `makeIterator()`: the number of elements of a set of three and of an empty
  set; two iterators of one set advanced in turn (each gives 3). `NSFastEnumerationIterator(s)`
  made directly: the number of elements. On a counted set holding `a` three times: the number
  of elements (1, or 3).
- E7. `underestimatedCount` of an empty set, of a set of three, of a mutable set of three, of a
  counted set holding `a` three times and `b` once (each an integer: 0, the count, or something
  else).
- E8. `objects(passingTest:)` on the numbers 1 to 6 with a test for even numbers: the count and
  sorted members; with a test that answers `false` always (count 0); `true` always (count 6); on
  an empty set (the number of calls of the block, 0). With the stop flag set in the first call
  and the block answering `true`: the result's count (1 when the object of the stopping call is
  kept, 0 when dropped) and the number of calls. For `objects(options:passingTest:)` with `[]`,
  `.reverse` and `.concurrent`: the count and sorted members.
- E9. `objects(passingTest:)` on a counted set holding `a` three times with a test answering
  `true`: the number of calls and the result's count.

### Q: equality, hash, copying

- Q1. `isEqual(to:)` of the set `{"a", "b"}` with the Swift sets `["a", "b"]`, `["b", "a"]`,
  `["a"]`, `["a", "b", "c"]`, `["a", "B"]`, `[]`; of an empty set with `[]`; of
  `{NSNumber(value: 1)}` with `[1]`, `[1.0]`, `[true]`, `["1"]` as `Set<AnyHashable>`. Each a
  `Bool`.
- Q2. `isEqual(_:)` and `==` of an `NSSet` with: an `NSMutableSet` of the same members; an
  `NSArray` of the same members; `nil` (`isEqual(nil)`); itself; a set whose members are equal
  `NSMutableString`s where the receiver has `NSString`s. Each a `Bool`.
- Q3. Counted sets and equality: a counted set holding `a` once and `b` once against the
  `NSSet` `{a, b}`, in both directions of `isEqual(_:)`; a counted set holding `a` twice against
  the `NSSet` `{a}`, in both directions; two counted sets holding `a` once and twice; two
  holding `a` twice each. Each a `Bool` (they tell whether equality reads the counters).
- Q4. Hashes, each a `Bool`: whether `hash` of two equal sets (one immutable, one mutable) is
  equal; whether `hash` of `{a}` equals `hash` of `{b}` (same count, other member); whether
  `hash` of the empty set equals that of `{a}`; whether `hash` of a mutable set changes when it
  gets a second member; whether `hash` of a counted set holding `a` twice equals that of the
  `NSSet` `{a}`.
- Q5. `copy()` of an `NSSet` made with `init(array:)`: whether it is `===` to the original.
  `copy()` of an `NSMutableSet`: whether it is `===`, whether it `isKind(of:
  NSMutableSet.self)`, its count after the original gets another member, whether its member is
  `===` to the original's (an `NSMutableString` member).
- Q6. `mutableCopy()` of an `NSSet` and of an `NSMutableSet`: whether it is `===`, whether it
  `isKind(of: NSMutableSet.self)`, the original's count after the copy gets another member.
- Q7. `copy()` and `mutableCopy()` of a counted set holding `a` three times: whether each
  `isKind(of: NSCountedSet.self)`, `isKind(of: NSMutableSet.self)`; `count`; where it is a
  counted set, `count(for: "a")` (3, or 1); the copy's counter after the original gets `a` once
  more.
- Q8. `isSubset(of:)`, a `Bool` each: `{a}` of `["a", "b"]`; `{a, b}` of `["a", "b"]`; `{a, c}`
  of `["a", "b"]`; the empty set of `["a"]` and of `[]`; `{a}` of `[]`;
  `{NSNumber(value: 1)}` of `[1.0]` as `Set<AnyHashable>`; a counted set holding `a` three
  times of `["a"]`.
- Q9. `intersects(_:)`, a `Bool` each: `{a, b}` with `["b", "c"]`; with `["c"]`; with `[]`; the
  empty set with `["a"]` and with `[]`; a set with its own members; a counted set holding `a`
  twice with `["a"]`.
- Q10. Sets in Swift's hashed collections: a Swift `Set<NSSet>` of two equal `NSSet`s that are
  not one object: its count (1 when `Hashable` follows `isEqual(_:)` and `hash`); an
  `NSDictionary` with an `NSSet` key looked up with an equal `NSSet` that is another object
  (found or not).

### W: deriving new sets

- W1. `adding(_:)` on `{a, b}`: with `c` (the result's count 3, sorted members; the receiver's
  count still 2); with `a` (count 2); on an empty set (count 1); with `NSNull()` (count, and
  whether the result contains `AnyHashable(NSNull())`).
- W2. `addingObjects(from:)` with a Swift set: disjoint, overlapping, empty, equal to the
  receiver; on an empty receiver. With an array: `["c", "c", "a"]` (count 3), an empty array.
  Each the count and sorted members.
- W3. On an `NSMutableSet` receiver: the result is a value apart: after `adding(_:)` the
  receiver gets another member; the result's count (unchanged). On a counted set holding `a`
  three times: `adding("a")` (count 1) and `adding("b")` (count 2).
- W4. `adding(_:)` with a member the probe can tell apart: the receiver holds the `NSNumber` 1,
  the argument is `NSNumber(value: 1.0)`: the result's count (C4 decides 1 or 2) and, when 1,
  whether the one element `as? Int` and `as? Double` succeed.

### T: text

- T1. `description` of a set of one member, as text and as code units, for each member: the
  strings `a`, `a b`, the empty string, `1`, `a-b`, `a"b`, `\u{e9}`, a string with a line break;
  the numbers 1, 2.5, `true`, -0.0; `NSNull()`; an instance of the probe's class with
  `description` overridden to a fixed text. Of an empty set. They tell the brackets, the
  indentation, when a string is quoted and how it is escaped.
- T2. Which characters make a string member quoted, and how each is written: one text per point
  of a domain that no stated rule generates, so the domain is recorded whole. A set of one
  one-character string, for every code unit from U+0000 to U+007F (128 cases), and for U+0080,
  U+00A0, U+00FF, U+0100, U+2028, U+FFFD and one character outside the basic plane (U+1F600):
  the description as code units. An implementation holds these answers as recorded, never a
  rule guessed from a sample of them.
- T3. `description` of a set of two or more members: for the set of A2's strings, whether the
  members appear in the order of `allObjects` (a `Bool` computed from the positions of each
  member's text) and the separator between two members (the code units between the first two
  members' texts).
- T4. Nested collections, each as the one member of a set: a set of one string; an empty set;
  an array of two strings; a dictionary of one entry; a set holding a set holding a string (the
  indentation of each level, as code units).
- T5. `description(withLocale:)`: with `nil`, whether the text equals `description` (a `Bool`)
  for a set of one string and for the nested set of T4; with `Locale(identifier: "de_DE")` and
  `Locale(identifier: "en_US_POSIX")` on a set of the one number 1234.5 (the texts; whether the
  locale changes the separators); with the dictionary `["NSDecimalSeparator": ","]` as the
  locale on the same set; with a member of the probe's class that implements
  `description(withLocale:)` as an `@objc` method answering one fixed text while `description`
  answers another (which of the two texts appears, D33).
- T6. The mutable classes: whether `description` of an `NSMutableSet` of one string equals that
  of the `NSSet` of the same string (a `Bool`, and the text). `description` of a counted set
  holding `a` once, and holding `a` three times (the text as code units: whether and how the
  counter is shown), and of an empty counted set.
- T7. Swift's own renderings of a set of one string: `String(describing:)`, `"\(s)"`,
  `debugDescription`, `String(reflecting:)`: whether each equals `description` (a `Bool` each)
  and the text where it does not.
- T8. `customMirror` of a set of two strings, of an empty set, of a mutable set: `displayStyle`
  recorded as a string made in the probe (`set`, `class`, `collection`, `nil` or another name),
  the number of children, and the sorted children's values converted with `as? String` (D34).

### V: the key-value members

- V1. `value(forKey: "k")` on a set of three `NSDictionary` members with `k` → 1, 2, 1: whether
  the result `is NSSet`, whether it `isKind(of: NSMutableSet.self)`, its count (2) and sorted
  members. With one member lacking `k`: the count (D30: the member adds nothing) and whether
  any member of the result `is NSNull`. With every member lacking `k`: whether the result `is
  NSSet` and its count (0).
- V2. `value(forKey:)` on an empty set: whether the result `is NSSet` and its count. On a set of
  the strings `a`, `bb`, `cc` with the key `length`: the sorted numbers (1, 2). On a counted set
  of dictionaries holding one dictionary twice: the result's count and whether it `isKind(of:
  NSCountedSet.self)`.
- V3. `value(forKey:)` with keys that the set itself could answer instead of its members:
  `"count"` on a set of two dictionaries without that key (an empty set by D30, or the number
  2); `"@count"` on the same set (a number, a set, or the call ends the process; may end the
  process, alone in its probe).
- V4. `setValue(_:forKey:)` on a set of two `NSMutableDictionary` members: after `setValue(7,
  forKey: "k")`, the value of `k` in each (7); after `setValue(nil, forKey: "k")`, whether each
  lacks `k`. On an empty set: nothing to record but that the call returns (a `Bool` recorded
  after it).
- V5. `value(forKey:)` with a key no member answers, on a set of one `NSNumber` (key `"zzz"`):
  the result, or the call ends the process. May end the process, alone in its probe.
  `setValue(_:forKey:)` on a set of one `NSString`: the same.

### M: changing a mutable set

- M1. `add(_:)`: an absent object (count +1), a present one (count unchanged), `NSNull()`, the
  same object twice. With an equal object that is not identical (two `NSMutableString`s of
  `a`): the count (1) and which object the set holds afterwards (`member` `===` first, `===`
  second).
- M2. `add(_:)` on a counted set: `a` three times: `count` (1), `count(for: "a")` (3 by D39).
  With equal objects that are not identical added in turn: which object `member(_:)` answers
  (the first added, or the last) and the counter (2).
- M3. `remove(_:)` on an `NSMutableSet`: a present object (count -1, `contains` `false`); an
  absent object (count unchanged, or the call ends the process; may end the process, alone in
  its probe); on an empty set (the same); with an equal object that is not identical (removed,
  by D2); with `NSNumber(value: 1.0)` when `NSNumber(value: 1)` is the member (L3).
- M4. `remove(_:)` on a counted set holding `a` three times: after one call `count(for:)` (2)
  and `contains` (`true`); after three calls `count(for:)` (0), `contains` (`false`), `count`
  (0); after a fourth call the same three values (D40: nothing happens). `remove` of an object
  never added: `count` unchanged.
- M5. `removeAllObjects()`: on a set of three (count 0), on an empty set, on a counted set
  holding `a` three times (`count` 0, `count(for: "a")` 0); then `add("a")` on the counted set:
  `count(for: "a")` (1: the old counter is gone).
- M6. `addObjects(from:)`: `["c", "c", "a"]` to `{a, b}` (count 3); an empty array; to an empty
  set. On a counted set holding `a` once: `["a", "a", "b"]`: `count(for: "a")` (3 when each
  occurrence counts, 2 or 1 otherwise) and `count(for: "b")`.
- M7. `union(_:)`: disjoint, overlapping, empty, equal to the receiver, with the receiver's own
  contents (`m.union(m as! Set<AnyHashable>)`): the count and sorted members. On a counted set
  holding `a` twice: `union(["a", "b"])`: `count(for: "a")` (3 by D41, 2 when present members
  are skipped as D38 says) and `count(for: "b")`. With the argument made from another counted
  set holding `a` three times (`as! Set<AnyHashable>`): `count(for: "a")` (5, 3, or 2).
- M8. `minus(_:)`: overlapping, disjoint, empty, equal to the receiver (count 0). On a counted
  set holding `a` three times: `minus(["a"])`: `count(for: "a")` (2 by D41, 0 when the object
  is taken out whole) and `contains`. `intersect(_:)`: overlapping, disjoint (count 0), empty
  (count 0), equal to the receiver. On a counted set holding `a` three times and `b` once:
  `intersect(["a"])`: `count(for: "a")` (1 by D41 when the Swift set counts as one instance, 3
  when the counter is kept), `count(for: "b")` (0), `count`.
- M9. `setSet(_:)`: on `{a, b}` with `["c"]` (the members), with `[]` (count 0), with the
  receiver's own contents. On a counted set holding `a` three times: `setSet(["a", "b"])`:
  `count(for: "a")` (1 by D38, 3 or 4 when counters survive).
- M10. A copy taken before a change does not follow it: `copy()` of an `NSMutableSet`, an
  `allObjects` array and a Swift `Set` cast from it (`as! Set<String>`), all taken before
  `add(_:)` and `removeAllObjects()`: the count of each afterwards.
- M11. An immutable set is not a mutable one: `NSSet(array:) as? NSMutableSet` ("is nil");
  `NSSet(array:).isKind(of: NSMutableSet.self)`; `NSMutableSet().isKind(of: NSSet.self)`;
  `NSCountedSet().isKind(of: NSMutableSet.self)` when K6 builds, else with
  `NSCountedSet(capacity: 0)`.
- M12. A member changed while inside a set, in the one way that keeps the case bounded: an
  instance of the probe's class whose integer, and so whose `hash`, is changed after insertion
  into a set of one member. `count` (1); `contains` asked with the changed object itself, with
  a new instance of the old integer, and with a new instance of the new integer (three
  `Bool`s). D2 forbids the change; the answers tell whether the set keeps the hash it read at
  insertion. A result that varies between the oracle's runs is quarantined.

### B: bridging

- B1. `["a", "b"] as NSSet` (from `Set<String>`): the count; whether `anyObject()` `is
  NSString`; `contains("a")`; whether it `isKind(of: NSMutableSet.self)`.
- B2. An `NSSet` of `NSString` members cast with `as? Set<String>` (succeeds; the sorted
  members), `as? Set<Int>` ("is nil"), `as? Set<AnyHashable>` (the count), `as? Set<NSString>`
  (the count), `as? Set<NSObject>` (the count). An `NSSet` of a string and a number cast `as?
  Set<String>` ("is nil" by D45) and `as? Set<AnyHashable>` (the count).
- B3. An `NSSet` of `NSNumber(value: 1.5)` cast `as? Set<Int>` and `as? Set<Double>`; one of
  `NSNumber(value: true)` cast `as? Set<Bool>` and `as? Set<Int>`; one of `NSNumber(value: 1)`
  cast `as? Set<Bool>`, `as? Set<Double>`, `as? Set<Int8>`: "is nil" for each, and the value
  where not.
- B4. An `NSMutableSet` cast `as! Set<String>`, then the mutable set changed (a member added,
  one removed): the Swift set's count and sorted members (unchanged by D44).
- B5. `Set<String>` bridged to `NSSet` and back with `as! Set<String>`: equal to the original
  (`==`, a `Bool`). An immutable `NSSet` cast to `Set<NSString>` and back to `NSSet`: whether
  the result is `===` to the first (D44, D45: the copy is the same object and is wrapped).
- B6. `Set<AnyHashable>` with the elements `1` and `"1"` bridged: the count (2). A
  `Set<AnyHashable>` built from `AnyHashable(1)` and `AnyHashable(1.0)`: its count in Swift,
  and the count of the `NSSet` it bridges to.
- B7. An `NSSet` holding `NSNumber(value: 1)` cast `as! Set<AnyHashable>`: `contains` with
  `AnyHashable(1)`, `AnyHashable(1.0)`, `AnyHashable(true)`, `AnyHashable(Int8(1))`,
  `AnyHashable("1")`: a `Bool` each.
- B8. Strings that differ as `NSString` and not as `String` (D45): an `NSSet` made with
  `init(array:)` from the `NSString`s `"\u{e9}"` and `"e\u{301}"`: its count (C4); cast `as!
  Set<String>`: the count (1 by D45 when the `NSSet` holds 2); cast `as? Set<String>`: "is
  nil" and the count; cast `as! Set<NSString>`: the count.
- B9. A Swift set `Set<P>` where `P` is a `Hashable` struct of the probe (not a class, not
  bridged) cast `as NSSet`: the count; whether `anyObject() as? P` gives the struct back;
  `contains(P(1))`; `member(P(1)) as? P` and its stored integer; back with `as? Set<P>`: the
  count.
- B10. A Swift set bridged to `NSSet` and an `NSSet` of the same members made with
  `init(array:)`: `isEqual(_:)` in both directions; whether their hashes are equal;
  `isEqual(to:)` of the second with the Swift set. Each a `Bool`.
- B11. `AnyHashable` of sets (D45): whether `AnyHashable(NSSet(array: ["a"]))` is `==` to
  `AnyHashable(Set<AnyHashable>(["a"]))` and to `AnyHashable(Set<String>(["a"]))`;
  whether `AnyHashable(nsset).base is NSSet` and `is Set<AnyHashable>`. Each a `Bool`.
- B12. `copy()` of a set bridged from a Swift set: whether `===`, and its count. `mutableCopy()`
  of it: `isKind(of: NSMutableSet.self)` and the count after a member is added.
- B13. A counted set holding `a` three times cast `as! Set<String>`: the count (1). A Swift set
  cast `as NSSet as? NSCountedSet`: "is nil".

### R: archiving

- R1. `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding: true)` of an `NSSet`
  of the strings `a`, `b` and the number 1, and `NSKeyedUnarchiver.unarchivedObject(ofClasses:
  [NSSet.self, NSString.self, NSNumber.self], from:)`: whether the round trip `isEqual(_:)` the
  original; whether the result `isKind(of: NSMutableSet.self)`. Of an empty set: the count.
- R2. The same for an `NSMutableSet` source, unarchived with `NSSet.self` among the classes and
  with `NSMutableSet.self` among them: for each, "is nil", and whether the result `isKind(of:
  NSMutableSet.self)`.
- R3. A counted set holding `a` three times and `b` once, unarchived with `NSCountedSet.self`
  among the classes: `isKind(of: NSCountedSet.self)`, `count`, `count(for: "a")` (3, or 1),
  `count(for: "b")`. Unarchived with only `NSSet.self`, `NSString.self`: "is nil", or the class
  and count of what comes back; the error's domain and code when the throwing form throws.
- R4. Unarchiving R1's archive with `ofClasses: [NSSet.self, NSString.self]` (numbers not
  allowed): whether it throws, and the error's domain and code.
- R5. `init(coder:)` reached through `unarchivedObject(ofClass: NSSet.self, from:)` of the
  archive of a set of two strings: the count and sorted members.
- R6. `NSNull`: `archivedData(withRootObject: NSNull(), requiringSecureCoding: true)` and
  `unarchivedObject(ofClass: NSNull.self, from:)`: "is nil"; whether the result is `===` to
  `NSNull()` (D46). An `NSSet` holding `NSNull()` and a string, round trip with `NSNull.self`
  among the classes: the count and whether it `contains(NSNull())`.

The secure archives succeed in all these cases.

- `r1_round_trip_mixed` gives an equal immutable set and `r1_round_trip_empty`
  gives count zero. Both `r2_mutable_source_allow_nsmutableset` and
  `r2_mutable_source_allow_nsset` give mutable sets of count two.
- `r3_counted_allowed` gives a counted set of two members with counters 3 and 1.
  `r3_counted_only_nsset` also returns a counted set of two members.
- `r4_numbers_not_allowed` returns a nonnil result without throwing.
  `r5_unarchive_of_class` returns two members, `a` and `b`.
- `r6_null_round_trip` returns the identical singleton. `r6_set_with_null` returns
  a set of count two containing null. See [NSCoding](NSCoding.md) under
  “Not probed” for the choice of archive fields.

### Z: NSNull

- Z1. `NSNull() === NSNull()` (one object by D46, or two); the same for two objects kept in
  constants made at different points of the probe; `NSNull().isKind(of: NSNull.self)`;
  `NSNull() is NSObject`.
- Z2. `isEqual(_:)` of `NSNull()` with `NSNull()`, with `nil`, with `NSNumber(value: 0)`, with
  `NSNumber(value: false)`, with the empty string, with an empty `NSArray`; `NSNull() ==
  NSNull()`. Each a `Bool` (D47 gives the ones with `nil` and `false`).
- Z3. Whether `hash` of two `NSNull()` is equal; whether `NSNull().hashValue` of two is equal;
  the count of a Swift `Set<NSNull>` of two; `AnyHashable(NSNull()) == AnyHashable(NSNull())`.
  Each a `Bool` or a count.
- Z4. `copy()` of `NSNull()`: whether it `is NSNull` and whether it is `===` to `NSNull()`.
  `copy(with: nil)` the same.
- Z5. `description`, `debugDescription`, `String(describing:)`, `"\(NSNull())"` and
  `String(reflecting:)` of `NSNull()`: each text as code units (D48 gives `<null>` for the
  element of an array in the guide's sample); `description` of an `NSArray` and of an `NSSet`
  whose one member is `NSNull()`, as code units.
- Z6. As a member and as a value: an `NSSet` made from an array of three `NSNull()`: `count`
  (1); an `NSArray` of two: `count` (2) and whether its two elements are `===`; an
  `NSDictionary` whose value is `NSNull()`: whether the value read back `is NSNull` and is
  `===` to `NSNull()`; `index(of: NSNull())` in an `NSArray` holding a string and `NSNull()`.
- Z7. Through Swift's casts: `(NSNull() as Any) is NSNull`; `NSNull() as Any as? Int` and `as?
  String` ("is nil"); an `Optional<Int>.none` placed in an `[Any]` and bridged with `as
  NSArray`: whether the element `is NSNull` and is `===` to `NSNull()`.
- Z8. `JSONSerialization.jsonObject(with:)` of the text `[null]`: whether the element `is
  NSNull` and is `===` to `NSNull()`; `JSONSerialization.data(withJSONObject: [NSNull()])` as a
  string. The two `JSONSerialization` methods are tools here ("Not in this area"): no symbol of
  this area, so neither has an entry of this area.
- Z9. `NSNull().value(forKey: "x")`: an answer, or the call ends the process. May end the
  process, alone in its probe. `NSNull().value(forKey: "description")`, a key that names an
  accessor of the receiver: the accessor's text (D48 gives `<null>`) or the null object, told
  apart by `is NSNull` and `as? String` (`z9_null_value_forkey_description`). The entry point
  `value(forUndefinedKey: "missing")` of `NSNull()` called directly: the null object, `nil`, or
  the process ends, since the default of `NSObject` raises (`docs/spec/Foundation/KVC.md`, U1):
  the call ended the process ("Ended the process"). The same key through `value(forKey:)`, one
  step short of that call (`z9_null_value_forkey_missing`).

### X: together

- X1. Sets and arrays: `NSSet(array: a as! [Any])` of an `NSArray` with repeats (the count);
  `NSArray(array: s.allObjects)` sorted with `sortedArray(using: #selector(NSString.compare(_:)))`
  (the texts); `NSMutableArray` to which `s.allObjects` is added (the count).
- X2. A set of sets: an `NSSet` made from an array holding an `NSSet` `{a}` and an
  `NSMutableSet` `{a}`: its count (1 by Q2 when they are equal with equal hashes).
- X3. Counting words: a counted set made by `add(_:)` of each word of `the cat and the hat and
  the bat` split at spaces: `count` (5) and `count(for:)` of `the`, `and`, `cat`, `dog`.
- X4. A set as the value of a dictionary and inside an array, compared with `isEqual(_:)` to
  the same structure holding an equal mutable set: a `Bool` each.
- X5. `NSSet(array: d.allKeys)` of an `NSDictionary` of three string keys, `isSubset(of:)` a
  Swift set of four strings that includes them, and `intersects(_:)` a disjoint one: a `Bool`
  each.

## What the first run answered

The answers of each item of "Unspecified" as the goldens of the oracle's first run record them
(`nashi-probe-author.md` R59, `nashi-implementer.md` R63, `nashi-spec-author.md` R70). Each is named
by the prefix of its public probes (`c4_` is every public probe whose name begins so); the golden of
each named probe holds the values, and where this summary and a golden differ, the golden decides.
One run is one observation: an order or a count that a later run of the oracle answers otherwise is
quarantined under PROMPT.md §7.2, not re-read here.

- K1 (`k1_`): `NSNull()` builds and `is NSNull`.
- K2 (`k2_`): all five literals build. `["a", "b"]` has 2 members, `[1, "a", 2.5]` 3, `[]` 0;
  the mutable literal is an `NSMutableSet` of 1; the counted literal `["a", "a"]` is an
  `NSCountedSet` with `count` 1 and `count(for: "a")` 2.
- K3 (`k3_sendable_nsnull`, "What the oracle's build refused"): `NSNull` passes where `Sendable`
  is required; `NSSet`, `NSMutableSet` and `NSCountedSet` are refused.
- K4 (`k4_`): the call with a pointer and the call with `nil` and count 0 build on all three
  classes; each result is of the class named, with 3 and 0 members. Which declaration was
  chosen is not observable from the goldens.
- K5 (`k5_`): a set literal, a `Set<String>` variable, an `NSSet` variable and an
  `NSMutableSet` variable all build with `init(set:)` of the three classes; each result is of
  the class named.
- K6 (`k6_`): all eight build and give the class named. `NSCountedSet()` 0 members,
  `(object:)` 1, `(objects: "a", "a")` 1 with `count(for: "a")` 2, `(set:copyItems:)` 2;
  `NSMutableSet(array:)` 2, `(object:)` 1, `(objects:)` 2, `(set:copyItems:)` 2.
- K7 (`k7_`): `for`-`in` over the set and over `objectEnumerator()`, `map`, `filter` and
  `Array(s)` build; each gives 3 elements for a set of three.
- K8 (`k8_`): `contains("a")` and `contains(where:)` build without ambiguity; both `true`.
- K9 (`k9_`): the four results bind to their documented types without a cast.
- K10 (`k10_`): the four members build with literals and give the expected members; an `NSSet`
  variable builds only with `as!` ("What the oracle's build refused").
- K11 (`k11_`): both build; both answer `true`.
- C1 (`c1_`): `count` 0, `allObjects.count` 0, `anyObject()` `nil`, for both classes.
- C2 (`c2_`): one member each; the string reads back as `a`, the null object `is NSNull`, and
  `anyObject()` is `===` to the `NSArray` and to the `NSMutableString` passed.
- C3 (`c3_`): one member, and the set holds the first of the two equal objects, for
  `init(array:)`, `init(objects:)`, the literal and `init(objects:count:)`, with strings and with
  instances of the probe's class.
- C4 (`c4_`): one member for `1` and `1.0`, `1` and `true`, `0.0` and `-0.0`, two NaN, an
  `NSString` and an `NSMutableString`, two `NSNull()`, two empty arrays, an array and a mutable
  array, a set and a mutable set; two members for the number `1` and the string `"1"`, for
  `"\u{e9}"` and `"e\u{301}"`, and for `"a"` and `"A"`.
- C5 (`c5_`): counts 3, 2, 1 and 0 hold the first that many strings of the buffer; the `nil`
  pointer gives 0; the same object three times gives 1.
- C6 (`c6_`): 3 from a Swift set of three, 0 from an empty one. From an `NSSet` the result is
  another object and `isEqual(_:)` to it. From an `NSMutableSet` the result keeps 2 members after
  the source gets a third; from a counted set holding `a` twice, 1 member. `NSSet(set:)` is not
  an `NSMutableSet`; `NSMutableSet(set:)` is.
- C7 (`c7_`): with `true`, each of two members gets one `copy(with:)` and the set holds the
  copies; a member whose copy is `self` gets one call and is held itself. With `false`, no call
  and the originals. With `true` an `NSMutableString` member becomes an object that is not an
  `NSMutableString`, whose text stays `a` after the original is appended to. In the two-level
  case the first level is not an `NSMutableArray`, and the object read at the second level is
  neither an `NSMutableString` nor the original string (see D12).
- C8 (`c8_`): no argument 0; three strings 3; `1, "a", 2.5, true` gives 3 members, two numbers
  and one string (`true` and `1` are one member).
- C9 (`c9_`): capacities 0, 1 and 1000 give 0 members; the set of capacity 1 holds the 5 added;
  -1 ended the process for both classes ("Ended the process").
- C10 (`c10_`): `NSSet() === NSSet()` and `NSSet() === NSSet(array: [])` are `true`; two
  `NSMutableSet()` are two objects.
- C11 (`c11_`): `a, b, a, a` gives `count` 2, `count(for: "a")` 3, `count(for: "b")` 1; the empty
  array 0; a Swift set of two gives 2 with counters 1. A counted set holding `a` three times
  passed `as! Set<AnyHashable>` gives `count(for: "a")` 1.
- C12 (`c12_`): 10000 for the numbers 0 to 9999, 1 for 10000 copies of one string.
- C13 (`c13_`): `P(1), P(1), P(2)` of a `Hashable` struct gives 2, and `anyObject() as? P` gives
  a struct back; two equal values of a struct that is not `Hashable` give 2.
- L1 (`l1_`): `b` is found (`member` reads `b`); `z`, the empty string and any object on an empty
  set are not (`false`, `nil`).
- L2 (`l2_`): `member(_:)` answers the object held, not the argument.
- L3 (`l3_`): `true` for the member `NSNumber(value: 1)` asked with `1.0`, `true`, `Int8(1)`, the
  Swift `1`, `1.0` and `true`; for `a` asked with the Swift `"a"` and an `NSMutableString`; for
  `NSNull()`; for NaN asked with the same object and with another NaN. `false` for `"1"`, for
  `"A"`, and for `"e\u{301}"` against `"\u{e9}"`.
- L4 (`l4_`): with an equal instance, `true`; the argument receives one `isEqual(_:)` and the
  member none, and no `hash` call is counted on either. With an unequal instance of the same
  hash, `false`, with the same four counts. With the member itself, `true`, with no `hash` and
  no `isEqual(_:)` call.
- L5 (`l5_`): same hash and unequal gives 2; equal integers give 1.
- L6 (`l6_`): `anyObject()` is the one member of a set of one; on the numbers 1 to 8 it is a
  member, the same object on two calls, `allObjects[0]` and the first object of
  `objectEnumerator()`; after it is removed, the next answer is another member.
- L7 (`l7_`): never added 0; added once 1, three times 3; two equal `NSMutableString`s added and
  asked with a third give 2; `count(for: 1.0)` after `1` was added twice gives 2.
- L8 (`l8_`): `contains` `true` and `member` reads `a`; `allObjects.count` 1.
- A1 (`a1_`): every order agrees with `allObjects` (`true` for each of the five reads, for
  numbers, strings, a mutable and a counted set).
- A2 (`a2_`): the numbers 1 to 8 from the ascending and the descending array come out in one
  order, 5, 1, 6, 2, 7, 3, 8, 4; the mutable set filled one by one and the same set after 3 is
  removed and added again give that order too; the strings `a` to `h` come out g, c, h, d, e, a,
  f, b.
- A2 table size (`a2_size*`, `a2_added*_removed_to*`): the order of the numbers 1 to n, made with
  `init(array:)` and added one by one to a mutable set, for n = 3, 4, 7, 8, 12, 13, 20, 21, 33,
  34, 50 and 100, and of a set of 34, 21, 13 and 12 members after removals down to 5, 4, 3 and 7
  and of 34 down to 14; the goldens, not a rule fitted to them, are the answer for each count
  (the points where a table grows or shrinks are not stated by any page). The holdout set
  covers the same behavior at other counts.
- A3 (`a3_`): the kept array has 3 members (`a`, `b`, `c`); an empty set gives 0.
- E1 (`e1_`): 5 calls with 1 to 5; 0 on an empty set; 2 on the counted set (one per object).
- E2 (`e2_`): 1 and 3 calls, for both forms.
- E3 (`e3_`): `.reverse` gives 8 calls with every member in the same order as
  `enumerateObjects(_:)` (not the reverse), for numbers and strings; `.concurrent` and
  `[.concurrent, .reverse]` give 8 calls with every member; the stop flag in every concurrent
  call gives between 1 and 5 calls.
- E4 (`e4_`): 3 answers, then `nil` twice; a new enumerator's `allObjects` 3, after one
  `nextObject()` 2 and then `nil`; `nil` at once on an empty set; 1 answer on the counted set.
- E5 (`e5_`): 3 answers.
- E6 (`e6_`): 3 and 0 elements; two iterators 3 each; `NSFastEnumerationIterator(s)` 3; the
  counted set 1.
- E7 (`e7_`): 0, 3, 3, and 2 for the counted set (the distinct objects).
- E8 (`e8_`): the even test gives 2, 4, 6 (also with `[]`, `.reverse`, `.concurrent`); `false`
  always 0; `true` always 6; no call on an empty set; with the stop flag in the first call, 1
  call and the object of that call kept.
- E9 (`e9_`): 1 call and 1 member.
- Q1 (`q1_`): `true` for `["a", "b"]`, `["b", "a"]`, the two empty sets, and `{1}` with `[1]`
  and `[1.0]`; `false` for `["a"]`, `["a", "b", "c"]`, `["a", "B"]`, `[]`, and `{1}` with
  `[true]` and `["1"]`.
- Q2 (`q2_`): equal to a mutable set of the same members and to one of equal
  `NSMutableString`s, by `isEqual(_:)` and `==`; equal to itself; not equal to an `NSArray` of
  the same members or to `nil`.
- Q3 (`q3_`): a counted set holding `a` and `b` once each equals `{a, b}` both ways; one holding
  `a` twice does not equal `{a}` either way; counted sets holding `a` once and twice differ, and
  two holding it twice are equal. Equality reads the counters.
- Q4 (`q4_`): equal hashes for two equal sets, for `{a}` and `{b}`, and for the counted set and
  `{a}`; different hashes for the empty set and `{a}`; the hash of a mutable set changes with a
  second member.
- Q5 (`q5_`): `copy()` of an `NSSet` is the same object. `copy()` of an `NSMutableSet` is another
  object, not an `NSMutableSet`, keeps 1 member after the original grows, and holds the
  original's member itself.
- Q6 (`q6_`): `mutableCopy()` of either class is another object and an `NSMutableSet`; the
  original keeps 2 members when the copy gets a third.
- Q7 (`q7_`): `copy()` and `mutableCopy()` of the counted set are both `NSCountedSet`s (and
  `NSMutableSet`s) with `count` 1 and `count(for: "a")` 3, which stays 3 when the original gets
  `a` once more.
- Q8 (`q8_`): `true` for `{a}` and `{a, b}` of `["a", "b"]`, the empty set of `["a"]` and of
  `[]`, and `{1}` of `[1.0]`; `false` for `{a, c}`, for `{a}` of `[]`, and for the counted set
  holding `a` three times of `["a"]`.
- Q9 (`q9_`): `true` for `["b", "c"]`, the set's own members, and the counted set with `["a"]`;
  `false` for `["c"]`, `[]`, and the empty set with `["a"]` and with `[]`.
- Q10 (`q10_`): the Swift `Set<NSSet>` of two equal objects has 1 element; the dictionary finds
  its key with an equal set.
- W1 (`w1_`): `c` gives `a, b, c` and the receiver keeps 2; `a` gives 2; the empty receiver 1;
  `NSNull()` gives 3 members, the null object among them.
- W2 (`w2_`): disjoint 4, overlapping 3, empty 2, equal 2, on an empty receiver 2;
  `["c", "c", "a"]` 3; an empty array 2.
- W3 (`w3_`): the result of `adding("c")` keeps `a, b, c` after the receiver gets `d`; on the
  counted set `adding("a")` 1 member, `adding("b")` 2.
- W4 (`w4_`): 1 member; `as? Int` and `as? Double` of its `base` both give `nil`.
- T1 (`t1_`): a set of one member reads `{(`, a line break, four spaces, the member, a line
  break, `)}`; an empty set reads `{(`, a line break, `)}`. `a`, `1`, the numbers, the null object
  (`<null>`) and the probe's member appear bare; `a b`, the empty string, `a-b`, `a"b`, `\u{e9}`
  and the string with a line break appear in double quotes with the escapes the goldens record.
  `true` reads `1`, `-0.0` reads `-0`, 2.5 reads `2.5`.
- T2 (`t2_quoting_`): the tables of the four ASCII probes and `t2_quoting_beyond_ascii` are the
  answer, one per point; hold them as recorded.
  The nine `t2_control_` probes put U+0000 (start, middle, end, two places, alone twice) and one
  raw control unit (U+0001, U+001F, U+007F, U+001B beside a line break) inside strings of several
  units; the one-character tables do not settle those positions, so hold only what these goldens
  record and take no rule from the tables for longer strings. Their goldens record: the member is
  quoted and every U+0000 is left out wherever it stands (`ab` with NUL at the start, middle or
  end reads `"ab"`, `a`,NUL,`b`,NUL,`c` reads `"abc"`, two NULs alone read `""`:
  `t2_control_nul_start`, `_middle`, `_end`, `_two_places`, `_only_two`); U+0001, U+001F and
  U+007F stay as they are inside the quotation marks (`t2_control_raw_01_inside`, `_1f_end`,
  `_7f_start`); U+001B stays as it is while the line break beside it reads `\n`
  (`t2_control_raw_1b_with_escape`). The kept branch `item/Foundation_NSSetSources` reported
  these nine passing on its own build; on main, with the toolchain's `NSSet`, all `t2_control_`
  probes fail (`docs/known-gaps.md`).
  The twelve later `t2_control_` probes agree with the one-character tables at every unit and
  add no exception, as their goldens record: every U+0000 is left out, three NULs alone and NULs
  at the start or between letters as well (`t2_control_nul_three_alone` reads `""`,
  `_nul_adjacent_at_start` and `_nul_adjacent_before_text` read `"xy"`); a NUL removed beside a
  tab, a line feed or a quotation mark leaves `\t`, `\n` and `\"` (`_nul_beside_tab`,
  `_nul_beside_newline`, `_nul_beside_quote`); U+0001 stays raw beside a tab (`\t`), a quotation
  mark (`\"`) and a backslash (`\\`) (`_raw_01_beside_tab`, `_raw_01_beside_quote`,
  `_raw_01_beside_backslash`); U+001B and U+000D beside each other both stay raw
  (`_raw_1b_beside_cr`, as the table gives U+000D alone); beside U+00E9, which reads `\U00e9`, a
  NUL is left out and U+007F stays raw (`_nul_beside_nonascii`, `_raw_7f_beside_nonascii`).
- T3 (`t3_`): the members appear in the order of `allObjects`; the separator is a comma, a line
  break and four spaces.
- T4 (`t4_`): the goldens hold the code units of each nested case; each level adds its own
  indentation, as recorded.
- T5 (`t5_`): with `nil` the text equals `description` (string and nested set). `de_DE` gives
  `1.234,5`, the dictionary gives `1234,5` (`t5_locale_dictionary`: the dictionary's decimal
  separator in place of the point, no grouping), `en_US_POSIX` gives `1234.5`, equal to
  `description`. A member that answers `description(withLocale:)` is shown by that text.
- T6 (`t6_`): the mutable set reads as the immutable one; a counted set holding `a` once and
  three times reads the same, with no counter; an empty counted set reads as an empty set.
- T7 (`t7_`): all four renderings equal `description`.
- T8 (`t8_`): `displayStyle` is `set` in the three cases; 2 children (`a`, `b`), 0, 2.
- V1 (`v1_`): an `NSSet`, not an `NSMutableSet`, of 1 and 2; a member lacking the key adds
  nothing (2 members, no `NSNull`); all lacking gives an empty `NSSet`.
- V2 (`v2_`): an empty `NSSet` for an empty receiver; `length` gives 1 and 2; the counted set
  gives 1 member and the result is not an `NSCountedSet`.
- V3 (`v3_`): `"count"` gives an empty `NSSet` (D30); `"@count"` gives the number 2, not a set.
- V4 (`v4_`): 7 in each member; after `nil` each lacks the key; the call on an empty set returns.
- V5: both calls ended the process ("Ended the process"). The second run answered the five
  `v5_` probes that bound them: one step short, the set holds its one member (`count` 1, `a`;
  `count` 1 and `contains` the number); the same receiver with `intValue`, a key its member
  answers, gives an `NSSet` of 1 (`v5_value_forkey_number_answered`); on an empty set
  `value(forKey: "zzz")` gives an empty `NSSet` (`v5_value_forkey_unknown_empty`) and
  `setValue(7, forKey: "zzz")` returns (`v5_setvalue_unknown_empty`).
- M1 (`m1_`): 3 after an absent object, 2 after a present one, 2 with the null object among
  them, 1 after the same object twice; with an equal object the set keeps the first.
- M2 (`m2_`): `count` 1, `count(for: "a")` 3; with equal objects `member(_:)` answers the first
  added and the counter is 2.
- M3 (`m3_`): a present object leaves 1 and is gone; an absent object leaves 2 and an empty set
  stays 0, without ending the process; an equal object and `NSNumber(value: 1.0)` for the member
  `1` both remove it (0).
- M4 (`m4_`): after one call 2 and `true`; after three 0, `false`, 0; after four the same; an
  object never added leaves `count` 2.
- M5 (`m5_`): 0 for a set of three, an empty set and the counted set (counter 0); `add("a")`
  afterwards gives counter 1.
- M6 (`m6_`): 3 (`a`, `b`, `c`); 2 for an empty array; `c`, `d` on an empty set; on the counted
  set `count(for: "a")` 3, `count(for: "b")` 1.
- M7 (`m7_`): disjoint 4, overlapping 3, empty 2, equal 2, own contents 2; on the counted set
  `count(for: "a")` 3 and `count(for: "b")` 1; with the counted argument `count(for: "a")` 3.
- M8 (`m8_`): `minus` overlapping leaves `a`, disjoint 2, empty 2, equal 0; on the counted set
  `count(for: "a")` 2 and `contains` `true`. `intersect` overlapping leaves `b`, disjoint 0,
  empty 0, equal 2; on the counted set `count(for: "a")` 1, `count(for: "b")` 0, `count` 1.
- M9 (`m9_`): `c`; 0; `a`, `b`; on the counted set both counters 1.
- M10 (`m10_`): the copy, the array and the Swift set each keep 2.
- M11 (`m11_`): `as? NSMutableSet` is `nil`; an `NSSet` is not an `NSMutableSet`; an
  `NSMutableSet` is an `NSSet`; an `NSCountedSet` is an `NSMutableSet`.
- M12 (`m12_`): `count` 1; `contains` is `false` for the changed object, the old integer and the
  new integer.
- B1 (`b1_`): 2 members, an `NSString` member, `contains("a")`, not an `NSMutableSet`.
- B2 (`b2_`): `Set<String>` gives `a, b`; `Set<Int>` `nil`; `Set<AnyHashable>`, `Set<NSString>`,
  `Set<NSObject>` 2 each; the mixed set gives `nil` as `Set<String>` and 2 as `Set<AnyHashable>`.
- B3 (`b3_`): 1.5 is `nil` as `Int` and 1.5 as `Double`; `true` succeeds as `Bool` and as `Int`;
  `1` succeeds as `Bool`, `Double` and `Int8`.
- B4 (`b4_`): the Swift set keeps `a, b`.
- B5 (`b5_`): the round trip is `==`; the immutable set comes back as the same object.
- B6 (`b6_`): `1` and `"1"` give 2; `AnyHashable(1)` and `AnyHashable(1.0)` give 1 in Swift and
  1 as an `NSSet`.
- B7 (`b7_`): `true` for `AnyHashable(1)`, `(1.0)` and `(Int8(1))`; `false` for `(true)` and
  `("1")`.
- B8 (`b8_`): the `NSSet` has 2; `as! Set<String>` 1; `as? Set<String>` succeeds with 1;
  `as! Set<NSString>` 2.
- B9 (`b9_`): 2; the struct comes back; `contains` `true`; `member` gives the integer 1; back to
  `Set<P>` 2.
- B10 (`b10_`): equal both ways, equal hashes, and `isEqual(to:)` `true`.
- B11 (`b11_`): `==` to both `AnyHashable` sets; the base is both an `NSSet` and a
  `Set<AnyHashable>`.
- B12 (`b12_`): `copy()` is the same object with 2; `mutableCopy()` is an `NSMutableSet` with 3
  after an add, the source keeping 2.
- B13 (`b13_`): 1; the cast to `NSCountedSet` is `nil`.
- R1 (`r1_`): the round trip is equal and not an `NSMutableSet`; the empty set comes back with 0.
- R2 (`r2_`): with either class allowed, not `nil`, an `NSMutableSet`, 2 members.
- R3 (`r3_`): with `NSCountedSet` allowed, an `NSCountedSet` of 2 with counters 3 and 1; with
  only `NSSet` and `NSString`, no throw, and an `NSCountedSet` of 2 comes back.
- R4 (`r4_`): no throw, and a result that is not `nil`.
- R5 (`r5_`): `a`, `b`.
- R6 (`r6_`): the null object comes back as `NSNull()` itself; the set comes back with 2 members,
  the null object among them.
- Z1 (`z1_`): one object, also when made at different points; an `NSNull` and an `NSObject`.
- Z2 (`z2_`): equal to `NSNull()` (also by `==`); not equal to `nil`, `0`, `false`, the empty
  string, the empty array.
- Z3 (`z3_`): equal hashes and hash values, a `Set<NSNull>` of 1, equal `AnyHashable`s.
- Z4 (`z4_`): both copies are the null object itself.
- Z5 (`z5_`): each of the five renderings is `<null>`. In an `NSArray` the element appears in
  double quotes, `"<null>"`; in an `NSSet` it appears bare.
- Z6 (`z6_`): 1 member; an array of 2 identical elements; the dictionary value is the null
  object; `index(of:)` 1.
- Z7 (`z7_`): `is NSNull`; both casts `nil`; `Optional<Int>.none` bridges to the null object
  itself.
- Z8 (`z8_`): the element is the null object itself; writing gives `[null]`.
- Z9 (`z9_null_value_forkey`): looking up the key `x` completes and returns an NSNull value.
- Z9 (`z9_null_value_forkey_description`): looking up `description` also returns a non-nil
  NSNull value. Casting the result to `String` gives `nil`.
- Z9 (`z9_null_value_forkey_missing`): looking up `missing` through `value(forKey:)`
  returns a non-nil NSNull value.
- X1 (`x1_`): 3; `a, b, c` when sorting with the `NSString.compare(_:)` selector
  (`x1_sorted_allobjects`); 4.
- X2 (`x2_`): 1.
- X3 (`x3_`): 5; `the` 3, `and` 2, `cat` 1, `dog` 0.
- X4 (`x4_`): `true`, `true`.
- X5 (`x5_`): subset `true`, intersects `false`.

## Boundaries and interactions of each symbol

Where the three kinds of case of §7.6 step 4 lie for each symbol; the item names are those above.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `NSSet` (the class, its 14 conformances) | C8 | C1, C10 | B10, Q10 |
| `init()` (`NSSet`, `NSMutableSet`) | C1 | C10 | Q6 |
| `init(object:)` | C2 | C2 (`NSNull()`) | L6 |
| `init(objects:count:)` (three) | C5 | C5 (count 0, `nil`), K4 | C3 |
| `init(objects:)` | C8 | C8 (no argument) | C3 |
| `init(array:)` (`NSSet`) | C3 | C12, C10 | C4, X1 |
| `init(set:)` (both of `NSSet`) | C6 | C6 (empty) | K5, C6 (counted) |
| `init(set:copyItems:)` | C7 | C7 (`self` copies) | C7 (two levels) |
| `init(arrayLiteral:)` | K2 | K2 (`[]`) | C3 |
| `init(coder:)` (`NSSet`, `NSMutableSet`) | R5 | R1 (empty) | R2, R4 |
| `count` | C1, M1 | C12 | L8, M4 |
| `allObjects` | A1 | A3 (empty) | A3, X1 |
| `anyObject()` | L6 | C1 | L6 (after removal) |
| `contains(_:)` | L1 | L1 (empty) | L3, L4, K8 |
| `member(_:)` | L1 | L1 (absent) | L2, M1 |
| `objectEnumerator()` (`NSSet`) | E4 | E4 (empty, exhausted) | E5, A1 |
| `enumerateObjects(_:)`, `enumerateObjects(options:using:)` | E1 | E1 (empty), E2 | E3 |
| `objects(passingTest:)`, `objects(options:passingTest:)` | E8 | E8 (none, stop) | E9 |
| `isSubset(of:)` | Q8 | Q8 (empty) | Q8 (counted), X5 |
| `intersects(_:)` | Q9 | Q9 (empty) | Q9 (counted), X5 |
| `isEqual(to:)` | Q1 | Q1 (empty) | B10, Q3 |
| `adding(_:)` | W1 | W1 (empty, present) | W3, W4 |
| `addingObjects(from:)` (both) | W2 | W2 (empty) | W3 |
| `value(forKey:)` | V1 | V2 (empty), V1 (all `nil`) | V3, V2 (counted) |
| `setValue(_:forKey:)` | V4 | V4 (`nil`, empty) | V5 |
| `description` | T1 | T1 (empty), T2 | T3, T4, T6 |
| `description(withLocale:)` | T5 | T5 (`nil`) | T5 (the probe's member) |
| `makeIterator()`, `underestimatedCount` | E6, E7 | E6 (empty), E7 (empty) | E6 (counted), K7 |
| `customMirror` | T8 | T8 (empty) | T7 |
| `NSMutableSet` (the class, its 15 conformances) | M1 | M11 | Q5, K3 |
| `init(capacity:)` (`NSMutableSet`) | C9 | C9 (0; -1 ends the process) | C9 (grows) |
| `add(_:)` (`NSMutableSet`) | M1 | M1 (present) | M1 (equal objects), M12 |
| `addObjects(from:)` | M6 | M6 (empty) | M6 (counted) |
| `remove(_:)` (`NSMutableSet`) | M3 | M3 (absent, empty) | M3 (equal objects), L6 |
| `removeAllObjects()` | M5 | M5 (empty) | M5 (counted), M10 |
| `union(_:)` | M7 | M7 (empty) | M7 (counted, own contents) |
| `minus(_:)` | M8 | M8 (empty, all) | M8 (counted) |
| `intersect(_:)` | M8 | M8 (disjoint, empty) | M8 (counted) |
| `setSet(_:)` | M9 | M9 (empty) | M9 (counted, own contents) |
| `NSCountedSet` (the class, its 15 conformances) | X3 | K6 | Q3, Q7, R3 |
| `init(capacity:)` (`NSCountedSet`) | C9 | C9 (0; -1 ends the process) | M2 |
| `init(array:)`, `init(set:)` (`NSCountedSet`) | C11 | C11 (empty) | C11 (a counted source) |
| `add(_:)` (`NSCountedSet`) | M2 | M2 (once) | M2 (equal objects), M5 |
| `remove(_:)` (`NSCountedSet`) | M4 | M4 (absent, past zero) | M5 |
| `count(for:)` | L7 | L7 (never added) | L7 (other classes), Q7 |
| `objectEnumerator()` (`NSCountedSet`) | E4 | E4 (three times one object) | A1 |
| `NSNull` (the class, its 11 conformances) | Z1 | Z2 | Z6, K3 |
| `NSNull.init()` | K1, Z1 | Z3 | Z6, Z7, Z8 |
| `NSNull.init(coder:)` | R6 | R6 (identity) | R6 (inside a set) |

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named.

- Z9 beyond the recorded keys. NSNull uses the same null result for other key lookups.
  Looking up `debugDescription` would test another inherited accessor.
- Z8 beyond the null round trip. Inputs for the separate JSONSerialization area include
  a top-level scalar, malformed input such as `[null,`, a nested dictionary containing null,
  a nonempty option, and arrays containing NaN, infinity, or integers at and beyond the
  signed and unsigned 64-bit boundaries. For writing, also try a dictionary with a numeric key,
  an array containing a plain `NSObject`, and arrays with nesting depths around 512.
  These are not probed here: they are contract of `JSONSerialization`, no symbol of this area,
  and belong to the backlog item `area Foundation/JSONSerialization` (the writer, its options
  and its errors), whose memo states the documented rules and which of the inputs may end the
  process. Writing unsupported values or arrays at depth 512 or greater reaches
  `nashiUnimplemented`. Reading malformed input or a top-level scalar with empty options, and
  writing a dictionary, either at the top level or inside an array, also reach
  `nashiUnimplemented`. The read errors and the written key order are the items R1 to R3 and W1
  to W4 of `docs/spec/Foundation/JSONSerialization.md`, probed in that area.

- N1. The exceptions the sources document: `init(set:copyItems: true)` with a member that does
  not adopt `NSCopying` (D12); changing a set while an enumerator or a `for`-`in` loop runs
  over it (D23); the three key-value observing members (outside the area). Each would end the
  process; the sources say what happens. A `nil` member cannot be passed from Swift where the
  parameter is not optional.
- N2. A member whose `hash` disagrees with its `isEqual(_:)` (equal objects with different
  hashes): whether the set finds it depends on the table's layout. It would be settled by two
  instances of the probe's class with equal integers and different hashes, added to one set,
  and its count. Only the bounded case M12 is probed.
- N3. A set that holds itself (a mutable set added to itself, directly or through an array): its
  description, hash and `isEqual(_:)` may not end. It would be settled by a timeout, which a
  probe cannot record.
- N4. Several threads changing one `NSMutableSet` at once: no page says whether the class may be
  shared; [MS] lists `Sendable`, which the compiler refuses (K3). It would be settled by two threads adding distinct members and
  the final count.
- N5. Any timing (D6, the complexity notes of [NSm] and [SwS]), and the description of very
  large or deeply nested sets.
- N6. A set or the null object passed as a `CVarArg` (formatting with `%@`): the area that takes
  the format members.
- N7. A forced cast `as! Set<T>` of an `NSSet` with a member that is not a `T` (D45: each member
  is cast by force): it would end the process; `as?` on the same inputs is B2 and B3.
- N8. A subclass of `NSSet` or `NSMutableSet` written by the probe with the primitives of D5: it
  would be settled by a subclass overriding the three (or five) primitives and the answers of
  the derived members (`contains(_:)`, `allObjects`, `isEqual(to:)`) on it.
- N9. `init(objects:count:)` with a count larger than the buffer, or a `nil` pointer with a
  count above 0: memory outside the probe's buffer would be read.
- N10. Toll-free bridging to `CFSet`, `CFMutableSet` and `CFNull`: Core Foundation.
- N11. The order of members of a set bridged from a Swift `Set`: it follows Swift's per-process
  hashing and has no answer that holds between runs.
- N12. A member whose `hash` or `isEqual(_:)` reads or changes the set that holds it, and how
  often a set sends `hash` to a member (once when it goes in, or again whenever the table
  grows). No page says either, and the goldens of this area settle only how often `hash` is
  sent: the simulator sends it again to every member when the table grows (the numbers below), so
  a set that keeps each member's hash and never re-sends it disagrees with the oracle. Probes
  `n12_hash_calls_per_insert` and `n12_hash_calls_every_insert` are those of this case.
  The golden of `n12_hash_calls_per_insert` records, after 1, 13 and 30 distinct members were
  added one by one: the count (1, 13, 30); the `hash` calls of the first member (1, 4, 5), of
  the member just added (1, 2, 1), and of all members added so far (1, 38, 76). So the simulator
  sends `hash` to members already held after they went in, and the member added thirteenth got
  two calls. This contradicts the kept hashes of the kept branch's build, which gave 1 call to
  each member (first and last 1, totals 13 and 30). The
  public probe `n12_hash_calls_every_insert` records the `hash` calls of every member after each
  insert from 1 to 45 (a list per insert, in the order the members went in), and its golden is
  the answer for those 45 inserts: the count after insert n is n; a member gets one `hash` call
  when it goes in, and the inserts 4, 8, 13, 21 and 34, and only they, send one more `hash` to
  every member then held, the one just added included (after insert 45 the calls are 6 for
  members 1 to 4, 5 for 5 to 8, 4 for 9 to 13, 3 for 14 to 21, 2 for 22 to 34, 1 for 35 to
  45). It agrees with `n12_hash_calls_per_insert` at 1, 13 and 30. Past 45 inserts no golden
  says when the next such insert comes; no rule is to be fitted to the five
  (`nashi-implementer.md` R68), and a probe of more inserts is what the area lacks for them. On main, with the toolchain's
  `NSSet`, both `n12_hash_` probes fail (a member gets 2 calls on its insert).
  Answered by `n12_isequal_removes_member`, `n12_isequal_removes_member_short` and
  `n12_isequal_reads_count`. Members a, b, c of one
  hash and distinct values; a and b in an `NSMutableSet`; a armed to remove b from the set, once,
  when asked `isEqual(_:)` (it disarms itself first); then c added. The golden of
  `n12_isequal_removes_member`: a was asked by the time `add(_:)` returned; count 2, a found, b
  not found, c found. So `add(_:)` asks a, the
  single removal holds, c goes in, and the process does not end; a removal made once from inside
  `isEqual(_:)` is not what ended the process before, which was a member that removes every time
  it is asked. The golden of `n12_isequal_reads_count` (an `isEqual(_:)` that only reads the
  set's `count`): a was asked during the `add(_:)` too; count 3, all three
  found. The golden of `n12_isequal_removes_member_short`
  (the same set and armed member without the last `add(_:)`): count 2, a and b found, c not,
  and a not asked before the point where the add would be: without the `add(_:)` nothing is
  removed. Each probe saves whether a was asked before it makes its own `contains(_:)` calls, when
  a no longer reaches the set. The goldens do not say how often a is asked, only whether it was, nor
  whether b is asked. No behavior is asked of an implementation beyond these records.
  `z3_swift_set_repeated` repeats Z3 over 200 sets of two `NSNull()`; its golden records
  0 sets whose count is not 1 and 200 pairs of equal hash values, the kept branch reported the same on its build; on main, with the toolchain's `NSSet`, it fails (200 sets whose count is not 1, 0 pairs of equal hash values).
- B14 (settled). An `NSMutableDictionary` member read through `as! Set<AnyHashable>` is a
  Swift `Dictionary` as `base` of its `AnyHashable`, which is also an `NSDictionary`, and it is not
  the original object: the golden of `b14_dictionary_member_base` records `base is [AnyHashable: Any]`
  true, `base is NSDictionary` true and `base === original` false. `init(set:copyItems: true)` of
  such a set makes of the member an immutable copy: the golden of `b14_dictionary_member_copyitems`
  records count 1, an `NSDictionary`, not an `NSMutableDictionary`, not the original, and the
  value 1 under its key. A holdout probe of the area asks the same at other inputs.
- N13. Whether the capacity of `NSMutableSet.init(capacity:)` and `NSCountedSet.init(capacity:)`
  sizes the table the members go into, and so their order (D15, D16). For `NSMutableSet` the
  oracle answers that it does: `n13_capacity_20_order` records 0, 5, 2, 4, 1, 6, 3 for the
  integers 0 to 6 added one by one to `NSMutableSet(capacity: 20)`, and `n13_default_order`
  records 0, 3, 6, 2, 5, 1, 4 for the same members added to `NSMutableSet()`. The two orders
  are those of tables of 41 and of 7 buckets, so the capacity contradicts CoreFoundation's
  `CFSetCreateMutable`, which takes it as a hint that sizes no table
  (swiftlang/swift-corelibs-foundation at swift-6.4.3-RELEASE, Sources/CoreFoundation/CFSet.c).
  The build gives a mutable set of capacity n the smallest of its table sizes whose capacity is n
  or more (D15: the number sizes the first allocation); one point is recorded, so other capacities follow that reading of D15 and are not separately
  observed. A capacity no table in memory holds leaves the set without a table, to grow as any
  set does; no page or golden says what such a capacity does, and a probe would have to ask for
  more memory than a device has. The goldens of `n13_capacity_{3,4,6,7,11,12,19}_order` record
  0, 3, 6, 2, 5, 1, 4 for capacities 3, 4 and 6 (a table of 7 buckets), 0, 5, 1, 6, 2, 3, 4 for 7
  and 11 (13 buckets), and 0, 5, 3, 1, 6, 4, 2 for 12 and 19 (23 buckets), which that reading
  gives. `NSCountedSet.init(capacity:)` sizes no table (settled): the goldens of
  `n13_counted_capacity_20_added0_order` to `..._added7_order` record for 0 to 7 members the
  order of tables of 3, 7 and 13 buckets, the one of 13 from the seventh member on, and
  `n13_counted_default_added7_order` records the same order as `..._added7_order`. A counted set
  so grows when one more member would be beyond its size's capacity (the seventh into 7
  buckets), not, as a mutable set does, only once every bucket is full (`n13_default_order`: 7
  members in 7 buckets). Holdout probes ask both at other capacities.

## Construction orders of the mutable and counted classes (A2 beyond `add(_:)`)

The public probes
`a2_{mset_array,mset_objects,mset_mutablecopy,mset_copy,counted_array,counted_array_repeats,counted_copy,counted_mutablecopy,set_array_repeats}_{7,12,13,21}_order`
record `allObjects` of the numbers 1 to n built by `NSMutableSet(array:)`,
`NSMutableSet(objects:count:)`, `mutableCopy()` of `NSSet(array:)`, `copy()` of a mutable set filled
by `add(_:)`, `NSCountedSet(array:)` (distinct, and each number twice), `copy()` and
`mutableCopy()` of a counted set, and `NSSet(array:)` of each number twice. The probes
`a2_added{12,6,13,20}_removed_to*_then_to*_order` record a mutable set that had members removed and
others added across a growth point. Holdout probes of the area ask the same at other counts.
What the goldens answer:

- `NSMutableSet(array:)` and `mutableCopy()` of `NSSet(array:)` give the order of `NSSet(array:)`
  of the same numbers (`a2_size*_immutable_order`), a table first sized by the count.
- `NSSet(array:)` of each number twice is first sized by the count with the repeats: its order for
  n is that of a table of the size holding 2n (`a2_set_array_repeats_7_order`: 7, 5, 3, 1, 6, 4,
  2, the order of 1 to 7 in 23 buckets, where `NSSet(array:)` of 1 to 7 alone gives that of 13,
  `a2_size7_immutable_order`).
- `NSCountedSet(array:)` is sized by no count given beforehand: with or without repeats the order
  is that of a counted set filled by `add(_:)`, which grows as N13 states
  (`a2_counted_array_7_order` and `a2_counted_array_repeats_7_order`: 5, 1, 6, 2, 7, 3, 4 alike).
- `copy()` and `mutableCopy()` of a counted set filled by `add(_:)` give its order
  (`a2_counted_copy_*`, `a2_counted_mutablecopy_*`).
- `copy()` of a mutable set filled by `add(_:)` keeps its table's size: `a2_mset_copy_7_order`
  and `..._12_order` record the orders of `a2_size7_added_order` and `a2_size12_added_order`, not
  those of `NSSet(array:)` of the same numbers.
- Removing members leaves the buckets as they are, and later additions grow the table by the live
  count (`a2_added*_removed_to*_then_to*_order`).

The probes `a2_mset_objects_{7,12,13,21}_order` pass an `[AnyObject]` through
`withUnsafeBufferPointer`, as the NSArray probes do; their goldens record the orders of
`a2_mset_array_*_order`, so `NSMutableSet(objects:count:)` is sized by the count as
`NSMutableSet(array:)` is.

The oracle's run of 2026-12-08 answered the cells that had no golden:

- `mutableCopy()` of a mutable set filled by `add(_:)` keeps its table's size, as `copy()` does:
  `a2_mset_added_mutablecopy_7_order` and `..._12_order` record the orders of
  `a2_size7_added_order` and `a2_size12_added_order` (7, 3, 6, 2, 5, 1, 4 for 7), not those of
  `NSSet(array:)` of the same numbers.
- A counted set's table shrinks as members are removed, where a mutable set's keeps its buckets:
  `a2_counted_added13_removed_to3_order` records 13, 12, 11 (the mutable set of the same
  sequence, `a2_added13_removed_to3_order`, keeps the order the members had),
  `a2_counted_added21_removed_to4_order` 18, 19, 20, 21 and `a2_counted_added34_removed_to5_order`
  31, 34, 30, 33, 32. These are the orders of a table made again at the smallest size holding the
  count once the count falls below the capacity of the size two steps down, as CoreFoundation's
  `__CFBasicHashRemoveValue` shrinks (swiftlang/swift-corelibs-foundation at
  swift-6.4.3-RELEASE, Sources/CoreFoundation/CFBasicHash.c); the build shrinks so, and
  `a2_counted_added12_removed_to7_order` and the two `..._then_to*_order` goldens agree with it.
  The goldens, not that rule, are the answer at these counts; holdout probes ask others.
- `copy()` of a counted set after removals is a counted set in a table sized by its count
  (`a2_counted_added13_removed_to3_copy_order`: 12, 13, 11, the order of 3 buckets, where the
  source lists 13, 12, 11).

Answered: the order of `mutableCopy()` of a counted set after removals is the order of its
`copy()`, a table sized by the count, and not that of the source. The goldens of
`a2_counted_added{12,13,21}_removed_to{7,3,4}_mutablecopy_order` record 9, 10, 6, 11, 7, 12, 8;
12, 13, 11; and 21, 20, 19, 18. At each of the three counts the source's order and that of
`copy()` differ, and these are the second:

| Sequence | The source's order (`..._order`) | The order of its `copy()` and `mutableCopy()` |
|---|---|---|
| 1 to 12 added, 1 to 5 removed | 11, 9, 7, 12, 10, 8, 6 | 9, 10, 6, 11, 7, 12, 8 |
| 1 to 13 added, 1 to 10 removed | 13, 12, 11 | 12, 13, 11 |
| 1 to 21 added, 1 to 17 removed | 18, 19, 20, 21 | 21, 20, 19, 18 |

The goldens, not a rule, are the answer at these counts; holdout probes ask others.

Not probed: whether a mutable copy of a mutable set that was made with a large capacity, or that
had members removed, keeps the size of its source's table (the build keeps it, as for `copy()`;
`NSMutableSet(capacity: 40)` with three members added, and its `mutableCopy()`'s order, would
settle it); whether removing from a counted set sends `hash` to its members when the table
shrinks (the build sends none; a probe counting `hash` calls across the removals of
`a2_counted_added13_removed_to3_order` would settle it).

Answered: a mutable or counted set whose members are removed and others added at the same count
does not make its table again when no bucket is left that was never used. The public probes
`a2_{mset,counted}_cap5_rolling_to30_{order,calls}` add 1 to 5 to `NSMutableSet(capacity: 5)` or
`NSCountedSet(capacity: 5)`, then repeatedly remove the oldest member and add the next number up
to 30 (the members' `hash` is their number). Their goldens record count 5 and `allObjects` 28, 29,
30, 26, 27 for both; for the mutable set 55 `hash` and 92 `isEqual(_:)` calls, for the counted set
59 and 95. The build gives these by keeping the table of 7 buckets with its deleted buckets, so
that every search for an absent object then meets every bucket; making it again (which an earlier
build did) sends no `isEqual(_:)` at all there.

## Ended the process

Each case below ended the oracle host's process, on the area's first run unless a date is given
(`nashi-probe-author.md` R64, `nashi-spec-author.md` R66). The probe was removed, N12's excepted, which is corrected;
the precondition is stated as a property of the receiver and the inputs, and
the probes named bound the case. The other calls marked "May end the process" did not end it
and have goldens: M3 (`m3_remove_absent`, `m3_remove_on_empty`), V3
(`v3_value_forkey_at_count`) and Z9 (`z9_null_value_forkey`).

- Z9, the run of 2026-12-13. `value(forUndefinedKey: "missing")` sent directly to `NSNull()`
  (probe `z9_null_value_forundefinedkey`, removed). The process ended with an uncaught
  `NSUnknownKeyException`, raised by `-[NSObject valueForUndefinedKey:]` for an `NSNull`
  receiver. On the oracle, a direct call on NSNull reaches the inherited `NSObject` handler.
  Bounded by `z9_null_value_forkey_missing` (the same receiver and key through `value(forKey:)`),
  `z9_null_value_forkey` and `z9_null_value_forkey_description` (other keys through
  `value(forKey:)`).
- C9. `NSMutableSet(capacity: -1)` and `NSCountedSet(capacity: -1)`, each class itself (probes
  `c9_mutableset_capacity_negative` and `c9_countedset_capacity_negative`, removed).
  Precondition: the capacity is not negative; the parameter is an `Int` and no page gives a
  meaning to a negative one. Bounded by `c9_mutableset_capacity_0` and
  `c9_countedset_capacity_0` (the nearest input, 0, which is also the call one step short of a
  negative count), `c9_mutableset_capacity_1`, `c9_mutableset_capacity_1000` and
  `c9_countedset_capacity_1000`.
- V5. `value(forKey: "zzz")` on an immutable `NSSet` made with `init(array:)` from one
  `NSNumber` (probe `v5_value_forkey_unknown`, removed), and `setValue(7, forKey: "zzz")` on an
  immutable `NSSet` made the same way from one `NSString` (probe `v5_setvalue_unknown`,
  removed). Precondition: every member answers the key under key-value coding (D30, D31: the
  set sends the message on to each member); a member that has no value for the key ends the
  call. Bounded by `v5_value_forkey_unknown_short` and `v5_setvalue_unknown_short` (the same
  sets made, one step short of the call), `v5_value_forkey_number_answered` (the same receiver
  with a key its member answers), `v5_value_forkey_unknown_empty` and
  `v5_setvalue_unknown_empty` (the same key on a set with no member to ask), and V1, V2 and V4
  (members that answer every key, `NSDictionary` and `NSMutableDictionary`).
- N12, the runs of 2026-12-08. `add(_:)` of a third member of one hash to an `NSMutableSet` of two,
  while the first member's `isEqual(_:)` removes the second from that set whenever it is asked
  (probe `n12_isequal_removes_member`, the two versions of its source before
  the corrected one). Precondition, as far as it is known: no `isEqual(_:)` sent by a set removes a member of that set each time it is asked. A
  single removal does not end the process, nor does an `isEqual(_:)` that reads the count (N12;
  the goldens of `n12_isequal_removes_member`, as corrected, and `n12_isequal_reads_count`).

## Probes

What the probe files of the area hold; nothing here is a statement about Apple's behavior.

- Public probes are in `conformance/probes/Foundation/NSSet/`: the 114 compile probes the
  `api-docs` entries name (`compile_<Class>_<member>`, `compile_<Class>_conforms_<protocol>`)
  and the probes of the items above. Each probe's name begins with the item it observes in lower
  case (`c1_`, `t2_`), each case an item lists has a probe of its own, and every item of
  "Unspecified" has at least one public probe (`nashi-probe-author.md` R59), except the cases the
  oracle's first run answered without a golden: the spellings of K3 and K10 that did not build
  ("What the oracle's build refused") and the calls of C9 and V5 that ended the process ("Ended the
  process"), whose probes were removed, as was the probe of the Z9 call that ended it on
  2026-12-13. N12 is a "Not probed" item that now has probes
  (`n12_hash_calls_per_insert`, `n12_hash_calls_every_insert`, `n12_isequal_removes_member`,
  `n12_isequal_removes_member_short`, `n12_isequal_reads_count`), all with goldens, which
  answer it as N12 says. The four `t2_quoting_` probes and `t2_quoting_beyond_ascii` record the
  one-character domain of T2 whole, one table per probe, keyed by the code point (`U+0041`);
  strings of several units are sampled only, by the `t2_control_` probes, nine of them and twelve more that put three NULs alone, adjacent
  NULs beside text, a raw control beside a carriage return, tab, quote or backslash, a raw
  control or a NUL beside a non-ASCII unit, and a NUL beside a tab, quote or line feed (so the
  holdout twins of the first nine are each matched by public cases with other inputs).
- The other calls marked "May end the process" are each alone in a probe and come after a
  `before` record: `m3_remove_absent`, `m3_remove_on_empty`, `v3_value_forkey_at_count`,
  `z9_null_value_forkey`.
- The five `v5_` probes bound the V5 calls that ended the process; they were added after the
  first run and have the goldens of the oracle's second run of the area.
- The holdout, `conformance/holdout/Foundation/NSSet/`, held 174 files when its items were last listed
  here (2026-12-08, before the later probes of N13 and A2): 37
  compile probes that reach a declaration by a direct call with a typed result, or require a
  conformance of a value, and 137 probes of items K2, K4 to K10, C1 to C13, L1 to L8, A1 to A3,
  E1 to E9, Q1 to Q10, W1 to W4, T1, T2, T4 to T8, N12, V1, V2, V4, M1 to M12, B2 to B11, B13, R1, R3,
  R5, Z2, Z3, Z5 to Z8, X2, X3 and X5. Each observes a case that a public probe of the same item
  observes with other inputs; no item and no case is observed by the holdout alone. A probe of
  Z9 was added on 2026-12-13, on the same terms.

## For the implementer

Not a statement about Apple's behavior.

- `Sources/Foundation/Set/` contains the three set classes, `NSNull`, and the bridge to Swift
  `Set`. The coding and key-value members share Foundation's collection infrastructure.
- The `Foundation/NSSet` entry in `conformance/TARGET_AREAS.txt` makes
  `make conform FILTER=Foundation/NSSet` judge the Nashi target against the public goldens.
  The target judge reported `Foundation/NSSet: public 743/743 PASS`.
- The data overloads of
  [`jsonObject(with:options:)`](https://developer.apple.com/documentation/foundation/jsonserialization/jsonobject(with:options:)-8demi)
  and [`data(withJSONObject:options:)`](https://developer.apple.com/documentation/foundation/jsonserialization/data(withjsonobject:options:))
  use FoundationEssentials' JSON decoder and encoder. The Foundation layer maps JSON null to
  `NSNull()` and back. The public Z8 goldens record singleton identity on read and the exact
  compact text `[null]` on write.
- The separate `Foundation/JSONSerialization` area owns the stream methods and option
  constants and broader JSON value support. The data overloads currently support empty options
  and top-level arrays containing only nested arrays and nulls.
- The one-character answers of T2 are a table recorded whole; hold them as the goldens give them.
  For strings of several units hold only the sampled cases the `t2_control_` goldens record.
- A statement of this memo marked [Ov] describes the overlay as published for Swift 5.4; where a
  golden of the item named beside it disagrees, the golden decides.

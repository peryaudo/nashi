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
make the open answers differ and the value that tells them apart. No statement of this memo rests
on an observation: the area has not run on the oracle when this is written, and no golden of the
area exists. "What the oracle's build refused" and "Ended the process" are empty for that reason
and are filled from the area's first run. Where the memo names what the oracle found for
`Foundation/NSDictionary` or `Foundation/NSArray`, it says so, and that is a fact about those
classes only; for sets it is a reason to keep a case apart, not an answer. Where a documented
statement and a golden later disagree, the golden decides, and the statement is then marked so.

This is a baseline area (PROMPT.md §7.6, "Baseline areas"): it is not listed in
`conformance/TARGET_AREAS.txt`, so the unit is this memo, the `api-docs` entries, the probes and
their goldens, and nothing under `Sources/`. The BACKLOG line `Foundation/NSSetSources` implements
the classes from this memo and the public probes, and `Foundation/NSSetListing` lists the area.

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

116 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSSet"`:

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
  `union(_:)`, `minus(_:)`, `intersect(_:)`, `setSet(_:)`; and 16 conformances: the 14 of
  `NSSet`, `Sendable` and `SendableMetatype`.
- `NSCountedSet`, kind `class` [CS]; 7 members: `init(capacity:)`, `init(array:)`, `init(set:)`;
  `add(_:)`, `remove(_:)`, `count(for:)`, `objectEnumerator()`; and the same 16 conformances.
- `NSNull`, kind `class` [NN]; 2 members: `init(coder:)` and `init()` (see the decisions below);
  and 11 conformances: `CVarArg`, `CustomDebugStringConvertible`, `CustomStringConvertible`,
  `Equatable`, `Hashable`, `NSCoding`, `NSCopying`, `NSObjectProtocol`, `NSSecureCoding`,
  `Sendable`, `SendableMetatype`.

Each entry names a compile probe under `compileProbe`, as the entries of the earlier areas do;
the probes themselves are the probe author's stage. Nothing is declared under `Sources/`: the
area is a baseline area, and the declarations are owed by `Foundation/NSSetSources`.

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
  so that a refusal costs one probe and corrects one entry.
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
  `JSONSerialization`: used here as members and as tools.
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


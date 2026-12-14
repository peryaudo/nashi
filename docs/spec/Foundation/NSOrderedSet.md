<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSOrderedSet

Spec memo for the classes `NSOrderedSet` and `NSMutableOrderedSet` (creation, the queries by
index and by equality, the binary search, the block searches, enumeration with blocks,
enumerators and iterators, the reversed set, comparing ordered sets, the array and set views,
sorting, the text descriptions, mutation by object, by index and by range, moving and exchanging,
the set operations of the mutable class, `isEqual`, hashing and copying) (PROMPT.md §7.6 step 2).
Archiving with `NSKeyedArchiver` and `NSKeyedUnarchiver` is specified here in "Archiving" (the
keyed form of an archive of each class and the round trips, secure coding included); the keyed
archiver itself stays `Foundation/NSCoding`'s. The key-value coding and observing members the
pages list are not entries of this area.

"Documented behavior" summarizes the cited sources and flags differences observed on the
simulator. "Unspecified" gives the simulator results for questions left open by the sources.
Each item cites public probes. "Oracle answers" lists their individual records by item prefix
and identifies calls that ended the process or failed to compile. Observations about
`Foundation/NSSet`, `Foundation/NSArray` and `Foundation/NSIndexSet` apply only to those classes.

The area is listed in `conformance/TARGET_AREAS.txt`. The classes are implemented in
`Sources/Foundation/Set/NSOrderedSet.swift`, with Objective-C enumeration and description
support in `OrderedSetSupport.m` and the shared collection formatter in `NSDictionary.m`.

The reference pages say that an ordered set is an ordered collection of distinct objects, static
for `NSOrderedSet` and changeable for `NSMutableOrderedSet`, and that it is meant for cases where
order matters and membership tests must be fast. They say which initializers are designated, that
the initializers keep one copy of a repeated object, that the `copyItems` forms copy the objects,
what `object(at:)`, `objects(at:)` and the subscript raise on, how the binary search answers with
and without its options, how the block searches walk and what they answer when nothing passes,
the directions of the two enumerators, when two ordered sets are equal, what the subset and
intersection tests mean, that `array` and `set` are live views that follow later changes, how
the descriptions format each element, that the capacity of a mutable set is only a hint and an
insertion past the end raises, how each insertion, removal and replacement moves the other
members, how `moveObjects(at:to:)` finds its target (with a worked example), and what the set
operations of the mutable class remove or add. The open-source overlay gives the bodies of
`makeIterator()`, `init(objects:)` and `init(arrayLiteral:)`. No source gives which of two equal
objects is kept, the order of a set made from an unordered set, what a replacement does when the
new object is already a member elsewhere, the class of what each initializer of the mutable class
answers, whether a copy or `reversed` is the same object or a live view, whether the Swift values
of `array` and `set` follow later changes, the value of `hash`, the text of any description, or
what any member does with an index or a range outside the set where the page does not say it
raises.

## Sources

Fetched 2026-12-08, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the overlay file was read from its
repository at the tag named. The exact URL of each symbol is in `api-docs/Foundation.json` under
`url`.

| Tag | Source |
|---|---|
| [OS] | https://developer.apple.com/documentation/foundation/nsorderedset (overview: static and dynamic ordered sets, when to prefer one to an array; lists of members and conformances) |
| [OSm] | the member pages under [OS] that `api-docs` lists for `NSOrderedSet`: `init(objects:count:)-3ny0m`, `init(objects:count:)-2ai32`, `init(array:)`, `init(array:copyitems:)`, `init(array:range:copyitems:)`, `init(object:)`, `init(orderedset:)`, `init(orderedset:copyitems:)`, `init(orderedset:range:copyitems:)`, `init(set:)`, `init(set:copyitems:)`, `init()`, `init(coder:)`, `init(objects:)`, `init(arrayliteral:)`, `count`, `contains(_:)`, `enumerateobjects(at:options:using:)`, `enumerateobjects(_:)`, `enumerateobjects(options:using:)`, `firstobject`, `lastobject`, `object(at:)`, `subscript(_:)`, `objects(at:)`, `index(of:)`, `index(of:insortedrange:options:usingcomparator:)`, `index(ofobjectat:options:passingtest:)`, `index(ofobjectpassingtest:)`, `index(_:ofobjectpassingtest:)`, `indexes(ofobjectsat:options:passingtest:)`, `indexes(ofobjectspassingtest:)`, `indexes(options:ofobjectspassingtest:)`, `objectenumerator()`, `reverseobjectenumerator()`, `reversed`, `isequal(to:)`, `intersects(_:)`, `intersectsset(_:)`, `issubset(of:)-7brc`, `issubset(of:)-8zx9x`, `sortedarray(comparator:)`, `sortedarray(options:usingcomparator:)`, `description`, `description(withlocale:)`, `description(withlocale:indent:)`, `array`, `set`, `expressiblebyarrayliteral-implementations`, `sequence-implementations`, `makeiterator()`, `underestimatedcount` |
| [MOS] | https://developer.apple.com/documentation/foundation/nsmutableorderedset (overview: capacity is a hint, the valid insertion indexes, the exception past them; lists of members and conformances) |
| [MOSm] | the member pages under [MOS]: `init(capacity:)`, `init()`, `init(coder:)`, `init(objects:count:)`, `add(_:)`, `add(_:count:)`, `addobjects(from:)`, `insert(_:at:)-7qg51`, `insert(_:at:)-3ncnm`, `remove(_:)`, `removeobject(at:)`, `removeobjects(at:)`, `removeobjects(in:)-8h2kh`, `removeobjects(in:)-9jkis`, `removeallobjects()`, `replaceobject(at:with:)`, `replaceobjects(at:with:)`, `replaceobjects(in:with:count:)`, `setobject(_:at:)`, `moveobjects(at:to:)`, `exchangeobject(at:withobjectat:)`, `sort(comparator:)`, `sort(options:usingcomparator:)`, `sortrange(_:options:usingcomparator:)`, `intersect(_:)`, `intersectset(_:)`, `minus(_:)`, `minusset(_:)`, `union(_:)`, `unionset(_:)` |
| [OSc] | https://developer.apple.com/documentation/foundation/nsorderedset/init(coder:) (refetched 2026-12-14: a declaration and availability only, no text; the page of the mutable class, https://developer.apple.com/documentation/foundation/nsmutableorderedset/init(coder:), is under [MOSm]) |
| [CL] | https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/Foundation/NSOrderedSet.swift and https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/Foundation/NSSet.swift (Apple's official open source, Apache-2.0 with the runtime library exception, read 2026-12-14 on `main`: the `encode(with:)`, `init(coder:)` and `supportsSecureCoding` of the Linux Foundation's ordered sets and the decoding helper they share with `NSSet`) |
| [NC] | `docs/spec/Foundation/NSCoding.md`: the keyed archiver, the unarchiver, secure coding, the reader errors, and the keyed form of the archives of `NSArray`, `NSSet`, `NSDictionary` and their mutable classes (its items Y10, Y10a, Y16 to Y19, S10) |
| [CFP] | https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/CoreFoundation/CFPropertyList.c and https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/CoreFoundation/CFBinaryPList.c (Apple's official open source, read 2026-12-14 on `main`: the validity check admits a keyed-archiver UID in every format but the old ASCII one; the XML writer writes a UID as a one-key dictionary `CF$UID` whose value is an `integer` element holding the UID's number; the XML reader turns such a dictionary back into a UID; the description of a UID ends with `{value = <n>}`) |
| [PL] | `docs/spec/Foundation/PropertyList.md`: its means of telling the kind of a number (integer, real, Boolean) by writing it back as XML and reading the element name |
| [Ov] | https://github.com/apple/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/NSSet.swift (Apple's official open source, Apache-2.0 with the runtime library exception: the overlay's `Sequence` conformance of `NSOrderedSet`, its `init(objects:)` and its `init(arrayLiteral:)`) |

The pages read as lists only were the topic sections of [OS] and [MOS]; the member pages of the
members that are not entries ("Not in this area") were not fetched.

[Ov] is the overlay as of Swift 5.4, the last release that carried it in the compiler's
repository; the overlay the oracle's runtime ships may differ. Its facts are taken as what is
known of the members that have no text on their pages, each is marked [Ov] where used, and each
has an item under "Unspecified" that confirms it on the oracle. Nothing of its text is copied.
`NSEnumerator`, `NSFastEnumerationIterator`, `NSEnumerationOptions` and `NSSortOptions` are
specified in `docs/spec/Foundation/NSDictionary.md`, `NSBinarySearchingOptions` and
`ComparisonResult` in `docs/spec/Foundation/NSArray.md`, `NSRange` and `NSNotFound` in the areas
that own their entries (`Foundation/Bridge`, `Foundation/NSString`), and `IndexSet` in
`docs/spec/Foundation/IndexSet.md`; their pages were not fetched again.

The pages carry Objective-C leftovers: [OSm] says `YES` where Swift has `true`, the page of
`moveObjects(at:to:)` writes its example with Objective-C method names (`addObject`,
`moveObjectsAtIndexes`), and the page of `indexes(ofObjectsPassingTest:)` and its two siblings
describes the result as one index and `NSNotFound`, where the declared result is an `IndexSet`
(item S5). The example is read for what it says the contents become, not for its spelling.

## Scope

### The declarations

110 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSOrderedSet"`:

- `NSOrderedSet`, kind `class` [OS]; 50 members: the initializers `init()`, `init(objects:count:)`
  (two: the designated one taking an optional pointer, iOS 5.0, and a `convenience` one taking a
  non-optional pointer, iOS 2.0), `init(array:)`, `init(array:copyItems:)`,
  `init(array:range:copyItems:)`, `init(object:)`, `init(orderedSet:)`,
  `init(orderedSet:copyItems:)`, `init(orderedSet:range:copyItems:)`, `init(set:)`,
  `init(set:copyItems:)`, `init(coder:)`, `init(objects:)`, `init(arrayLiteral:)` (recorded as a
  requirement of `ExpressibleByArrayLiteral`); `count`, `contains(_:)`, `firstObject`,
  `lastObject`, `object(at:)`, `subscript(_:)` (get only), `objects(at:)`, `index(of:)`,
  `index(of:inSortedRange:options:usingComparator:)`; the six block searches
  `index(ofObjectPassingTest:)`, `index(_:ofObjectPassingTest:)`,
  `index(ofObjectAt:options:passingTest:)`, `indexes(ofObjectsPassingTest:)`,
  `indexes(options:ofObjectsPassingTest:)`, `indexes(ofObjectsAt:options:passingTest:)`; the
  three `enumerateObjects` (`(_:)`, `(options:using:)`, `(at:options:using:)`);
  `objectEnumerator()`, `reverseObjectEnumerator()`, `reversed`; `isEqual(to:)`,
  `intersects(_:)`, `intersectsSet(_:)`, `isSubset(of:)` (two: `NSOrderedSet` and
  `Set<AnyHashable>`); `sortedArray(comparator:)`, `sortedArray(options:usingComparator:)`;
  `description`, `description(withLocale:)`, `description(withLocale:indent:)`; `array`, `set`;
  `makeIterator()`, `underestimatedCount`; and 13 conformances: `CVarArg`,
  `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`,
  `ExpressibleByArrayLiteral`, `Hashable`, `NSCoding`, `NSCopying`, `NSFastEnumeration`,
  `NSMutableCopying`, `NSObjectProtocol`, `NSSecureCoding`, `Sequence`.
- `NSMutableOrderedSet`, kind `class` [MOS]; 31 members: `init(capacity:)`, `init()`,
  `init(coder:)`, `init(objects:count:)`; `add(_:)`, `add(_:count:)`, `addObjects(from:)`,
  `insert(_:at:)` (two: one object at an `Int`, objects at an `IndexSet`), `remove(_:)`,
  `removeObject(at:)`, `removeObjects(at:)`, `removeObjects(in:)` (two: `[Any]` and `NSRange`),
  `removeAllObjects()`, `replaceObject(at:with:)`, `replaceObjects(at:with:)`,
  `replaceObjects(in:with:count:)`, `setObject(_:at:)`, `moveObjects(at:to:)`,
  `exchangeObject(at:withObjectAt:)`; `sort(comparator:)`, `sort(options:usingComparator:)`,
  `sortRange(_:options:usingComparator:)`; `intersect(_:)`, `intersectSet(_:)`, `minus(_:)`,
  `minusSet(_:)`, `union(_:)`, `unionSet(_:)`; `subscript(_:)` with a getter and a setter (the
  page of the subscript under [OS] gives both declarations; the entry cites that page, as
  `NSMutableArray.subscript(_:)` of `Foundation/NSArray` does); and 14 conformances: the 13 of
  `NSOrderedSet` and `SendableMetatype`. `Sendable` is not declared: the oracle's build refused it
  (K4 under "Refused by the oracle's build").

Every entry names a compile probe under `compileProbe` (`Foundation/NSOrderedSet/compile_<Type>`
for a class, `compile_<Type>_<member>` with the argument labels joined by `_` for a member, a
second overload with `_2`, a conformance as `compile_<Type>_conforms_<protocol>`); the probes
themselves are the probe author's stage.

### Decisions taken from the pages

- Availability is as each page gives it, even where a member is older than its class: both
  classes are from iOS 5.0, and most member pages give iOS 2.0 (macOS 10.0, Mac Catalyst 13.0).
  From iOS 5.0: `init()` of both classes, the designated `init(objects:count:)`, `init(coder:)`
  of both, `count`, `object(at:)`, `index(of:)`, `init(capacity:)`, `insert(_:at:)` with an
  `Int`, `removeObject(at:)`, `replaceObject(at:with:)` and `init(objects:count:)` of the
  mutable class. From iOS 8.0: `init(objects:)`, `init(arrayLiteral:)`, `makeIterator()`,
  `underestimatedCount`. No member is marked deprecated.
- The initializers of `NSOrderedSet` reached through `NSMutableOrderedSet`
  (`NSMutableOrderedSet(array:)`, `(object:)`, `(set:)`, `(orderedSet:)`, `(objects:)`, a literal
  typed as the mutable class) add no entry. K3 confirms that they compile and C10 records
  the mutability checks.
- The two `init(objects:count:)` declarations on `NSOrderedSet` differ in pointer optionality.
  K2 confirms that both call sites compile without ambiguity.
- Parameters of type `IndexSet` and `Set<AnyHashable>` are kept as the pages spell them. A probe
  passes an `NSIndexSet` or an `NSSet` there only through a cast, as K8 asks.
- [MOS] lists `Sendable` and `SendableMetatype` for `NSMutableOrderedSet`, and [OS] lists
  neither for `NSOrderedSet`. Only `SendableMetatype` is an entry: the `Sendable` entry was
  removed after the oracle's build refused it (K4). For `NSMutableSet`, `NSMutableDictionary`,
  `NSMutableArray` and `NSMutableIndexSet` the oracle's build refused the `Sendable` conformance
  their pages list (`docs/spec/Foundation/NSSet.md` and `docs/spec/Foundation/NSIndexSet.md`,
  "What the oracle's build refused"); for ordered sets that is item K4, and its compile probe
  stood alone, so the refusal cost one probe and removed one entry.
- [OS] lists `Copyable` and `Escapable`; neither is an entry, as in the earlier areas.
- `NSEnumerationOptions`, `NSSortOptions`, `NSBinarySearchingOptions`, `ComparisonResult`,
  `NSRange`, `NSNotFound`, `ObjCBool`, `NSEnumerator`, `NSFastEnumerationIterator`, `NSCoder`,
  `IndexSet` and `Set` are used as the types of parameters and results and are not entries of
  this area.

### Not in this area

- The keyed archiver and unarchiver, `NSCoder` and the protocols `NSCoding`, `NSSecureCoding`
  themselves: `Foundation/NSCoding`. What an ordered set writes into an archive and reads back
  from one is this area's ("Archiving"); `encode(with:)` and `supportsSecureCoding` are reached
  through the two conformances, which are entries here, and add no entry of their own.
- Key-value coding and observing: `value(forKey:)`, `setValue(_:forKey:)`,
  `addObserver(_:forKeyPath:options:context:)` and the two `removeObserver` forms that [OS]
  lists. They are not entries; key-value coding and observing are not part of this area's goal,
  and nothing here sends them to an ordered set.
- `filtered(using:)` of [OS] and `filter(using:)` of [MOS], which take an `NSPredicate`, and
  `sortedArray(using:)` of [OS] and `sort(using:)` of [MOS], which take `[NSSortDescriptor]`:
  the areas that take those classes, as `docs/spec/Foundation/NSArray.md` decides for the array
  members of the same names. No BACKLOG line names them yet.
- `NSOrderedCollectionDifference` and `NSOrderedCollectionDifferenceCalculationOptions`, which
  [OS] lists under comparing: types of their own, and no member that is an entry here takes or
  answers them.
- `NSFastEnumeration`'s requirement `countByEnumerating(with:objects:count:)`: an entry of
  `Foundation/Bridge`; here fast enumeration is reached only through `for`-`in` and
  `makeIterator()`.
- No Swift value type bridges to `NSOrderedSet`; no page names one, and there is no bridge to
  specify.
- `NSArray`, `NSSet`, `NSString`, `NSNumber`, `NSIndexSet` themselves: their own areas. Here they
  are members, arguments and results.

## Documented behavior

### What an ordered set holds

- D1. An ordered set is an ordered collection of distinct objects. The contents of an
  `NSOrderedSet` are fixed when it is made; an `NSMutableOrderedSet` can gain and lose members at
  any time and grows its storage as needed [OS], [MOS].
  The subclassing primitives are `count`, `object(at:)` and `index(of:)` for reading, plus
  `insert(_:at:)`, `removeObject(at:)` and `replaceObject(at:with:)` for mutation [OS], [MOS].
- D2. An ordered set is offered as an alternative to an array where the order matters and where
  testing membership must be quicker than an array's search [OS].
- D3. The capacity given to a mutable ordered set is only a hint: the new set still has no
  members, so the valid insertion indexes run from 0 to the current count, and inserting at an
  index above the count raises an exception [MOS]; `init(capacity:)` makes a set whose storage
  starts with room for that many members [MOSm].

### Creating

- D4. `init()` is a designated initializer of `NSOrderedSet` and of `NSMutableOrderedSet`; the
  initializer `init(objects:count:)` taking an optional pointer is designated for
  `NSOrderedSet`, and `init(capacity:)` for `NSMutableOrderedSet` [OSm], [MOSm].
- D5. `init(objects:count:)` makes a set of the first `count` objects of a C array, and an object
  that occurs more than once there is in the set once [OSm].
- D6. `init(array:)` makes a set of the array's objects, each repeated object once; the result may
  be another object than the one allocated [OSm]. `init(array:copyItems:)` does the same and,
  when the flag is `true`, puts copies of the objects in the set instead of the objects [OSm].
  `init(array:range:copyItems:)` takes only the objects in the range of the array [OSm].
- D7. `init(object:)` makes a set whose one member is the object [OSm].
- D8. `init(orderedSet:)` makes a set holding references to the objects of the given ordered set;
  the `copyItems:` form copies them when the flag is `true`, and the `range:copyItems:` form takes
  only the objects in the range [OSm].
- D9. `init(set:)` makes an ordered set of the members of a set, and `init(set:copyItems:)`
  copies them when the flag is `true` [OSm]. The order they get is not stated (C6).
- D10. By [Ov], `init(objects:)` and `init(arrayLiteral:)` both pass their arguments, as an
  array, to `init(array:)` (C7).

### Querying

- D11. `count` is the number of members [OSm].
- D12. `contains(_:)` says whether the object is present in the set [OSm]; `index(of:)` answers
  the index of the member equal to the object, or `NSNotFound` when no member is equal to it
  [OSm].
- D13. `firstObject` and `lastObject` are the first and the last member; both are optional [OSm].
- D14. `object(at:)` answers the member at an index, and an index at or above `count` raises a
  range exception; the subscript is the same as `object(at:)` [OSm].
- D15. `objects(at:)` answers the members at the given indexes, ordered by ascending index; a
  location outside the set raises a range exception [OSm].
- D16. `index(of:inSortedRange:options:usingComparator:)` searches a range of a set already
  sorted by the comparator. Without `.insertionIndex` it answers the index of a match, with
  `.firstEqual` or `.lastEqual` the index among equal members those options name, and
  `NSNotFound` if nothing matches; with `.insertionIndex` it answers where the object would have
  to be inserted to keep the order: a match's index as before, otherwise the index of the
  smallest greater member, or the end when the object is greater than all. With both
  `.lastEqual` and `.insertionIndex`, the simulator gives the
  position *after* the last match (3 in `b2_tens_insertion_last`, beside 2 in
  `b2_tens_last_equal`), contrary to the page's matching-index description. A range whose end is
  past `count` raises; on an unsorted set the result is undefined [OSm].

### Block searches

- D17. The block of each search and enumeration gets the member, its index in the set, and a
  pointer to a stop flag; setting the flag to `true` stops the walk, and the flag is only ever to
  be set to `true` inside the block [OSm].
- D18. By default the walk goes from the first member to the last; `.concurrent` and `.reverse`
  change that [OSm]. The `at:` forms walk only the members at the given indexes [OSm].
- D19. `index(ofObjectPassingTest:)`, `index(_:ofObjectPassingTest:)` and
  `index(ofObjectAt:options:passingTest:)` answer the index of a member the block passes, or
  `NSNotFound` when none passes [OSm].
- D20. The three `indexes` searches are declared to answer an `IndexSet`. Their pages describe
  the result as for the `index` searches: the index of a passing member, `NSNotFound` when none
  passes, and, for `indexes(options:ofObjectsPassingTest:)`, the last match when the options ask
  for reverse order [OSm]. The simulator contradicts that text. It returns all passing indexes,
  including in reverse order of traversal (`s5_indexes_reverse_b_and_d` gives [1, 3]), or an
  empty index set (`s5_indexes_none` and `s5_indexes_reverse_none`).

### Enumerating

- D21. `enumerateObjects(_:)`, `enumerateObjects(options:using:)` and
  `enumerateObjects(at:options:using:)` call the block for the members as D17 and D18 say [OSm].
- D22. `objectEnumerator()` answers an enumerator from the lowest index up, and
  `reverseObjectEnumerator()` one from the highest index down; a mutable ordered set must not be
  changed while one of them is in use [OSm].
- D23. By [Ov], `makeIterator()` answers an `NSFastEnumerationIterator` over the set; its page
  gives O(1) [OSm]. `underestimatedCount` is a value not above the number of elements, in O(1)
  [OSm].
- D24. `reversed` is an ordered set of the members in the opposite order [OSm]; its declaration
  carries `@NSCopying`.

### Comparing

- D25. `isEqual(to:)` is `true` when both sets have the same number of members, every member of
  each is in the other, and the members are in the same order [OSm].
- D26. `intersects(_:)` and `intersectsSet(_:)` are `true` when at least one member of the
  receiver is in the other collection [OSm]. Both `isSubset(of:)` are `true` when every member of
  the receiver is in the other collection [OSm]; the pages say nothing of order there.

### Sorting and converting

- D27. `sortedArray(comparator:)` and `sortedArray(options:usingComparator:)` answer an array of
  the members in ascending order by the comparator; the options ask for a concurrent or a stable
  sort [OSm].
- D28. `sort(comparator:)` and `sort(options:usingComparator:)` sort a mutable set by the
  comparator, and `sortRange(_:options:usingComparator:)` sorts only the members in the range
  [MOSm].
- D29. `array` is a view of the ordered set that behaves as an immutable array, and `set` one that
  behaves as an immutable set. Neither can change the ordered set, but a later change of the
  ordered set shows through them, since no copy is made [OSm]. The simulator differs for both
  Swift values. After adding d and removing a, the saved array still holds a, b, c
  (`a2_array_after_changes`) and the saved set still contains a and excludes d
  (`a2_set_after_changes`).

### Text

- D30. `description`, `description(withLocale:)` and `description(withLocale:indent:)` answer the
  contents formatted as a property list [OSm]. The locale is an `NSLocale`, an `NSDictionary` of
  options, or `nil` for no formatting; the indent level is a number of four-space steps [OSm].
- D31. The elements are described in order, first to last. A string element is used as it is; an
  element that has `description(withLocale:indent:)` is described by it, otherwise one that has
  `description(withLocale:)` by that, and otherwise by its `description` [OSm]. The simulator
  adds quotes around the string `a b` in `t1_description_immutable_nested` and around the empty
  string in `t5_empty_string_member`. It renders U+00E9 as `"\U00e9"` in `t5_non_ascii_member`.

### Changing a mutable set

- D32. `add(_:)` appends the object at the end unless it is already a member [MOSm].
  `add(_:count:)` appends `count` objects from a C array; the count must not be negative or
  exceed the array [MOSm]. `addObjects(from:)` appends each object of the array that is not
  already a member [MOSm].
- D33. `insert(_:at:)` with an `Int` puts the object at the index unless it is already a member,
  in which case nothing happens; the index must not exceed the count; the member at the index and
  those after it move up by one [MOSm]. `insert(_:at:)` with an `IndexSet` inserts the objects in
  turn, each at the matching location of the index set, every insertion seeing the effect of the
  earlier ones; the index set must have as many indexes as there are objects [MOSm].
- D34. `remove(_:)` removes the object [MOSm]. `removeObject(at:)` removes the member at an index
  within the set and moves the later members down by one [MOSm]. `removeObjects(at:)` removes the
  members at indexes that must lie within the set [MOSm]. `removeObjects(in:)` with an array
  removes each of its objects that is a member and ignores the others, relying on `hash` and
  `isEqual(_:)` of the array's objects [MOSm]; with a range it removes the members in the range,
  one by one with `removeObject(at:)` [MOSm]. `removeAllObjects()` empties the set [MOSm].
- D35. `replaceObject(at:with:)` puts the object in place of the member at an index within the
  set [MOSm]. `replaceObjects(at:with:)` pairs the indexes, in their order, with the objects, in
  theirs; there must be as many of each [MOSm]. `replaceObjects(in:with:count:)` puts `count`
  objects of a C array, in their order, in place of the members in the range; the count must not
  be negative or exceed the array [MOSm]. `setObject(_:at:)` appends the object when the index
  equals the count and otherwise replaces the member at the index [MOSm].
  The simulator qualifies this rule when the replacement is already present. Replacing a with
  c in a, b, c leaves all three in order with `replaceObject`, `setObject` and the subscript
  setter (`m11_replace_with_member_elsewhere`, `m14_set_object_member_elsewhere`,
  `m15_subscript_set_member_elsewhere`). When the replacement equals the member at the target
  index, `replaceObject` stores the new string (`m11_replace_with_equal_mutable_string`).
  Both bulk forms remove the selected member even when the replacement remains elsewhere.
  Starting with a, b, c, d,
  replacing b with d by index set leaves a, c, d (`m12_replace_objects_at_member_elsewhere`),
  and replacing a with c by range leaves b, c, d (`m13_replace_in_0_1_member_elsewhere`).
- D36. `moveObjects(at:to:)` first takes the members at the indexes out of the set, then inserts
  them at the target index counted in what remains [MOSm]. The page's example: the set a, b, c,
  d, e with the indexes 1 and 3 moved to 2 becomes a, c, b, d, e.
- D37. `exchangeObject(at:withObjectAt:)` swaps the members at the two indexes [MOSm].
- D38. `intersect(_:)` and `intersectSet(_:)` remove every member that is not in the other
  collection; `minus(_:)` and `minusSet(_:)` remove every member that is in it; `union(_:)` and
  `unionSet(_:)` add every object of it that is not a member [MOSm]. Where the added objects go
  is not stated (W1).

## Archiving

### What the sources say

- [OS] and [MOS] list `NSCoding` and `NSSecureCoding` among the conformances of both classes, and
  [OSc] and [MOSm] give `init(coder:)` of each (iOS 5.0) as a declaration with no text. No page
  says which keys an ordered set writes, in what order, under which class names, or what it
  answers when an archive does not hold what it expects. [NC] records the keyed form of the other
  collections as observed on the oracle: an `NSArray` archive holds one `NS.objects` array of
  references, an `NSSet` archive the same, an `NSDictionary` archive parallel `NS.keys` and
  `NS.objects` arrays, each object dictionary with a `$class` reference to a class dictionary
  whose `$classes` runs from the class through its ancestors to `NSObject`; and the same
  collections send each member to a recording coder under an indexed key `NS.object.<i>`
  ([NC] Y10a, Y18).
- [CL], the Linux Foundation's source, is the only text on the ordered set's coding. There both
  classes report secure coding support (the mutable class inherits it); `encode(with:)` requires a
  keyed coder (otherwise the process ends) and writes each member, in index order from 0, under
  the key `NS.object.<i>`; `init(coder:)` of both classes reads members through the helper shared
  with `NSSet`, which for an ordered set does not take the whole-array key `NS.objects` from a
  keyed unarchiver but reads `NS.object.0`, `NS.object.1`, ... asking `containsValue(forKey:)`
  before each `decodeObject(forKey:)` and stopping at the first index absent; it then builds the
  set with `init(array:)`, so a repeated member is kept once. [CL] is another implementation of the
  same API and not the oracle's; each of its facts is taken as a candidate only, and an item below
  asks the oracle for it.

### Means of observation of archives

- **Foundation alone.** An archive probe imports `Foundation` and `ProbeKit` and no other module:
  not `CoreFoundation`, `ObjectiveC` or `Darwin`. It calls no `CF` function and compares with
  no `kCF` constant; every fact below is read through Foundation's public API on the values the
  property-list reader returns. A probe written earlier that imported `CoreFoundation` (to ask
  `CFGetTypeID` whether a number is a `CFBoolean`) is rewritten this way, records the same facts,
  and is answered anew by the oracle; its earlier golden does not stand for the rewritten probe.
- An archive is made with `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding:)`
  unless the item names `NSKeyedArchiver(requiringSecureCoding:)` and `outputFormat`; it is read
  with `PropertyListSerialization.propertyList(from:options:format:)` and recorded as Swift values
  only: `$archiver`, `$version`, the sorted keys of `$top`, the count of `$objects`, the sorted keys
  of the root dictionary, the value of each key of the root other than `$class` resolved through
  the table (a reference as the leaf it reaches, a list of references as the list of leaves in
  the archive's order, never sorted, since the order is what is asked), and `$classname` and
  `$classes` of the class dictionary `$class` reaches.
- **A reference (UID).** The value is wrapped in a one-element array and written back with
  `PropertyListSerialization.data(fromPropertyList:format: .xml, options: 0)`; the text, decoded as
  UTF-8, holds a `dict` whose only key is `CF$UID` and whose `integer` element gives the number
  ([CFP]: the validity check admits a UID and the XML writer spells it so). A value whose
  write-back holds no such dictionary is not a reference. A value the reader hands back as an
  ordinary one-key dictionary `["CF$UID": n]` is read as the same reference `n`. The raw UID
  numbers are recorded only where the item asks; otherwise only what they reach.
- **The kind of a leaf.** A leaf is written back the same way and recorded by the first element
  inside the outer `array`: `string` with the text; `integer` with `intValue`; `real` with
  `doubleValue`; `true` or `false` as a Boolean ([PL] uses the same means). Neither `objCType`
  nor `===` with `NSNumber(value: true)` decides a Boolean, since `NSNumber(value: Int8(1))`
  shares the Boolean's `objCType` ([PL]). Leaves are short ASCII strings and small integers.
- **What the target must give.** On the target the same calls must answer as on the oracle: the
  reader returns for a UID a value the XML writer accepts and spells as above (the writer
  accepting a UID is the point a probe depends on), `NSKeyedArchiveRootObjectKey` is `"root"`,
  and the writer spells a Boolean `true`/`false` and an integer and a real by their elements.
  Whatever of the reader, the XML writer or `NSKeyedUnarchiver` the rewritten probes need and the
  target lacks is implemented in this item.
- A recording coder is the `NSCoder` subclass of [NC] Y10a and Y18 (keyed, `requiresSecureCoding`
  `false`, logging method, key, and the kind of object or the scalar), driven by calling
  `encode(with:)` on the set and then `init(coder:)` of the class with the log replayed.
- A decoded set is recorded as its members in index order, converted as under "Means of
  observation", and its class through `isKind(of:)` with `NSOrderedSet` and `NSMutableOrderedSet`
  and through `is NSArray` and `is NSSet`. A thrown error is recorded as domain and code;
  `localizedDescription` only where the item asks for it.
- A call that may end the process runs alone in its probe.

### Y: archiving, unspecified by the sources

The questions below describe the inputs and candidate answers. See “Oracle answers of archiving”
for the public observations and “Not probed” for the remaining questions.

- Y1. The keyed form of an `NSOrderedSet(array: ["c", "a", "b"])` archived with secure coding off,
  binary: `$archiver`, `$version`, `$top` keys; the keys of the root dictionary; which of these
  holds the members — one array of references under `NS.objects` in the set's order (as [NC]
  records for `NSArray` and `NSSet`), indexed keys `NS.object.0`, `NS.object.1`, `NS.object.2`
  (as [CL] writes), or another key; the members resolved in that order (`c, a, b` or another
  order); the count of `$objects` and the order of the leaves in it; `$classname` and `$classes`
  (`NSOrderedSet`, `NSObject`, or a list with another name).
- Y2. The same for `NSMutableOrderedSet(array: ["c", "a", "b"])`: the same layout or another;
  `$classname` and `$classes` (`NSMutableOrderedSet`, `NSOrderedSet`, `NSObject`, or the class of
  Y1, as [NC] Y17 records the mutable array and dictionary keeping their mutable names).
- Y3. The empty set of each class: whether the member key is present with an empty list or
  absent; the count of `$objects`; the class dictionary.
- Y4. Members of mixed kinds, `[1, "a", 2.5, true]` as `NSNumber`s and a string, in one ordered
  set: the leaves in order and their property-list types (integer, real, string, boolean); and
  `[1, "1"]`, whose members are distinct: two leaves or one. A second mixed input uses an integer distinct
  from the Boolean so the probe can observe both storage types if the original inputs collapse
  under numeric equality.
- Y5. Y1 written with `outputFormat = .xml` on `NSKeyedArchiver(requiringSecureCoding: false)`
  and finished: the format the reader reports and the same records as Y1.
- Y6. Shared objects: one `NSMutableString` instance `s` with the text `"x"` as the only member of
  an ordered set that is the first element of the root `NSArray` `[set, s]`: whether the archive
  holds one leaf or object for `s` (one reference reached from both places, recorded as whether
  the two resolved UIDs are equal) and the count of `$objects`.
- Y7. The calls `encode(with:)` makes on a recording coder for `["c", "a", "b"]` and for the empty
  set of each class: for each call the method, the key and the kind of object, in order — one
  `encode(_:forKey:)` per member under `NS.object.<i>` from 0 up, one array under `NS.objects`,
  or other calls (a count, a class name).
- Y8. The calls `init(coder:)` of each class makes when the log of Y7 is replayed: which keys it
  asks `containsValue(forKey:)` and `decodeObject(forKey:)` for and in what order (whether it
  stops at the first absent index, as [CL] does); the members of the result in order and its class
  (whether `NSOrderedSet.init(coder:)` on the log of a mutable set gives a mutable set).
- Y9. Round trip with secure coding on: `archivedData(withRootObject:requiringSecureCoding: true)`
  of `NSOrderedSet(array: ["c", "a", "b"])` and of `NSMutableOrderedSet` with the same members
  (whether it throws), then `unarchivedObject(ofClasses: [NSOrderedSet.self, NSString.self],
  from:)`: the members in order; whether the result of each is `NSMutableOrderedSet`; and for the
  mutable one whether a cast `as? NSMutableOrderedSet` succeeds and an `add("d")` on it gives four
  members (mutability survives or not).
- Y10. The mutable archive of Y9 read with `unarchivedObject(ofClass: NSOrderedSet.self, from:)`
  alone and with `ofClasses: [NSMutableOrderedSet.self, NSString.self]`, and the immutable
  archive read with `ofClasses: [NSMutableOrderedSet.self, NSString.self]`: each result (members,
  mutability) or `nil` with the thrown domain and code (whether a class missing from the allowed
  list, or present only as the subclass or only as the superclass, is refused, and with which
  code; [NC] S10 records 4864 for a refused member class).
- Y11. Secure reads that omit the member classes: the archive of Y9 read with
  `ofClasses: [NSOrderedSet.self]` only: the result, or `nil` and the domain and code; and an
  ordered set of `NSNumber`s `[3, 1, 2]` read with `[NSOrderedSet.self, NSString.self]`.
- Y12. Order and size: 20 numbers inserted in the scrambled order `7, 3, 19, 0, 12, 5, 16, 1, 9,
  14, 2, 18, 6, 11, 4, 17, 8, 13, 10, 15` into a mutable set, then archived (secure coding on),
  decoded with `[NSMutableOrderedSet.self, NSNumber.self]`: the members in order and `isEqual` of
  result and input; and the members as the archive's member key lists them.
- Y13. `supportsSecureCoding` of both classes, read as `NSOrderedSet.supportsSecureCoding` and
  `NSMutableOrderedSet.supportsSecureCoding` (both `true`, as [CL] has, or another value).
- Y14. Round trip with secure coding off: `archivedData(withRootObject:requiringSecureCoding:
  false)` read by `NSKeyedUnarchiver(forReadingFrom:)` with `requiresSecureCoding` set to `false`
  and `decodeObject(forKey: NSKeyedArchiveRootObjectKey)`: members, class of the result, for an
  ordered set holding an `NSArray` `[1, 2]`, an `NSOrderedSet` `["x"]` and the string `"y"`
  (nested collections decode with their own classes or not).
- Y15. Archives edited as in [NC] Y19 (the binary archive of Y1 read as a mutable property list,
  edited, written back as XML, read with `ofClasses: [NSOrderedSet.self, NSString.self]`):
  (a) the second member reference made equal to the first (a repeated member: whether the
  result has two members or three, and in what order); (b) the member key emptied; (c) the
  member key removed from the root; (d) a member reference replaced by UID 0 (`$null`). For each:
  members in order, or `nil` with domain and code. The edits apply to whichever member key Y1
  finds. With indexed keys, emptying and removing the member field both remove all indexed
  entries.
- Y16. A recording coder with `allowsKeyedCoding` `false` handed to `encode(with:)` of an ordered
  set `["a"]`: see the observed precondition under “Ended the process”. The keyed boundary
  probes log the calls for an immutable and a mutable singleton.
- Y17. The means itself, as a control without an ordered set: the write-back of a one-element
  array holding each of `NSNumber(value: true)`, `NSNumber(value: false)`, `NSNumber(value: 1)`,
  `NSNumber(value: Int8(1))`, `NSNumber(value: 2.5)` and the string `"a"`: the element name and
  its text for each (`true`, `false`, `integer` 1, `integer` 1 or `true` for the `Int8`, `real`
  2.5, `string` a); and the `$top` `root` value of the archive of Y1 written back the same way:
  whether the write succeeds, and if so the key (`CF$UID` or another) and the number, or the
  thrown domain and code (a refusal would leave the description form of [CFP] as the only
  Foundation-alone means: Unspecified: confirm with a probe).

### Oracle answers of archiving

The answers below are those of the earlier probes, some of which imported `CoreFoundation` to
read a Boolean. The probes rewritten under "Foundation alone" ask the same questions and need
goldens of their own; until the oracle answers them, a fact below that only such a probe
recorded (the Boolean leaf of Y4 above all) stands as the earlier observation, not as the answer
of the rewritten probe. The Y17 scalar and UID write-back controls also await oracle answers.

- Y1–Y2 (`y1_immutable_binary`, `y2_mutable_binary`). The binary envelope names
  `NSKeyedArchiver`, has version 100000 and has one top-level key, `root`. The six object-table
  entries are `$null`, the root dictionary, the string leaves `c`, `a`, `b` in that order, and
  the class dictionary. The root has `$class` and three member references under `NS.object.0`
  through `NS.object.2`. The immutable class hierarchy is `NSOrderedSet`, `NSObject`. The mutable
  hierarchy starts with `NSMutableOrderedSet` followed by the same two names. `$classname` is
  the first name of the respective hierarchy.
- Y3 (`y3_immutable_empty`, `y3_mutable_empty`). Each root has only `$class`. The three table
  entries are `$null`, the root dictionary and the corresponding class dictionary.
- Y4 (`y4_distinct_numeric_leaves`, `y4_mixed_leaves`, `y4_number_and_string`). The first archive
  preserves the integer 7, string `a`, real 2.5 and Boolean true as distinct leaves in that order.
  In the second, integer 1 comes before the equivalent Boolean, so the leaves are integer 1,
  string `a` and real 2.5. Integer 1 and string `1` are separate leaves in the third.
- Y5 (`y5_xml`). The reader reports XML and the same envelope, member layout and class as Y1.
- Y6 (`y6_shared_reference`). The ordered-set field and the outer array share the reference to
  the mutable string. The table contains seven entries.
- Y7–Y8 (`y7_{immutable,mutable,immutable_empty,mutable_empty}` and
  `y8_{immutable_replay,mutable_replay,immutable_from_mutable_log}`). Both classes make one keyed
  object encode call per member in numerical index order. An empty set makes no calls. Each
  replay alternates a presence check and an object decode starting at index zero and ends on the
  first absent key. The resulting set has the mutability of the initializer's class.
- Y9–Y11 (`y9_{secure_immutable,secure_mutable}`, `y10_{mutable_base_only,mutable_subclass,immutable_subclass}`,
  `y11_{omit_string,omit_number}`). Both roots round trip with their original order and
  mutability. The mutable result accepts another member. Either public ordered-set class in the
  root allowlist admits either archived ordered-set class in the tested reads. Direct string
  and number leaves decode when their classes are omitted.
- Y12 (`y12_scrambled_numbers`). Twenty indexed numeric references preserve insertion order in
  the 23-entry table and decode to an equal mutable ordered set.
- Y13 (`y13_secure_support`). Both classes report secure coding support.
- Y14 (`y14_insecure_nested`). The insecure read preserves the inner array, inner ordered set
  and string in index order.
- Y15 (`y15_{duplicate,empty,missing,null}`). Each edited XML archive throws Cocoa error 4864.
  The record contains no diagnostic locating the failure within archive parsing or set decoding.
- Y16 (`y16_keyed_immutable_singleton`, `y16_keyed_mutable_singleton`). Each keyed singleton
  writes one object under `NS.object.0`. See “Ended the process” for the unkeyed encoding case.

### Not probed

- Read a valid binary archive with a gap followed by another indexed field, or with all indexed
  fields removed and the original table left intact. The edited XML results do not establish
  how numbered keys are scanned in these cases.
- Replay duplicate members or a present key returning nil directly through a recording coder,
  and decode a valid binary archive with a repeated or null member reference. The edited XML
  records give no stage for the errors.
- Decode with a recording coder whose `allowsKeyedCoding` is false. Y16 exercises encoding.
- Securely decode custom member and ordered-set subclasses with different allowlists. The
  recorded class equivalence covers the two public ordered-set classes.

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- **Record Swift values only.** `Bool`, `Int`, `String`, `Double`, and arrays of them. Never hand
  an `NSOrderedSet`, an `NSString`, an `NSNumber`, an `IndexSet`, an `NSRange`, a
  `Set<AnyHashable>` or a value of type `Any` to the recorder. A member is recorded by converting
  it in the probe: `as? String` for a string, `(x as? NSNumber)?.intValue` for a number; an
  ordered set is recorded as the array of its members converted so, in the order `object(at:)`
  reads them for indexes 0 up to `count - 1`, except where the item is about another way of
  reading them.
- **Members.** Where order is recorded, members are short ASCII strings (`"a"`, `"b"`, ...) or
  small integers, placed by the probe in a fixed order. For Swift sets the probes sort the
  result or compare it to the same argument's iteration order within the run
  (`c6_set_order_matches_for_in`, `w1_unionset_order`).
- **`NSNotFound`** is often recorded as a Boolean alongside the index.
- **Hash values** are compared for equality in V5. `v5_hash_by_size` also records the numeric
  hash for three sizes.
- **Identity** is observed with `===` on two `AnyObject`s that are both alive at that point; every
  object whose identity matters is kept in a constant to the end of the probe. Where an item asks
  which of two equal objects the set holds, the two are `NSMutableString`s of the same text, or
  two instances of the probe's own class, and the answer is the pair of `Bool`s "is the first",
  "is the second".
- **The probe's own classes.** A member class of the probe is a `final class` inheriting from
  `NSObject`, with `isEqual(_:)` and `hash` overridden to compare and hash one stored integer;
  where an item copies members it adopts `NSCopying`, keeps a count of its `copy(with:)` calls in
  the instance, and answers a new instance from `copy(with:)`. No probe records the name of such a
  class.
- **Class and mutability** of a result are recorded only through `isKind(of:)` or `is` with
  `NSOrderedSet`, `NSMutableOrderedSet`, `NSArray`, `NSMutableArray`, `NSSet` or `NSMutableSet`,
  never through `type(of:)` or a class name, which can give private class names.
- **Blocks.** Sequential probes can record the order of calls. Concurrent probes check a
  passing index (`s7_concurrent_index`), or count calls and collect indexes with synchronization
  (`s7_concurrent_indexes`, `e2_enumerate_concurrent`). They do not depend on scheduling.
- **Comparators** compare the members as the probe's strings or numbers; a comparator that makes
  distinct members compare equal (for stability and the binary-search options) compares by a
  derived key the probe states, such as an integer divided by 10.
- **C arrays** for `init(objects:count:)`, `add(_:count:)` and `replaceObjects(in:with:count:)`
  are Swift arrays of `AnyObject` passed with `withUnsafeBufferPointer`, the pointer used only
  inside the closure.
- **Text** is recorded as the string, and also as the array of its UTF-16 code units where an item
  involves white space or anything outside ASCII; text outside ASCII is written in the probe with
  `\u{...}` escapes. If the first run shows a part that changes between runs (an address), the
  probe is changed by an oracle re-run to record the text with each `0x` followed by hexadecimal
  digits replaced by `0x?`; nothing else is rewritten.
- **Locales** are passed explicitly (`Locale(identifier: "en_US_POSIX")`, `"de_DE"`, or `nil`);
  nothing depends on the user's locale.
- **Process termination.** Each potentially fatal call ran in isolation. "Ended the process"
  records the inputs, the precondition and nearby valid cases. "Not probed" lists the
  documented exceptions omitted from the run.
- **Building on Linux.** A baseline probe is built on Linux against the toolchain's Foundation.
  Members that module may lack or spell differently are found by building, not from this memo.
- An item is a group for reference, not one behavior. Each case an item lists (one input, one
  member on one kind of receiver) is a behavior with an answer of its own, and a probe of its own.

## Unspecified behavior resolved by public probes

### K: what the compiler decides

- K1. Both empty initializers compile (`k1_init_immutable`, `k1_init_mutable`).
- K2. `init(objects:count:)` accepts a nonoptional `UnsafePointer<AnyObject>` on both classes
  (`k2_objects_count_nonoptional_immutable`, `k2_objects_count_nonoptional_mutable`) and an
  optional pointer on `NSOrderedSet` (`k2_objects_count_optional_immutable`).
- K3. The mutable class accepts array, single object, variadic, ordered set and set initializers
  (`k3_mutable_init_array`, `k3_mutable_init_object`, `k3_mutable_init_objects`,
  `k3_mutable_init_orderedset`, `k3_mutable_init_set`) and a literal (`k3_mutable_literal`).
- K4. Both classes satisfy `SendableMetatype` (`k4_sendablemetatype_immutable`,
  `compile_NSMutableOrderedSet_conforms_sendablemetatype`). The compiler refused both
  `Sendable` requirements (see "Refused by the oracle's build").
- K5. Assignment through a mutable subscript compiles (`k5_mutable_subscript_setter`).
- K6. The short predicate searches compile (`k6_index_ofobjectpassingtest_short`,
  `k6_indexes_ofobjectspassingtest_short`). Options can be omitted for indexed enumeration,
  binary search, sorted arrays and both mutable sorts (`k6_enumerate_at_default_options`,
  `k6_index_of_default_options`, `k6_sortedarray_default_options`, `k6_sort_default_options`,
  `k6_sortrange_default_options`).
- K7. Assigning a loop element to `Any` and mapping the identity function compile
  (`k7_for_in_element_any`, `k7_map_identity`).
- K8. Forced casts of `NSSet` to `Set<AnyHashable>` work for subset and union
  (`k8_nsset_forced_cast_issubset`, `k8_nsset_forced_cast_unionset`). The subset call using
  `as` was refused (see below). `NSIndexSet as IndexSet` compiles (`k8_nsindexset_as_cast`),
  as do literals for the three calls (`k8_array_literal_indexset`, `k8_array_literal_issubset`,
  `k8_array_literal_unionset`).
- K9. Equality compiles for two immutable sets and for mixed mutability
  (`k9_equal_two_immutable`, `k9_equal_immutable_mutable`). So do `Set<NSOrderedSet>` and
  `AnyHashable(s)` (`k9_swift_set_of_ordered_sets`, `k9_anyhashable`).
- K10. With a subclass providing `count`, `object(at:)` and `index(of:)` for `p, q, r`,
  the endpoints are `p` and `r`, membership succeeds for `q` and fails for `z`, and the array
  contains all three in order (`k10_subclass_primitives`).

### C: creating

- C1. Both empty initializers give count zero and nil endpoints. Only the mutable instance
  passes the mutable class check (`c1_immutable_empty`, `c1_mutable_empty`).
- C2. `a, b, a, c` gives `a, b, c` (`c2_array_duplicates`). Of two equal mutable strings the
  first is retained (`c2_array_which_object_kept`). Empty input gives zero (`c2_array_empty`).
- C3. With `copyItems: true` each of two instances is copied once and the two stored objects
  differ from the originals. With `false` neither is copied and both identities are preserved
  (`c3_array_copyitems_true`, `c3_array_copyitems_false`). One instance supplied twice is
  copied twice and yields one member (`c3_array_copyitems_dup_instance`).
- C4. Range (1, 2) selects `b, c` from `a, b, c, d` and only those positions receive copy calls
  (`c4_array_range_1_2`, `c4_array_range_with_copy`). Both (2, 0) and (4, 0) are empty
  (`c4_array_range_2_0`, `c4_array_range_4_0`). See "Ended the process" for (3, 2).
- C5. `init(orderedSet:)` creates a distinct object from an immutable source and the result
  still has two members after a mutable source gains a third (`c5_orderedset_immutable_identity`,
  `c5_orderedset_source_changes_later`). Copy counts and identities follow C3 for two distinct
  instances (`c5_orderedset_copyitems_true`, `c5_orderedset_copyitems_false`). The ranges
  in C4 give the same members (`c5_orderedset_range_1_2`, `c5_orderedset_range_2_0`,
  `c5_orderedset_range_4_0`). Range (3, 2) ended the process.
- C6. The Swift set of `a, b, c` gives three members sorting to `a, b, c`
  (`c6_set_count_and_sorted`). For five strings the order matches Swift set iteration
  (`c6_set_order_matches_for_in`). Two instances receive one copy call each with the flag on
  and zero with it off (`c6_set_copyitems_true`, `c6_set_copyitems_false`).
- C7. The variadic initializer and literal both give `a, b` from `a, b, a`, matching array
  initialization (`c7_objects_variadic`, `c7_literal`). The empty literal has count zero
  (`c7_literal_empty`).
- C8. For the buffer `a, b, a`, counts 2 and 3 both yield `a, b` (`c8_objects_count_2`,
  `c8_objects_count_3`). Count zero works with the buffer or a nil pointer
  (`c8_objects_count_0`, `c8_objects_count_nil_pointer`).
- C9. Capacities 0, 10 and 100000 give count zero initially and three after three additions
  (`c9_capacity_0`, `c9_capacity_10`, `c9_capacity_100000`). Negative capacity ended the process.
- C10. The inherited initializers produce mutable instances with `z` last after adding it
  (`c10_mutable_class_init_array`, `c10_mutable_class_init_object`, `c10_mutable_class_init_objects`,
  `c10_mutable_class_init_orderedset`, `c10_mutable_class_init_set`).
- C11. Of the `NSNumber` objects for 1, 1.0 and true, only the first remains
  (`c11_numbers_equal_across_types`). The string `"1"` and number 1 give two members
  (`c11_string_and_number`).

### Q: querying

- Q1. On `a, b, c` the count is 3 and an equal mutable string finds `b`. A number and a
  missing string fail membership (`q1_count`, `q1_contains_equal_mutable_string`,
  `q1_contains_number_in_strings`, `q1_contains_absent`).
- Q2. Both `c` and an equal mutable string give index 2 (`q2_index_of_member`,
  `q2_index_of_equal_mutable_string`). A miss gives `NSNotFound`, including on an empty set
  (`q2_index_of_absent`, `q2_index_of_in_empty`).
- Q3. The endpoints are `a` and `c` for three members, both the member itself for one, and
  both nil for zero (`q3_first_last_three`, `q3_first_last_one_identity`, `q3_first_last_empty`).
- Q4. `object(at:)` and subscripting both give `a` and `c` at the ends of `a, b, c`
  (`q4_object_at_ends`, `q4_subscript_ends`). Both return the same object at index 1 of a
  two-member set (`q4_object_at_identity`).
- Q5. Indexes supplied as [2, 0] give `a, c` in ascending index order. Empty and full selections
  give an empty array and `a, b, c, d` (`q5_objects_at_reversed_pair`, `q5_objects_at_empty`,
  `q5_objects_at_all`).
- Q6. After appending `x` to a mutable string member `a` in `a, b`, neither `a` nor `ax`
  passes membership, and `index(of: "ax")` gives `NSNotFound` (`q6_mutated_member_contains_old_text`,
  `q6_mutated_member_contains_new_text`, `q6_mutated_member_index_of_new_text`).

### B: binary search

- B1. Searching `1, 3, 5, 7` finds 5 at index 2 and returns `NSNotFound` for 4
  (`b1_hit_5`, `b1_miss_4`). Insertion indexes for 0, 4 and 8 are 0, 2 and 4
  (`b1_insertion_0`, `b1_insertion_4`, `b1_insertion_8`).
- B2. Searching `11, 12, 13, 21` for 12 by tens gives 2 with no options or insertion alone
  (`b2_tens_no_options`, `b2_tens_insertion_only`). First equal gives 0 either way
  (`b2_tens_first_equal`, `b2_tens_insertion_first`). Last equal gives 2 for lookup and 3
  for insertion (`b2_tens_last_equal`, `b2_tens_insertion_last`, D16).
- B3. In range (1, 2) of B1, 3 and 5 retain indexes 1 and 2. Searching for 7 misses and
  insertion gives 3 (`b3_range_1_2_find_3`, `b3_range_1_2_find_5`, `b3_range_1_2_find_7`,
  `b3_range_1_2_insertion_7`). Empty ranges miss and give their start for insertion
  (`b3_range_2_0_find_5`, `b3_range_2_0_insertion_5`, `b3_empty_set`, `b3_empty_set_insertion`).
- B4. Combining both equality options ended the process. The individual options work in B2.

### S: block searches

- S1. On `a, b, c, d`, finding `c` takes three calls and gives 2. A miss takes four calls.
  Empty input takes none. Both misses give `NSNotFound` (`s1_found_c`, `s1_none_pass`,
  `s1_empty_set`).
- S2. The block visits indexes 0 through 3 forward and 3 through 0 in reverse
  (`s2_seen_forward`, `s2_seen_reverse`). When `b` and `c` pass, the first match is 1 forward
  and 2 in reverse (`s2_forward_two_pass`, `s2_reverse_two_pass`).
- S3. Setting stop at index 1 ends the search after two calls. Returning true there gives 1,
  returning false gives `NSNotFound` (`s3_stop_and_true`, `s3_stop_and_false`).
- S4. Selecting [1, 3] visits those original indexes, or [3, 1] in reverse. Matching `d`
  gives 3 (`s4_at_1_3_none`, `s4_at_1_3_reverse`, `s4_at_1_3_pass_d`). An empty selection
  makes no calls and gives `NSNotFound` (`s4_at_empty`).
- S5. Matching `b` and `d` gives [1, 3] in either direction and when selecting [0, 1, 3]
  (`s5_indexes_b_and_d`, `s5_indexes_reverse_b_and_d`, `s5_indexes_at_0_1_3`). A miss gives
  an empty index set in both directions (`s5_indexes_none`, `s5_indexes_reverse_none`, D20).
- S6. Passing everything and setting stop at 1 includes that match, giving [0, 1]
  (`s6_indexes_stop_after_pass`).
- S7. With `.concurrent` over `0..<100`, the single result satisfies the predicate for a
  positive multiple of three (`s7_concurrent_index`). Searching for all multiples including
  zero makes 100 calls and returns 0, 3, …, 99 (`s7_concurrent_indexes`).
- S8. All three indexed forms visit [1, 3] on four members (`s8_enumerate_at_last`,
  `s8_index_at_last`, `s8_indexes_at_last`). Using [1, 10] ended each process.

### E: enumerating

- E1. The block gets `a, b, c` at indexes 0, 1, 2. Stopping at 1 takes two calls. Empty
  input makes none (`e1_enumerate_all`, `e1_enumerate_stop`, `e1_enumerate_empty`).
- E2. Reverse visits [2, 1, 0] (`e2_enumerate_reverse`). Concurrent enumeration of 50 members
  records each index once (`e2_enumerate_concurrent`).
- E3. Selecting [0, 2] visits [0, 2] forward and [2, 0] in reverse. An empty selection
  makes no calls (`e3_enumerate_at_0_2`, `e3_enumerate_at_0_2_reverse`, `e3_enumerate_at_empty`).
- E4. Enumerators give `a, b, c` forward and `c, b, a` backward, then keep returning nil
  (`e4_object_enumerator`, `e4_reverse_enumerator`). Empty enumerators start at nil
  (`e4_empty_enumerator`, `e4_reverse_empty`). `allObjects` gives the full sequence on a
  fresh enumerator and `b, c` after taking `a` (`e4_allobjects_fresh`, `e4_allobjects_after_next`).
- E5. `for` and `makeIterator()` yield `a, b, c` (`e5_for_in`, `e5_make_iterator`).
  `underestimatedCount` matches counts 0, 1 and 3 (`e5_underestimated_count_0`,
  `e5_underestimated_count_1`, `e5_underestimated_count_3`).
- E6. Changing the receiver in the first forward block affects later calls. Replacing
  `b` by `z` changes the next value (`e6_replace_inside_enumerate`), and removing the last
  member shortens the walk (`e6_remove_inside_enumerate`). Appending `z` to `a, b` gives
  `a, b, a` (`e6_add_inside_enumerate`). Appending `x, y` to `a, b, c` gives `a, b, c, x, a`
  at indexes 0 through 4 (`e6_add_two_inside_enumerate`).
  With `objectEnumerator()`, the walk still yields the original sequence after an append
  or replacement between calls (`e6_add_between_next`, `e6_replace_between_next`), despite
  D22's warning. A `for` loop also sees only the original pair after the append
  (`e6_add_inside_for_in`).

### R: reversed

- R1. Reversing `a, b, c` gives `c, b, a` and reversing an empty set gives count zero
  (`r1_reversed_three`, `r1_reversed_empty`). Neither receiver kind gives a mutable result
  (`r1_reversed_kind_immutable`, `r1_reversed_kind_mutable`).
- R2. After appending `c` to `a, b`, the previously reversed set still has count 2
  (`r2_reversed_live_or_copy`).
- R3. Reversing twice gives an equal set (`r3_reversed_twice_equal`). Two reads of
  `reversed` on the same immutable set give distinct objects (`r3_reversed_twice_identity`).

### V: comparing

- V1. Equal sequences compare equal across mutability in both directions and two empty sets
  compare equal (`v1_equal_immutable_mutable`, `v1_equal_mutable_immutable`, `v1_equal_two_empty`).
  Changing the order or length breaks equality (`v1_equal_other_order`, `v1_equal_longer`).
- V2. `isEqual(_:)` and `==` agree for mixed mutability and for reordered members
  (`v2_isequal_object_immutable_mutable`, `v2_isequal_object_other_order`). An array and a
  set holding the same members both fail `isEqual(_:)` (`v2_isequal_array`, `v2_isequal_set`).
- V3. For `a, b`, sharing `b` gives true with an ordered or Swift set (`v3_intersects_overlap`,
  `v3_intersectsset_overlap`). Disjoint or empty arguments give false (`v3_intersects_disjoint`,
  `v3_intersectsset_disjoint`, `v3_intersects_empty_argument`, `v3_intersectsset_empty`).
- V4. `b, a` is a subset of `a, b, c` and `a, d` fails that test (`v4_subset_other_order`,
  `v4_subset_not`). Two empty sets satisfy the test (`v4_subset_empty_of_empty`). For `a, b`
  the Swift set of `a, b, c` passes and an empty Swift set fails (`v4_subset_of_swift_set`,
  `v4_subset_of_empty_swift_set`).
- V5. Hashes are 2, 3 and 5 for sets of those sizes (`v5_hash_by_size`). They agree across
  mutability and reordering (`v5_hash_immutable_mutable`, `v5_hash_other_order`), differ
  between zero and one member (`v5_hash_empty_and_one`) and change after an addition
  (`v5_hash_changes_after_add`). The Swift `hashValue` agrees with `hash`
  (`v5_hashvalue_equals_hash`).
- V6. Equal immutable and mutable instances occupy one slot in a Swift `Set<NSOrderedSet>`
  (`v6_swift_set_of_both`).

### A: the array and set views

- A1. For `a, b, c`, `array` preserves that order (`a1_array`). The Swift set has count 3
  and sorts to `a, b, c` (`a1_set`). Both counts are zero for an empty ordered set
  (`a1_empty_array_and_set`).
- A2. Read `m.array` or `m.set` from a mutable ordered set containing `a, b, c`, then call
  `m.add("d")` and `m.removeObject(at: 0)`. Both saved values have count 3. The array still
  reads `a, b, c` (`a2_array_after_changes`). The set answers false for `contains("d")` and
  true for `contains("a")` (`a2_set_after_changes`). Both behave as snapshots (D29).
- A3. For a mutable ordered set holding `a, b`, bridging `m.array` to `NSArray` and `m.set` to
  `NSSet` gives false for both mutable subclass checks (`a3_array_view_kind`,
  `a3_set_view_kind`). Two reads of `m.array as NSArray` give distinct objects
  (`a3_array_view_identity`).

### O: sorting

- O1. Sorting `c, a, b` returns `a, b, c` and leaves the receiver unchanged (`o1_sortedarray`).
  Treating all keys as equal gives `c, a, b` (`o1_sortedarray_equal_keys`).
- O2. Stable sorting `21, 13, 11, 22` by tens gives `13, 11, 21, 22` (`o2_sortedarray_stable`).
  Concurrent sorting by value gives `2, 7, 9, 40` (`o2_sortedarray_concurrent`).
- O3. Mutable sorting gives `a, b, c` from `c, a, b` and leaves empty input empty
  (`o3_sort_strings`, `o3_sort_empty`). Stable sorting gives the same order as O2 (`o3_sort_stable`).
- O4. Sorting range (1, 2) of `d, c, b, a` gives `d, b, c, a`. The full range gives
  `a, b, c, d` and (2, 0) leaves the input unchanged (`o4_sortrange_1_2`, `o4_sortrange_0_4`,
  `o4_sortrange_2_0`). Range (3, 2) ended the process.
- O5. A comparator always returning `.orderedAscending` preserves all three members of
  `c, a, b`. The probe sorts the result separately to check membership, so the resulting
  order is unknown (`o5_inconsistent_comparator`).

### T: text

- T1. Both classes use `{(` and `)}` on separate lines even for empty input. Members occupy
  indented lines with commas between them (`t1_description_immutable_empty`,
  `t1_description_mutable_empty`, `t1_description_immutable_two`, `t1_description_mutable_two`).
  A nested array gets its own parentheses and `a b` is quoted (`t1_description_immutable_nested`,
  `t1_description_mutable_nested`). The records below include the exact whitespace.
- T2. The number 1.5 appears as `1.5` for nil and `en_US_POSIX` and as `1,5` for `de_DE`
  (`t2_description_locale_nil`, `t2_description_locale_posix`, `t2_description_locale_german`).
- T3. Indents 0, 1 and 2 add four spaces per level on each line
  (`t3_description_indent_0`, `t3_description_indent_1`, `t3_description_indent_2`).
  At 100, 101 and −1 the delimiters have 400 leading spaces and the sole member has 404
  (`t3_description_indent_100`, `t3_description_indent_101`, `t3_description_indent_neg1`).
- T4. For `a, b`, debug description, `String(describing:)` and interpolation all match
  `description` (`t4_debug_description_equal`, `t4_string_describing_equal`, `t4_interpolation_equal`).
- T5. U+00E9 appears as `"\U00e9"` and the empty string as `""` (`t5_non_ascii_member`,
  `t5_empty_string_member`, D31).

### M: changing a mutable set

- M1. Adding `d` appends it to `a, b, c`, adding `b` leaves the sequence unchanged, and
  adding a second equal mutable string preserves the original identity (`m1_add_new`,
  `m1_add_existing`, `m1_add_equal_mutable_string`).
- M2. Adding the buffer `c, a, d` to `a, b` gives `a, b, c, d`. A nil pointer with count
  zero leaves `a, b` unchanged (`m2_add_count`, `m2_add_count_nil_zero`).
- M3. Adding `b, d, b, e` to `a, b, c` appends only `d, e`. An empty array leaves the
  receiver unchanged (`m3_add_objects_from`, `m3_add_objects_from_empty`).
- M4. Inserting `x` at 0, 1 or 3 in `a, b, c` places it first, second or last respectively
  (`m4_insert_x_at_0`, `m4_insert_x_at_1`, `m4_insert_x_at_3`). Inserting `c` at 0 leaves
  the order unchanged (`m4_insert_existing_at_0`).
- M5. Inserting `x, y` at indexes 1 and 3 in `a, b, c` gives `a, x, b, y, c`
  (`m5_insert_indexset`). Inserting `x, a` at 0 and 1 gives `x, a, b, c`
  (`m5_insert_indexset_existing`). Skipping an existing member leaves the count unchanged
  for the next insertion. An index beyond that count ended the process (see below).
- M6. Removing `b` from `a, b, c` leaves `a, c`. Removing `z` changes nothing and removing
  a mutable string equal to `c` leaves `a, b` (`m6_remove_member`, `m6_remove_absent`,
  `m6_remove_equal_mutable_string`).
- M7. Removing index 0 or 2 from `a, b, c` leaves `b, c` or `a, b` respectively
  (`m7_remove_at_0`, `m7_remove_at_2`). Index 3 ended the process.
- M8. Removing [0, 2] from `a, b, c, d` leaves `b, d`. An empty selection changes nothing
  (`m8_remove_objects_at_0_2`, `m8_remove_objects_at_empty`). Using [1, 9] ended the process.
- M9. Removing `c, z, a` from `a, b, c` leaves `b` (`m9_remove_objects_in_array`). Removing
  range (1, 2) from `a, b, c, d` leaves `a, d`. Both (0, 0) and (4, 0) preserve all four
  members (`m9_remove_objects_in_range_1_2`, `m9_remove_objects_in_range_0_0`,
  `m9_remove_objects_in_range_4_0`). Range (3, 2) ended the process.
- M10. Clearing `a, b` gives count 0, then adding `c` leaves only `c` (`m10_remove_all`).
  Clearing an empty set leaves count 0 (`m10_remove_all_empty`). Reading `m.array` separately
  before and after clearing gives counts 2 and 0, and `m.contains("a")` is then false
  (`m10_remove_all_array_view`). A2 checks Swift values saved before mutation.
- M11. Replacing index 1 of `a, b, c` with `x` gives `a, x, c`. Replacing it with an equal
  mutable string stores the new instance (`m11_replace_at_1_new`,
  `m11_replace_with_equal_mutable_string`). Replacing index 0 with `c` leaves `a, b, c`
  unchanged (`m11_replace_with_member_elsewhere`). Index 3 ended the process.
- M12. Replacing indexes 0 and 2 of `a, b, c, d` with `x, y` gives `x, b, y, d`
  (`m12_replace_objects_at_0_2`). With `d, x` the result is `b, d, x`. The second insertion
  still uses index 2 after the duplicate is skipped (`m12_replace_objects_at_two_collisions`).
- M13. Range replacement can grow, delete or append (`m13_replace_in_1_1_grows`,
  `m13_replace_in_1_2_delete`, `m13_replace_in_4_0_append`). Replacing the first three of
  `a, b, c, d, e` with `d, e, x` leaves `x, d, e`. The two duplicates do not advance the
  insertion position (`m13_replace_in_two_collisions`).
- M14. On `a, b, c`, `setObject` appends `x` at 3 and replaces `b` with `x` at 1. Setting
  `c` at 0 leaves all three members unchanged (`m14_set_object_append`, `m14_set_object_replace`,
  `m14_set_object_member_elsewhere`). Index 4 ended the process.
- M15. Subscript assignment gives the same append, replacement and unchanged sequence as
  M14 (`m15_subscript_set_append`, `m15_subscript_set_replace`, `m15_subscript_set_member_elsewhere`).
- M16. Moving [1, 3] of `a, b, c, d, e` to 2 gives `a, c, b, d, e` and moving them to 0
  gives `b, d, a, c, e` (`m16_move_page_example`, `m16_move_to_0`). Moving [0] to 4 puts
  `a` last (`m16_move_to_end_of_remaining`). Moving [0] to 5 ended the process. Moving
  an empty selection to 1 in `a, b, c` leaves the sequence unchanged (`m16_move_empty`).
- M17. Exchanging 0 and 2 in `a, b, c` gives `c, b, a`. Exchanging 1 with itself leaves the
  order unchanged (`m17_exchange_0_2`, `m17_exchange_same_index`). Using 0 and 3 ended the process.

### W: the set operations of a mutable set

- W1. Union of `a, b` with the ordered set `c, a, d` gives `a, b, c, d` (`w1_union`).
  With a Swift set of five new strings, the appended suffix follows the argument's
  iteration order (`w1_unionset_order`).
- W2. Subtracting `d, b, z` from `a, b, c, d` leaves `a, c`. Subtracting the Swift set of
  `a, z` leaves `b, c, d` (`w2_minus`, `w2_minusset`).
- W3. Intersecting `a, b, c, d` with `d, b, z` leaves `b, d` in receiver order. The Swift
  set of `c, a` leaves `a, c` (`w3_intersect`, `w3_intersectset`).
- W4. For `a, b, c`, union and intersection with self preserve the sequence and subtraction
  from self empties it (`w4_union_self`, `w4_intersect_self`, `w4_minus_self`). With an empty
  ordered or Swift set, intersection empties the receiver and the other operations preserve
  it (`w4_intersect_empty`, `w4_intersectset_empty`, `w4_union_empty`, `w4_unionset_empty`,
  `w4_minus_empty`, `w4_minusset_empty`).

### P: copying

- P1. `copy()` returns the immutable receiver itself. For a mutable receiver it gives a
  distinct immutable object that still has two members after the receiver gains a third
  (`p1_copy_immutable`, `p1_copy_mutable`, `p1_copy_mutable_then_add`).
- P2. `mutableCopy()` gives a distinct mutable object for either receiver. Adding to the
  result leaves the receiver's count at two (`p2_mutablecopy_immutable`, `p2_mutablecopy_mutable`).
- P3. Both copies preserve the identities of both members (`p3_copy_members_identity`,
  `p3_mutablecopy_members_identity`).

### X: together

- X1. For 50 numbers inserted in scrambled order, iteration, block enumeration, the
  enumerator and `array` agree with indexed access. The reverse enumerator, `reversed` and
  reverse block enumeration agree on the opposite order (`x1_orders_agree`, `x1_reverse_orders_agree`).
- X2. Each member's lookup gives its position and selecting all indexes gives `array`
  (`x2_index_of_each_member`, `x2_objects_at_all_equals_array`).
- X3. After numeric sorting the members run from 0 through 49, and membership and index
  lookup agree with each new position (`x3_sorted_index_of_each_member`).

## Boundaries and interactions of each symbol

- `init()` of both classes: K1, C1.
- `init(objects:count:)` (both) and the mutable one: K2, C8.
- `init(array:)`, `init(array:copyItems:)`, `init(array:range:copyItems:)`: C2–C4, C11, K3, C10.
- `init(object:)`: Q3, K3, C10.
- `init(orderedSet:)` and its two forms: C5, K3, C10.
- `init(set:)`, `init(set:copyItems:)`: C6, K3, K8.
- `init(objects:)`, `init(arrayLiteral:)`, `ExpressibleByArrayLiteral`: C7, K3.
- `init(capacity:)`: C9.
- `init(coder:)` of both classes, `NSCoding` (with `encode(with:)`), `NSSecureCoding` (with
  `supportsSecureCoding`): normal Y1, Y2, Y9, Y13, Y14; boundary Y3, Y5, Y11, Y12, Y15, Y16;
  interaction Y4, Y6, Y7, Y8, Y10; control of the means of observation Y17.
- `count`, `contains(_:)`, `index(of:)`, `firstObject`, `lastObject`, `object(at:)`, the
  subscript getter, `objects(at:)`: Q1–Q6, K10, X2, X3.
- `index(of:inSortedRange:options:usingComparator:)`: B1–B4, K6.
- The six block searches: S1–S8, K6.
- The three `enumerateObjects`: E1–E3, E6, X1.
- `objectEnumerator()`, `reverseObjectEnumerator()`: E4, E6, X1.
- `makeIterator()`, `underestimatedCount`, `Sequence`, `NSFastEnumeration`: E5, E6, K7, X1.
- `reversed`: R1–R3, X1.
- `isEqual(to:)`, `Equatable`, `Hashable`: V1, V2, V5, V6, K9.
- `intersects(_:)`, `intersectsSet(_:)`, both `isSubset(of:)`: V3, V4, K8.
- `sortedArray(comparator:)`, `sortedArray(options:usingComparator:)`: O1, O2, K6.
- `sort(comparator:)`, `sort(options:usingComparator:)`, `sortRange(_:options:usingComparator:)`:
  O3–O5, X3, K6.
- `array`, `set`: A1–A3, M10, X1, X2.
- `description`, the two `description(withLocale:)`, `CustomStringConvertible`,
  `CustomDebugStringConvertible`: T1–T5.
- `add(_:)`, `add(_:count:)`, `addObjects(from:)`: M1–M3.
- Both `insert(_:at:)`: M4, M5.
- `remove(_:)`, `removeObject(at:)`, `removeObjects(at:)`, both `removeObjects(in:)`,
  `removeAllObjects()`: M6–M10.
- `replaceObject(at:with:)`, `replaceObjects(at:with:)`, `replaceObjects(in:with:count:)`,
  `setObject(_:at:)`, the mutable subscript: M11–M15, K5.
- `moveObjects(at:to:)`, `exchangeObject(at:withObjectAt:)`: M16, M17.
- `union(_:)`, `unionSet(_:)`, `minus(_:)`, `minusSet(_:)`, `intersect(_:)`, `intersectSet(_:)`:
  W1–W4, K8.
- `NSCopying`, `NSMutableCopying`: P1–P3, C5.
- `Sendable`, `SendableMetatype`: K4.
- `CVarArg`, `NSObjectProtocol`: compile probes only.

## Not probed

- K10 covers reads on an immutable subclass. For a mutable subclass with separate storage
  the implementation removes selected indexes in descending order and reinserts moved or
  sorted objects in ascending destination order. To check the calls and their order, log
  the six primitives while adding `c, a, b`, exchanging 0 and 2, sorting, then subtracting
  `a, c` and clearing the set. Record the subclass storage after each operation.
- V5 records numeric hashes for sizes 2, 3 and 5. The implementation uses the count for all
  sizes. Record `hash` for the empty set, a singleton and two different four-member sets
  to check this choice beyond those measurements.
- E6 changes the receiver on the first forward call. To distinguish how later mutations
  affect traversal, append `x` when the block receives index 1 of `a, b, c` in each direction
  and record the index and value of every call. The implementation uses the current count
  going forward and walks down from the original last index in reverse, skipping removed
  positions.
- The calls the pages say raise: `object(at:)` and the subscript with an index at or above
  `count` or below zero; `objects(at:)` with an index outside the set;
  `index(of:inSortedRange:options:usingComparator:)` with a range whose end is past `count`;
  `insert(_:at:)` with an index above `count` [MOS]. An Objective-C exception ends a Swift
  process; the inputs that would settle what the process does are those calls on `a, b, c` with
  the index 3, the index set `[3]`, the range (2, 2) and the insertion index 4, each alone. Q4,
  Q5, B3 and M4 bound them with the valid edge.
- A `nil` block, index set, comparator or object: Swift's declarations take non-optional values.
- A binary search on a set not sorted by the comparator: the page calls the result undefined; the
  input that would show one answer is the object 3 on 5, 1, 3 over (0, 3).
- Archiving: an unkeyed coder that is not a recording `NSCoder` subclass (`NSArchiver` is not
  available on iOS); the `outputFormat` `.xml` beyond Y5; an archive edited so that a member
  reference points at a member of a class the reader does not allow inside a nested collection;
  an ordered set that contains itself (a cycle through `add(_:)` of the mutable class), whose
  inputs would be a mutable set `a` holding `"x"` and then itself, archived with secure coding off
  and read back with `NSOrderedSet`, `NSMutableOrderedSet` and `NSString` allowed.
- Key-value coding and observing of an ordered set, and the members taking `NSPredicate`,
  `NSSortDescriptor` or answering `NSOrderedCollectionDifference`: not entries ("Not in this
  area").
- The order of the calls under `.concurrent` and the thread they run on can vary. S7, E2
  and O2 check predicate results, counts or sorted contents.
- Speed and memory: the claims of [OS] about membership tests and of `init(capacity:)` about
  storage are not behaviour a probe can record.
- `CVarArg` used with a format string: the text would be that of `%@`, which is T1's text through
  another path; the inputs that would settle it are `String(format: "%@", s)` for the sets of T1.
- No member of this area answers one datum per point of a domain that no rule generates; nothing
  here has to be recorded whole.

## Oracle answers

The public goldens are in `conformance/goldens/Foundation/NSOrderedSet/<probe>.json`.
The 110 `compile_` probes cover the entries under "The declarations". The 27 conformance
probes record `conforms = true` and the 83 class and member probes record `compiled = true`.
The remaining 355 probes appear below, one per line. The prefix of each name identifies
the "Unspecified" item that the record settles.

- `a1_array`: members = ["a", "b", "c"]
- `a1_empty_array_and_set`: array_count = 0; set_count = 0
- `a1_set`: count = 3; sorted = ["a", "b", "c"]
- `a2_array_after_changes`: count = 3; members = ["a", "b", "c"]
- `a2_set_after_changes`: count = 3; hasAdded = false; hasRemoved = true
- `a3_array_view_identity`: same = false
- `a3_array_view_kind`: is_mutable = false
- `a3_set_view_kind`: is_mutable = false
- `b1_hit_5`: index = 2; not_found = false
- `b1_insertion_0`: index = 0; not_found = false
- `b1_insertion_4`: index = 2; not_found = false
- `b1_insertion_8`: index = 4; not_found = false
- `b1_miss_4`: index = 9223372036854775807; not_found = true
- `b2_tens_first_equal`: index = 0; not_found = false
- `b2_tens_insertion_first`: index = 0; not_found = false
- `b2_tens_insertion_last`: index = 3; not_found = false
- `b2_tens_insertion_only`: index = 2; not_found = false
- `b2_tens_last_equal`: index = 2; not_found = false
- `b2_tens_no_options`: index = 2; not_found = false
- `b3_empty_set`: not_found = true
- `b3_empty_set_insertion`: index = 0
- `b3_range_1_2_find_3`: index = 1; not_found = false
- `b3_range_1_2_find_5`: index = 2; not_found = false
- `b3_range_1_2_find_7`: index = 9223372036854775807; not_found = true
- `b3_range_1_2_insertion_7`: index = 3; not_found = false
- `b3_range_2_0_find_5`: index = 9223372036854775807; not_found = true
- `b3_range_2_0_insertion_5`: index = 2; not_found = false
- `c1_immutable_empty`: count = 0; first_nil = true; last_nil = true; is_mutable = false
- `c1_mutable_empty`: count = 0; first_nil = true; last_nil = true; is_mutable = true
- `c2_array_all_equal`: members = ["x"]
- `c2_array_duplicates`: members = ["a", "b", "c"]
- `c2_array_empty`: count = 0
- `c2_array_which_object_kept`: count = 1; is_first = true; is_second = false
- `c3_array_copyitems_dup_instance`: count = 1; copies = 2
- `c3_array_copyitems_false`: copies = [0, 0]; same_as_original = [true, true]
- `c3_array_copyitems_true`: copies = [1, 1]; same_as_original = [false, false]
- `c4_array_range_0_4`: members = ["a", "b", "c", "d"]
- `c4_array_range_1_2`: members = ["b", "c"]
- `c4_array_range_2_0`: members = []
- `c4_array_range_3_1`: members = ["d"]
- `c4_array_range_4_0`: members = []
- `c4_array_range_with_copy`: count = 2; copies = [0, 1, 1, 0]
- `c5_orderedset_copyitems_empty`: count = 0
- `c5_orderedset_copyitems_false`: copies = [0, 0]; same_as_original = [true, true]
- `c5_orderedset_copyitems_true`: copies = [1, 1]; same_as_original = [false, false]
- `c5_orderedset_immutable_identity`: same = false; members = ["a", "b"]
- `c5_orderedset_range_0_4`: members = ["a", "b", "c", "d"]
- `c5_orderedset_range_1_2`: members = ["b", "c"]
- `c5_orderedset_range_2_0`: members = []
- `c5_orderedset_range_3_1`: members = ["d"]
- `c5_orderedset_range_4_0`: members = []
- `c5_orderedset_source_changes_later`: count = 2
- `c6_set_copyitems_empty`: count = 0
- `c6_set_copyitems_false`: count = 2; copies = [0, 0]
- `c6_set_copyitems_true`: count = 2; copies = [1, 1]
- `c6_set_count_and_sorted`: count = 3; sorted = ["a", "b", "c"]
- `c6_set_order_matches_for_in`: same_order = true
- `c7_literal`: members = ["a", "b"]; as_init_array = true
- `c7_literal_empty`: count = 0
- `c7_objects_variadic`: members = ["a", "b"]; as_init_array = true
- `c8_objects_count_0`: members = []
- `c8_objects_count_2`: members = ["a", "b"]
- `c8_objects_count_3`: members = ["a", "b"]
- `c8_objects_count_nil_pointer`: count = 0
- `c9_capacity_0`: count = 0; count_after_adds = 3
- `c9_capacity_10`: count = 0; count_after_adds = 3
- `c9_capacity_100000`: count = 0; count_after_adds = 3
- `c10_mutable_class_init_array`: is_mutable = true; last = "z"
- `c10_mutable_class_init_object`: is_mutable = true; last = "z"
- `c10_mutable_class_init_objects`: is_mutable = true; last = "z"
- `c10_mutable_class_init_orderedset`: is_mutable = true; last = "z"
- `c10_mutable_class_init_set`: is_mutable = true; last = "z"
- `c11_numbers_equal_across_types`: count = 1; kept_is = [true, false, false]
- `c11_string_and_number`: count = 2
- `e1_enumerate_all`: members = ["a", "b", "c"]; indexes = [0, 1, 2]
- `e1_enumerate_empty`: calls = 0
- `e1_enumerate_stop`: calls = 2
- `e2_enumerate_concurrent`: count = 50; sorted = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49]
- `e2_enumerate_reverse`: indexes = [2, 1, 0]
- `e3_enumerate_at_0_2`: indexes = [0, 2]
- `e3_enumerate_at_0_2_reverse`: indexes = [2, 0]
- `e3_enumerate_at_empty`: calls = 0
- `e4_allobjects_after_next`: first = "a"; all = ["b", "c"]
- `e4_allobjects_fresh`: all = ["a", "b", "c"]
- `e4_empty_enumerator`: nil = true
- `e4_object_enumerator`: members = ["a", "b", "c"]; further_nil = true
- `e4_reverse_all_objects`: all = ["c", "b", "a"]
- `e4_reverse_empty`: nil = true
- `e4_reverse_enumerator`: members = ["c", "b", "a"]; further_nil = true
- `e5_for_in`: members = ["a", "b", "c"]
- `e5_make_iterator`: members = ["a", "b", "c"]; further_nil = true
- `e5_underestimated_count_0`: underestimated = 0; count = 0
- `e5_underestimated_count_1`: underestimated = 1; count = 1
- `e5_underestimated_count_3`: underestimated = 3; count = 3
- `e6_add_between_next`: seen = ["a", "b"]
- `e6_add_inside_enumerate`: seen = ["a", "b", "a"]
- `e6_add_inside_for_in`: seen = ["a", "b"]
- `e6_add_two_inside_enumerate`: seen = ["0a", "1b", "2c", "3x", "4a"]
- `e6_remove_inside_enumerate`: seen = ["0a", "1b", "2c"]; members = ["a", "b", "c"]
- `e6_replace_between_next`: seen = ["a", "b", "c"]
- `e6_replace_inside_enumerate`: seen = ["0a", "1z", "2c"]
- `k1_init_immutable`: compiled = true
- `k1_init_mutable`: compiled = true
- `k2_objects_count_nonoptional_immutable`: compiled = true
- `k2_objects_count_nonoptional_mutable`: compiled = true
- `k2_objects_count_optional_immutable`: compiled = true
- `k3_mutable_init_array`: compiled = true
- `k3_mutable_init_object`: compiled = true
- `k3_mutable_init_objects`: compiled = true
- `k3_mutable_init_orderedset`: compiled = true
- `k3_mutable_init_set`: compiled = true
- `k3_mutable_literal`: compiled = true
- `k4_sendablemetatype_immutable`: compiled = true
- `k5_mutable_subscript_setter`: compiled = true
- `k6_enumerate_at_default_options`: compiled = true
- `k6_index_of_default_options`: compiled = true
- `k6_index_ofobjectpassingtest_short`: compiled = true
- `k6_indexes_ofobjectspassingtest_short`: compiled = true
- `k6_sort_default_options`: compiled = true
- `k6_sortedarray_default_options`: compiled = true
- `k6_sortrange_default_options`: compiled = true
- `k7_for_in_element_any`: compiled = true
- `k7_map_identity`: compiled = true
- `k8_array_literal_indexset`: compiled = true
- `k8_array_literal_issubset`: compiled = true
- `k8_array_literal_unionset`: compiled = true
- `k8_nsindexset_as_cast`: compiled = true
- `k8_nsset_forced_cast_issubset`: compiled = true
- `k8_nsset_forced_cast_unionset`: compiled = true
- `k9_anyhashable`: compiled = true
- `k9_equal_immutable_mutable`: compiled = true
- `k9_equal_two_immutable`: compiled = true
- `k9_swift_set_of_ordered_sets`: compiled = true
- `k10_subclass_primitives`: count = 3; first = "p"; last = "r"; contains_q = true; contains_z = false; index_r = 2; array = ["p", "q", "r"]
- `m1_add_equal_mutable_string`: count = 3; is_held = true; is_other = false
- `m1_add_existing`: members = ["a", "b", "c"]
- `m1_add_new`: members = ["a", "b", "c", "d"]
- `m2_add_count`: members = ["a", "b", "c", "d"]
- `m2_add_count_nil_zero`: members = ["a", "b"]
- `m2_add_count_partial`: members = ["a", "b", "c"]
- `m3_add_objects_from`: members = ["a", "b", "c", "d", "e"]
- `m3_add_objects_from_empty`: members = ["a", "b", "c"]
- `m4_insert_existing_at_0`: members = ["a", "b", "c"]
- `m4_insert_x_at_0`: members = ["x", "a", "b", "c"]
- `m4_insert_x_at_1`: members = ["a", "x", "b", "c"]
- `m4_insert_x_at_3`: members = ["a", "b", "c", "x"]
- `m5_insert_indexset`: members = ["a", "x", "b", "y", "c"]
- `m5_insert_indexset_at_end`: members = ["a", "b", "c", "x"]
- `m5_insert_indexset_empty`: members = ["a", "b", "c"]
- `m5_insert_indexset_existing`: members = ["x", "a", "b", "c"]
- `m6_remove_absent`: members = ["a", "b", "c"]
- `m6_remove_equal_mutable_string`: members = ["a", "b"]
- `m6_remove_member`: members = ["a", "c"]
- `m7_remove_at_0`: members = ["b", "c"]
- `m7_remove_at_2`: members = ["a", "b"]
- `m7_remove_at_last`: members = ["a", "b"]
- `m7_remove_at_only_member`: count = 0; members = ["b"]
- `m8_remove_objects_at_0_2`: members = ["b", "d"]
- `m8_remove_objects_at_all`: count = 0
- `m8_remove_objects_at_empty`: members = ["a", "b", "c", "d"]
- `m8_remove_objects_at_last`: members = ["a", "c"]
- `m9_remove_objects_in_array`: members = ["b"]
- `m9_remove_objects_in_empty_array`: members = ["a", "b", "c"]
- `m9_remove_objects_in_range_0_0`: members = ["a", "b", "c", "d"]
- `m9_remove_objects_in_range_1_2`: members = ["a", "d"]
- `m9_remove_objects_in_range_3_1`: members = ["a", "b", "c"]
- `m9_remove_objects_in_range_4_0`: members = ["a", "b", "c", "d"]
- `m10_remove_all`: count = 0; members = ["c"]
- `m10_remove_all_array_view`: before = 2; after_count = 0; contains_a = false
- `m10_remove_all_empty`: count = 0
- `m11_replace_at_1_new`: members = ["a", "x", "c"]
- `m11_replace_at_last`: members = ["a", "b", "x"]
- `m11_replace_with_equal_mutable_string`: count = 3; is_held = false; is_other = true
- `m11_replace_with_itself`: members = ["a", "b", "c"]
- `m11_replace_with_member_elsewhere`: members = ["a", "b", "c"]; count = 3
- `m12_replace_objects_at_0_2`: members = ["x", "b", "y", "d"]
- `m12_replace_objects_at_empty`: members = ["a", "b", "c"]
- `m12_replace_objects_at_last`: members = ["a", "b", "x", "y"]
- `m12_replace_objects_at_member_elsewhere`: members = ["a", "c", "d"]; count = 3
- `m12_replace_objects_at_two_collisions`: members = ["b", "d", "x"]
- `m13_replace_in_0_1_member_elsewhere`: members = ["b", "c", "d"]; count = 3
- `m13_replace_in_1_1_grows`: members = ["a", "x", "y", "c", "d"]; count = 5
- `m13_replace_in_1_2_delete`: members = ["a", "d"]; count = 2
- `m13_replace_in_3_1`: members = ["a", "b", "c", "x"]
- `m13_replace_in_4_0_append`: members = ["a", "b", "c", "d", "x"]; count = 5
- `m13_replace_in_two_collisions`: members = ["x", "d", "e"]
- `m14_set_object_append`: members = ["a", "b", "c", "x"]
- `m14_set_object_member_elsewhere`: members = ["a", "b", "c"]; count = 3
- `m14_set_object_replace`: members = ["a", "x", "c"]
- `m15_subscript_set_append`: members = ["a", "b", "c", "x"]
- `m15_subscript_set_member_elsewhere`: members = ["a", "b", "c"]; count = 3
- `m15_subscript_set_replace`: members = ["a", "x", "c"]
- `m16_move_empty`: members = ["a", "b", "c"]
- `m16_move_page_example`: members = ["a", "c", "b", "d", "e"]
- `m16_move_to_0`: members = ["b", "d", "a", "c", "e"]
- `m16_move_to_end_of_remaining`: members = ["b", "c", "d", "e", "a"]
- `m17_exchange_0_2`: members = ["c", "b", "a"]
- `m17_exchange_adjacent`: members = ["a", "c", "b", "d"]
- `m17_exchange_last`: members = ["c", "b", "a"]
- `m17_exchange_same_index`: members = ["a", "b", "c"]
- `o1_sortedarray`: sorted = ["a", "b", "c"]; receiver = ["c", "a", "b"]
- `o1_sortedarray_empty`: sorted = []
- `o1_sortedarray_equal_keys`: sorted = ["c", "a", "b"]
- `o2_sortedarray_concurrent`: sorted = ["2", "7", "9", "40"]
- `o2_sortedarray_stable`: sorted = ["13", "11", "21", "22"]
- `o3_sort_empty`: count = 0
- `o3_sort_stable`: members = ["13", "11", "21", "22"]
- `o3_sort_strings`: members = ["a", "b", "c"]
- `o4_sortrange_0_4`: members = ["a", "b", "c", "d"]
- `o4_sortrange_1_2`: members = ["d", "b", "c", "a"]
- `o4_sortrange_2_0`: members = ["d", "c", "b", "a"]
- `o4_sortrange_3_1`: members = ["d", "c", "b", "a"]
- `o5_inconsistent_comparator`: count = 3; sorted = ["a", "b", "c"]
- `p1_copy_immutable`: same = true; is_mutable = false
- `p1_copy_mutable`: same = false; is_mutable = false
- `p1_copy_mutable_then_add`: count = 2
- `p2_mutablecopy_immutable`: same = false; is_mutable = true; receiver_count = 2
- `p2_mutablecopy_mutable`: same = false; is_mutable = true; receiver_count = 2
- `p3_copy_members_identity`: same = [true, true]
- `p3_mutablecopy_members_identity`: same = [true, true]
- `q1_contains_absent`: contains = false
- `q1_contains_equal_mutable_string`: contains = true
- `q1_contains_in_empty`: contains = false
- `q1_contains_member`: contains = true
- `q1_contains_number_in_strings`: contains = false
- `q1_count`: count = 3
- `q2_index_of_absent`: index = 9223372036854775807; not_found = true
- `q2_index_of_equal_mutable_string`: index = 2; not_found = false
- `q2_index_of_in_empty`: index = 9223372036854775807; not_found = true
- `q2_index_of_member`: index = 2; not_found = false
- `q3_first_last_empty`: first_nil = true; last_nil = true
- `q3_first_last_one_identity`: first_is_member = true; last_is_member = true
- `q3_first_last_three`: first = "a"; last = "c"
- `q4_object_at_ends`: first = "a"; last = "c"
- `q4_object_at_identity`: same = true
- `q4_subscript_ends`: first = "a"; last = "c"
- `q5_objects_at_all`: objects = ["a", "b", "c", "d"]
- `q5_objects_at_empty`: objects = []
- `q5_objects_at_reversed_pair`: objects = ["a", "c"]
- `q6_mutated_member_contains_new_text`: contains = false
- `q6_mutated_member_contains_old_text`: contains = false
- `q6_mutated_member_index_of_new_text`: index = 9223372036854775807; not_found = true
- `r1_reversed_empty`: count = 0
- `r1_reversed_kind_immutable`: is_mutable = false
- `r1_reversed_kind_mutable`: is_mutable = false
- `r1_reversed_three`: members = ["c", "b", "a"]
- `r2_reversed_live_or_copy`: count = 2
- `r3_reversed_twice_equal`: equal = true
- `r3_reversed_twice_identity`: same = false
- `s1_empty_set`: index = 9223372036854775807; not_found = true; calls = 0
- `s1_first_of_two_passing`: index = 1; not_found = false; calls = 2
- `s1_found_c`: index = 2; not_found = false; calls = 3
- `s1_none_pass`: index = 9223372036854775807; not_found = true; calls = 4
- `s2_forward_two_pass`: seen = [0, 1]; index = 1
- `s2_reverse_two_pass`: seen = [3, 2]; index = 2
- `s2_seen_forward`: seen = [0, 1, 2, 3]; index = 9223372036854775807
- `s2_seen_reverse`: seen = [3, 2, 1, 0]; index = 9223372036854775807
- `s3_stop_and_false`: index = 9223372036854775807; not_found = true; calls = 2
- `s3_stop_and_true`: index = 1; not_found = false; calls = 2
- `s4_at_1_3_none`: seen = [1, 3]; index = 9223372036854775807; not_found = true
- `s4_at_1_3_pass_d`: seen = [1, 3]; index = 3; not_found = false
- `s4_at_1_3_reverse`: seen = [3, 1]; index = 9223372036854775807; not_found = true
- `s4_at_empty`: seen = []; index = 9223372036854775807; not_found = true
- `s5_indexes_at_0_1_3`: indexes = [1, 3]; count = 2
- `s5_indexes_at_seen`: seen = [0, 1, 3]
- `s5_indexes_b_and_d`: indexes = [1, 3]; count = 2
- `s5_indexes_none`: indexes = []; count = 0
- `s5_indexes_reverse_b_and_d`: indexes = [1, 3]; count = 2
- `s5_indexes_reverse_none`: indexes = []; count = 0
- `s6_indexes_stop_after_pass`: indexes = [0, 1]
- `s7_concurrent_index`: index_passes = true
- `s7_concurrent_indexes`: calls = 100; indexes = [0, 3, 6, 9, 12, 15, 18, 21, 24, 27, 30, 33, 36, 39, 42, 45, 48, 51, 54, 57, 60, 63, 66, 69, 72, 75, 78, 81, 84, 87, 90, 93, 96, 99]
- `s8_enumerate_at_last`: seen = [1, 3]
- `s8_index_at_last`: seen = [1, 3]
- `s8_indexes_at_last`: seen = [1, 3]
- `t1_description_immutable_empty`: text = "{(\n)}"; utf16 = [123, 40, 10, 41, 125]
- `t1_description_immutable_nested`: text = "{(\n        (\n        x\n    ),\n    \"a b\"\n)}"; utf16 = [123, 40, 10, 32, 32, 32, 32, 32, 32, 32, 32, 40, 10, 32, 32, 32, 32, 32, 32, 32, 32, 120, 10, 32, 32, 32, 32, 41, 44, 10, 32, 32, 32, 32, 34, 97, 32, 98, 34, 10, 41, 125]
- `t1_description_immutable_numbers`: text = "{(\n    1,\n    2\n)}"; utf16 = [123, 40, 10, 32, 32, 32, 32, 49, 44, 10, 32, 32, 32, 32, 50, 10, 41, 125]
- `t1_description_immutable_one`: text = "{(\n    a\n)}"; utf16 = [123, 40, 10, 32, 32, 32, 32, 97, 10, 41, 125]
- `t1_description_immutable_two`: text = "{(\n    a,\n    b\n)}"; utf16 = [123, 40, 10, 32, 32, 32, 32, 97, 44, 10, 32, 32, 32, 32, 98, 10, 41, 125]
- `t1_description_mutable_empty`: text = "{(\n)}"; utf16 = [123, 40, 10, 41, 125]
- `t1_description_mutable_nested`: text = "{(\n        (\n        x\n    ),\n    \"a b\"\n)}"; utf16 = [123, 40, 10, 32, 32, 32, 32, 32, 32, 32, 32, 40, 10, 32, 32, 32, 32, 32, 32, 32, 32, 120, 10, 32, 32, 32, 32, 41, 44, 10, 32, 32, 32, 32, 34, 97, 32, 98, 34, 10, 41, 125]
- `t1_description_mutable_numbers`: text = "{(\n    1,\n    2\n)}"; utf16 = [123, 40, 10, 32, 32, 32, 32, 49, 44, 10, 32, 32, 32, 32, 50, 10, 41, 125]
- `t1_description_mutable_one`: text = "{(\n    a\n)}"; utf16 = [123, 40, 10, 32, 32, 32, 32, 97, 10, 41, 125]
- `t1_description_mutable_two`: text = "{(\n    a,\n    b\n)}"; utf16 = [123, 40, 10, 32, 32, 32, 32, 97, 44, 10, 32, 32, 32, 32, 98, 10, 41, 125]
- `t2_description_locale_german`: text = "{(\n    1,5\n)}"
- `t2_description_locale_nil`: text = "{(\n    1.5\n)}"
- `t2_description_locale_posix`: text = "{(\n    1.5\n)}"
- `t3_description_indent_0`: utf16 = [123, 40, 10, 32, 32, 32, 32, 97, 44, 10, 32, 32, 32, 32, 98, 10, 41, 125]
- `t3_description_indent_1`: utf16 = [32, 32, 32, 32, 123, 40, 10, 32, 32, 32, 32, 32, 32, 32, 32, 97, 44, 10, 32, 32, 32, 32, 32, 32, 32, 32, 98, 10, 32, 32, 32, 32, 41, 125]
- `t3_description_indent_2`: utf16 = [32, 32, 32, 32, 32, 32, 32, 32, 123, 40, 10, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 97, 44, 10, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 98, 10, 32, 32, 32, 32, 32, 32, 32, 32, 41, 125]
- `t3_description_indent_100`: utf16 = 400 spaces, "{(\n", 404 spaces, "a\n", 400 spaces, ")}"
- `t3_description_indent_101`: utf16 = 400 spaces, "{(\n", 404 spaces, "a\n", 400 spaces, ")}"
- `t3_description_indent_neg1`: utf16 = 400 spaces, "{(\n", 404 spaces, "a\n", 400 spaces, ")}"
- `t4_debug_description_equal`: equal = true; text = "{(\n    a,\n    b\n)}"
- `t4_interpolation_equal`: equal = true
- `t4_string_describing_equal`: equal = true
- `t5_empty_string_member`: utf16 = [123, 40, 10, 32, 32, 32, 32, 34, 34, 10, 41, 125]
- `t5_non_ascii_member`: utf16 = [123, 40, 10, 32, 32, 32, 32, 34, 92, 85, 48, 48, 101, 57, 34, 10, 41, 125]
- `v1_equal_immutable_mutable`: equal = true
- `v1_equal_longer`: equal = false
- `v1_equal_mutable_immutable`: equal = true
- `v1_equal_other_order`: equal = false
- `v1_equal_same_order`: equal = true
- `v1_equal_two_empty`: equal = true
- `v2_isequal_array`: isEqual = false
- `v2_isequal_object_immutable_mutable`: isEqual = true; operator = true
- `v2_isequal_object_other_order`: isEqual = false; operator = false
- `v2_isequal_set`: isEqual = false
- `v3_intersects_both_empty`: intersects = false
- `v3_intersects_disjoint`: intersects = false
- `v3_intersects_empty_argument`: intersects = false
- `v3_intersects_overlap`: intersects = true
- `v3_intersectsset_disjoint`: intersects = false
- `v3_intersectsset_empty`: intersects = false
- `v3_intersectsset_overlap`: intersects = true
- `v4_subset_empty_of_empty`: subset = true
- `v4_subset_equal`: subset = true
- `v4_subset_not`: subset = false
- `v4_subset_of_empty_swift_set`: subset = false
- `v4_subset_of_swift_set`: subset = true
- `v4_subset_other_order`: subset = true
- `v5_hash_changes_after_add`: changed = true
- `v5_hash_empty_and_one`: equal = false
- `v5_hash_immutable_mutable`: equal = true
- `v5_hash_other_order`: equal = true
- `v5_hashvalue_equals_hash`: equal = true
- `v5_hash_by_size`: hash2 = 2; hash3 = 3; hash5 = 5
- `v6_swift_set_of_both`: count = 1
- `w1_union`: members = ["a", "b", "c", "d"]
- `w1_unionset_one`: members = ["a", "b", "c"]
- `w1_unionset_three`: count = 4; sorted = ["a", "b", "c", "d"]
- `w1_unionset_order`: count = 7; suffix_matches = true
- `w2_minus`: members = ["a", "c"]
- `w2_minusset`: members = ["b", "c", "d"]
- `w2_minusset_all`: count = 0
- `w2_minusset_disjoint`: members = ["a", "b", "c"]
- `w3_intersect`: members = ["b", "d"]
- `w3_intersectset`: members = ["a", "c"]
- `w3_intersectset_all`: members = ["a", "b", "c"]
- `w3_intersectset_disjoint`: count = 0
- `w4_intersect_empty`: members = []
- `w4_intersect_self`: members = ["a", "b", "c"]
- `w4_intersectset_empty`: members = []
- `w4_minus_empty`: members = ["a", "b", "c"]
- `w4_minus_self`: members = []
- `w4_minusset_empty`: members = ["a", "b", "c"]
- `w4_union_empty`: members = ["a", "b", "c"]
- `w4_union_self`: members = ["a", "b", "c"]
- `w4_unionset_empty`: members = ["a", "b", "c"]
- `x1_orders_agree`: order = ["0", "7", "14", "21", "28", "35", "42", "49", "6", "13", "20", "27", "34", "41", "48", "5", "12", "19", "26", "33", "40", "47", "4", "11", "18", "25", "32", "39", "46", "3", "10", "17", "24", "31", "38", "45", "2", "9", "16", "23", "30", "37", "44", "1", "8", "15", "22", "29", "36", "43"]; for_in = true; enumerate = true; enumerator = true; array = true
- `x1_reverse_orders_agree`: enumerator = true; reversed = true; enumerate_reverse = true
- `x2_index_of_each_member`: equal = true
- `x2_objects_at_all_equals_array`: equal = true
- `x3_sorted_index_of_each_member`: agree = true; sorted = true

### Ended the process

- Y16. On the oracle, `NSOrderedSet(object: "a").encode(with: coder)` terminated with
  `NSInvalidArgumentException` when passed a fresh recording `NSCoder` with
  `allowsKeyedCoding == false` and `requiresSecureCoding == false`. Ordered-set encoding
  requires a keyed coder. The nearest probes enable keyed coding for the same immutable
  singleton and its mutable counterpart. Y7 also probes keyed empty sets of both classes.

The calls below ended the process. Each ran alone and has no golden. The table gives the
precondition and nearby valid cases. For indexed insertion, each index is checked against
the count reached after the preceding insertions (D33).

| Call and receiver | Inputs | Precondition | Probes one step short |
|---|---|---|---|
| `index(of:inSortedRange:options:usingComparator:)` on an ordered set | options `[.firstEqual, .lastEqual]` together | both equality options set | `b2_tens_first_equal`, `b2_tens_last_equal` |
| `init(array:range:copyItems:)` | range (3, 2) on four elements | range end past the count | `c4_array_range_3_1`, `c4_array_range_4_0` |
| `init(orderedSet:range:copyItems:)` | range (3, 2) on four members | range end past the count | `c5_orderedset_range_3_1`, `c5_orderedset_range_4_0` |
| `NSMutableOrderedSet(capacity:)` | -1 | negative capacity | `c9_capacity_0` |
| `insert(_:at:)` with an index set on a mutable set | `["x"]` at `[0, 1]`; `["x"]` at `[5]` | the index set's count differs from the array's; an index past the count | `m5_insert_indexset`, `m5_insert_indexset_at_end` |
| `insert(_:at:)` with an index set on a mutable set | `["a", "x"]` at `[1, 3]` on members `a`, `b` | an index exceeds the current count after a duplicate was skipped | `m5_insert_indexset_existing`, `m5_insert_indexset_at_end` |
| `removeObject(at:)` | 3 on three members | index at or past the count | `m7_remove_at_last` |
| `removeObjects(at:)` | `[1, 9]` on four members | an index past the count | `m8_remove_objects_at_last` |
| `removeObjects(in:)` | (3, 2) on four members | range end past the count | `m9_remove_objects_in_range_3_1`, `m9_remove_objects_in_range_4_0` |
| `replaceObject(at:with:)` | 3 on three members | index at or past the count | `m11_replace_at_last` |
| `replaceObjects(at:with:)` | `[0, 1]` with one object | counts differ | `m12_replace_objects_at_0_2`, `m12_replace_objects_at_last` |
| `replaceObjects(in:with:count:)` | (3, 2) on four members | range end past the count | `m13_replace_in_3_1`, `m13_replace_in_4_0_append` |
| `setObject(_:at:)` | index 4 on three members | index above the count | `m14_set_object_append` |
| `moveObjects(at:to:)` | `[0]` to 5 on five members | target past the remaining count | `m16_move_to_end_of_remaining` |
| `exchangeObject(at:withObjectAt:)` | 0 and 3 on three members | an index at or past the count | `m17_exchange_last`, `m17_exchange_adjacent` |
| `sortRange(_:options:usingComparator:)` | (3, 2) on four members | range end past the count | `o4_sortrange_3_1`, `o4_sortrange_2_0` |
| `enumerateObjects(at:options:using:)`, `index(ofObjectAt:options:passingTest:)`, `indexes(ofObjectsAt:options:passingTest:)` | index set `[1, 10]` on four members | an index past the count | `s8_enumerate_at_last`, `s8_index_at_last`, `s8_indexes_at_last` |

### Refused by the oracle's build

- K4: `NSOrderedSet` as a `Sendable` requirement (`k4_sendable_immutable`) and `NSMutableOrderedSet`
  (`compile_NSMutableOrderedSet_conforms_sendable`) got no golden: the build refused them. The
  entry `NSMutableOrderedSet:Sendable` is removed from `api-docs`; the later implementation does
  not declare that conformance. The `SendableMetatype` probes have goldens.
- K8: `n as Set<AnyHashable>` for an `NSSet` `n` (`k8_nsset_as_cast_issubset`) was refused; the
  forced cast `as!` has goldens (`k8_nsset_forced_cast_issubset`, `k8_nsset_forced_cast_unionset`).

## Holdout coverage

The holdout (`conformance/holdout/Foundation/NSOrderedSet/`, 105 files) observes, each with other
inputs than a public probe of the same behavior, items of these groups: C2 to C11 (duplicates,
copy flags, ranges, set order, `init(objects:)`, `init(objects:count:)`, capacity, the inherited
initializers, numbers), Q1 to Q5, B1 to B3, S1 to S6, E1 to E5, R1 to R3, V1 to V5, A1 to A3,
O1 to O4, T1 to T4, M1 to M17, W1 to W4, P1 and P2. No holdout probe observes an item of K, a
case that may end the process, X, or T5.

The archiving holdout covers Y1, Y2, Y3, Y4, Y9, Y10, Y12, Y15 and Y17. The empty
cases exercise the same zero-member boundary in both sets. The flow still needs
to record oracle goldens.

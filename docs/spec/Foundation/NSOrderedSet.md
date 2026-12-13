<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSOrderedSet

Spec memo for the classes `NSOrderedSet` and `NSMutableOrderedSet` (creation, the queries by
index and by equality, the binary search, the block searches, enumeration with blocks,
enumerators and iterators, the reversed set, comparing ordered sets, the array and set views,
sorting, the text descriptions, mutation by object, by index and by range, moving and exchanging,
the set operations of the mutable class, `isEqual`, hashing and copying) (PROMPT.md §7.6 step 2).
No archiver and no key-value coding is named: `init(coder:)` and the two coding conformances are
entries with compile probes, and their behaviour is `Foundation/NSCoding`'s; the key-value coding
and observing members the pages list are not entries of this area.

Every statement under "Documented behavior" is an own-words summary of the cited source; nothing
is quoted. "Unspecified" marks what the sources do not say; each such item states the inputs that
make the open answers differ and the value that tells them apart. The oracle run of this area
has happened and its answers are in "Oracle answers" below; the items above keep their open alternatives as written there, and the answers decide. Where it names what the oracle found for
`Foundation/NSSet`, `Foundation/NSArray` or `Foundation/NSIndexSet`, it says so, and that is a
fact about those classes only; here it is a reason to keep a case apart, not an answer.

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
  typed as the mutable class) add no entry; whether they build is K3 and what class they answer
  is C10.
- The two `init(objects:count:)` of `NSOrderedSet` differ only in the optionality of the pointer;
  both are entries as the pages give them. Whether a call with a non-optional pointer builds or
  is ambiguous is K2, and the compiler's answer corrects the entries.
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

- The behaviour of `init(coder:)` and of the conformances `NSCoding`, `NSSecureCoding`:
  `Foundation/NSCoding`. Here they are entries and compile probes, and nothing is archived.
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
  small integers, placed by the probe in a fixed order; a set made from a Swift `Set` is recorded
  only sorted, since a Swift set's order follows its per-process hash seed.
- **`NSNotFound`** is recorded as the `Bool` "is `NSNotFound`" next to the number.
- **Hash values** are recorded as equalities between two hashes, never as numbers.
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
- **Blocks.** Calls of a block are counted, and the indexes it gets are appended to a local array
  in the order of the calls; with `.concurrent` the probe guards the array with an `NSLock` and
  records only the count and the sorted contents, never the order or the thread.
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
- **May end the process.** Items so marked can raise an Objective-C exception, which Swift cannot
  catch, or trap. Each such call is alone in its probe, made after every other value of its case
  has been recorded. If it ends the process, the memo records only that the process ended, the
  precondition and the bounding probes, never the text of the failure. The calls that the pages
  say raise are not made at all ("Not probed").
- **Building on Linux.** A baseline probe is built on Linux against the toolchain's Foundation.
  Members that module may lack or spell differently are found by building, not from this memo.
- An item is a group for reference, not one behavior. Each case an item lists (one input, one
  member on one kind of receiver) is a behavior with an answer of its own, and a probe of its own.

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether `NSOrderedSet()` and `NSMutableOrderedSet()` build; each is a compile probe of its
  own.
- K2. Whether `NSOrderedSet(objects: p, count: 2)` builds with `p` an
  `UnsafePointer<AnyObject>` (answers: builds, refused as ambiguous between the two entries), and
  with `p` an `UnsafePointer<AnyObject>?`; each alone. The same for `NSMutableOrderedSet` with a
  non-optional pointer.
- K3. Whether `NSMutableOrderedSet(array: ["a"])`, `(object: "a")`, `(set: ["a"])`,
  `(orderedSet: o)`, `(objects: "a", "b")` and `let m: NSMutableOrderedSet = ["a", "b"]` build;
  each alone.
- K4. Whether `NSMutableOrderedSet` and `NSOrderedSet` satisfy a requirement of `Sendable` (a
  generic function constrained to it); each alone, and `SendableMetatype` for the metatype of
  each alone.
- K5. Whether `m[0] = "x"` builds for `m: NSMutableOrderedSet` (the setter of the mutable
  subscript). The same assignment on an `NSOrderedSet` is not written: a refusal there would stop
  the whole build.
- K6. Whether the default options can be left out, and what the shortened spellings call:
  `s.index(ofObjectPassingTest: b)` matches both `index(ofObjectPassingTest:)` and
  `index(_:ofObjectPassingTest:)` with its options left out (answers: builds, refused as
  ambiguous); the same for `s.indexes(ofObjectsPassingTest: b)` against
  `indexes(options:ofObjectsPassingTest:)`; and whether `s.enumerateObjects(at: [0]) { _, _, _ in
  }`, `s.sortedArray(usingComparator: c)`, `m.sort(usingComparator: c)`,
  `m.sortRange(r, usingComparator: c)` and `s.index(of: x, inSortedRange: r, usingComparator: c)`
  build. Each spelling alone.
- K7. Whether `for x in s` gives elements of type `Any` (a probe that assigns the element to an
  `Any` and casts it builds), and whether `s.map { $0 }` builds.
- K8. Whether an `NSSet` passes where `Set<AnyHashable>` is the parameter (`s.isSubset(of: ns)`,
  `m.unionSet(ns)`) only through `as! Set<AnyHashable>` or also through `as`; whether an
  `NSIndexSet` passes where `IndexSet` is the parameter through `as IndexSet`; whether array and
  set literals pass there. Each spelling alone; the uncast spellings are not written when a
  sibling area's oracle refused them (`Foundation/NSSet` K10, `Foundation/NSIndexSet` K4).
- K9. Whether `s == t` builds for two `NSOrderedSet`s and for an `NSOrderedSet` and an
  `NSMutableOrderedSet`, and whether `Set<NSOrderedSet>` and `AnyHashable(s)` build.
- K10. With a subclass providing `count`, `object(at:)` and `index(of:)` for `p, q, r`,
  the endpoints are `p` and `r`, membership succeeds for `q` and fails for `z`, and the array
  contains all three in order (`k10_subclass_primitives`).

### C: creating

- C1. `NSOrderedSet()` and `NSMutableOrderedSet()`: `count`, whether `firstObject` and
  `lastObject` are `nil`, and `isKind(of: NSMutableOrderedSet.self)`.
- C2. `init(array:)` with `["a", "b", "a", "c"]`: the members in order. Answers: `a, b, c` (the
  first occurrence kept in its place) or `b, a, c` (the last). With two `NSMutableString`s of the
  text `"x"` placed first and second: which one the set holds (first, second). With `[]`:
  `count`.
- C3. `init(array:copyItems:)` with two instances of the probe's copying class and `true`: the
  number of `copy(with:)` calls on each, and whether each member `===` the original; with
  `false`: the same counts (expected zero) and identities. With an array holding one instance
  twice and `true`: the number of calls (one per element or one per distinct member).
- C4. `init(array:range:copyItems:)` with `["a", "b", "c", "d"]` and the ranges (1, 2), (0, 4),
  (2, 0), (4, 0): the members. With (3, 2), whose end is past the array, alone, "may end the
  process": the process ends, or the members show what was taken.
- C5. `init(orderedSet:)` of a mutable set holding `a, b`, after which the source gets
  `add("c")`: the new set's count (2 or 3); whether the new set `===` its source when the source
  is an immutable set. `init(orderedSet:copyItems:)` as C3. `init(orderedSet:range:copyItems:)`
  with the ranges of C4 on `a, b, c, d`, the past-the-end range alone as there.
- C6. `init(set:)` of the Swift set `["a", "b", "c"]`: `count` and the members sorted. Whether
  the order of the result equals the order in which the same set's `for`-`in` gives its members
  (one `Bool`). `init(set:copyItems:)` with a set of two instances of the probe's copying class
  and `true`: the number of `copy(with:)` calls.
- C7. `init(objects: "a", "b", "a")` and the literal `["a", "b", "a"] as NSOrderedSet`: the
  members in order, against those of `init(array:)` with the same array ([Ov]: equal); the
  literal `[]`: `count`.
- C8. `init(objects:count:)` with a pointer to `"a", "b", "a"` and counts 3, 2, 0: the members;
  with a `nil` pointer and count 0 (the optional overload, if K2 builds): `count`.
- C9. `NSMutableOrderedSet(capacity:)` with 0, 10 and 100 000: `count`, and whether `add(_:)` of
  three objects then gives three members. With -1, alone, "may end the process": the process
  ends, or `count` is 0.
- C10. The inherited initializers on the mutable class, if K3 builds: `isKind(of:
  NSMutableOrderedSet.self)`, and whether `add("z")` then shows `z` as the last member.
- C11. Members equal across types: `init(array:)` with `[1, 1.0, true]` as `NSNumber`s (passed as
  `Any`): `count` (1, 2 or 3) and which of them is kept; with `["1", 1]`: `count`.

### Q: querying

- Q1. On `a, b, c`: `count`; `contains(_:)` with `"b"`, with an `NSMutableString` of `"b"`, with
  `"z"`, with the number 1; on the empty set with `"a"`.
- Q2. `index(of:)` on `a, b, c` with `"c"`, with an `NSMutableString` of `"c"`, with `"z"`
  (`NSNotFound` expected by D12); on the empty set.
- Q3. `firstObject` and `lastObject` of `a, b, c` and of a one-member set (whether both `===` the
  member); of the empty set (`nil` or not).
- Q4. `object(at:)` and the subscript at 0 and at `count - 1` of `a, b, c`: the members, and
  whether the two members `===` each other.
- Q5. `objects(at:)` on `a, b, c, d` with `[2, 0]`, with `[]`, with `[0, 1, 2, 3]`: the arrays.
- Q6. A member changed after it was added: an `NSMutableString` `"a"` in `NSOrderedSet(array:
  [m, "b"])`, then `m.append("x")`: `contains("ax")`, `contains("a")`, `index(of: "ax")` (each
  with "is `NSNotFound`"). The answers depend on how the set finds members, which no page says.

### B: binary search

- B1. `index(of:inSortedRange:options:usingComparator:)` on the numbers 1, 3, 5, 7 over (0, 4)
  with numeric order: the object 5 with no options; 4 with no options (`NSNotFound` expected by
  D16); 4, 0 and 8 with `.insertionIndex` (2, 0 and 4 expected by D16).
- B2. On the numbers 11, 12, 13, 21 with a comparator by the tens digit (11, 12 and 13 compare
  equal): the object 12 with no options, with `.firstEqual`, with `.lastEqual`, with
  `[.insertionIndex, .firstEqual]`, with `[.insertionIndex, .lastEqual]`, with `.insertionIndex`
  alone. The open answers are which of 0, 1, 2 (or 3) each gives.
- B3. Ranges inside the set: (1, 2) and (2, 0) on 1, 3, 5, 7 with the objects 3, 5 and 7, with
  and without `.insertionIndex`; on the empty set with (0, 0).
- B4. `[.firstEqual, .lastEqual]` together, alone, "may end the process": the process ends, or the
  index shows which option won.

### S: block searches

- S1. `index(ofObjectPassingTest:)` on `a, b, c, d` with a block that passes `"c"`: the index;
  with one that passes nothing (`NSNotFound` expected by D19); on the empty set: the result and
  whether the block was called.
- S2. The indexes the block sees, in order, for `index(_:ofObjectPassingTest:)` with no options
  and with `.reverse`, on `a, b, c, d` with a block that passes nothing; and the index it answers
  with `.reverse` for a block that passes `"b"` and `"c"` (2, the first met in reverse, or 1).
- S3. The stop flag, on `a, b, c, d`: a block that sets it at index 1 and answers `false` there
  (the result, `NSNotFound` or otherwise, and the number of calls); one that sets it at index 1
  and answers `true` there (the result).
- S4. `index(ofObjectAt:options:passingTest:)` on `a, b, c, d` with the indexes `[1, 3]`: the
  indexes the block gets (the positions in the ordered set, 1 and 3, or the positions in the index
  set, 0 and 1), the result for a block that passes `"d"`, and the order with `.reverse`. With
  `[]`: the result and the number of calls.
- S5. `indexes(ofObjectsPassingTest:)` on `a, b, c, d` with a block that passes `"b"` and `"d"`:
  the indexes; with one that passes nothing: the count of the result (an empty `IndexSet`, or
  something that shows `NSNotFound`). `indexes(options:ofObjectsPassingTest:)` with `.reverse` and
  the same two blocks: the indexes (both passing ones, or only the last as its page says).
  `indexes(ofObjectsAt:options:passingTest:)` with `[0, 1, 3]` and the first block: the indexes.
- S6. The stop flag in an `indexes` search: set at index 1 after passing it, on `a, b, c, d` with
  a block that passes everything: the indexes (whether index 1 is in the result).
- S7. `.concurrent` with `index(_:ofObjectPassingTest:)` and
  `indexes(options:ofObjectsPassingTest:)` on 0..<100 as numbers with a block that passes the
  multiples of 3: the number of calls, and for the `indexes` form the sorted result; only these
  are recorded.
- S8. The `at:` forms with an index set reaching past the set (`[1, 10]` on four members), each
  alone, "may end the process": the process ends, or the calls show which indexes were visited.

### E: enumerating

- E1. `enumerateObjects(_:)` on `a, b, c`: the members and indexes the block gets, in order; with
  the stop flag set at index 1: the number of calls.
- E2. `enumerateObjects(options:using:)` with `.reverse`: the indexes in order; with
  `.concurrent`: the count and the sorted indexes only.
- E3. `enumerateObjects(at:options:using:)` on `a, b, c, d` with `[0, 2]` and with `[0, 2]` and
  `.reverse`: the indexes in order; with `[]`: the number of calls.
- E4. `objectEnumerator()` and `reverseObjectEnumerator()` on `a, b, c`: the members of repeated
  `nextObject()` until `nil`, and whether a further `nextObject()` is still `nil`; `allObjects`
  of a fresh enumerator and of one after one `nextObject()` (the rest only, or all). On the empty
  set: whether the first `nextObject()` is `nil`.
- E5. `for x in s` and repeated `next()` of `makeIterator()` on `a, b, c`: the members in order.
  `underestimatedCount` of sets of 0, 1 and 3 members (0 always, or the count).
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

- R1. `reversed` of `a, b, c` and of the empty set: the members; `isKind(of:
  NSMutableOrderedSet.self)` of the result for an immutable and for a mutable receiver.
- R2. `reversed` of a mutable set `a, b`, after which the receiver gets `add("c")`: the count of
  the earlier result (2, a copy, or 3, a live view).
- R3. Whether `reversed.reversed` `isEqual(to:)` the receiver, and whether two reads of
  `reversed` of one immutable set `===` each other.

### V: comparing

- V1. `isEqual(to:)`: `a, b` with `a, b`; with `b, a` (`false` expected by D25); with `a, b, c`;
  the empty set with the empty set; an `NSOrderedSet` and an `NSMutableOrderedSet` holding `a, b`,
  both ways.
- V2. `isEqual(_:)` and `==` between an `NSOrderedSet` `a, b` and an `NSMutableOrderedSet` `a, b`;
  between `a, b` and `b, a`; between an `NSOrderedSet` and an `NSArray` holding `a, b`, and an
  `NSSet` holding `a, b` (each a `Bool`).
- V3. `intersects(_:)` of `a, b` with `b, c`, with `c, d`, with the empty set; of the empty set
  with the empty set. `intersectsSet(_:)` with the Swift sets `["b", "z"]`, `["z"]` and `[]`.
- V4. `isSubset(of:)` with an ordered set: `b, a` of `a, b, c` (`true` if order is ignored, as
  D26 reads); `a, d` of `a, b, c`; the empty set of the empty set; `a, b` of `a, b`. With a Swift
  set: `a, b` of `["a", "b", "c"]`, and of `[]`.
- V5. Hashes are 2, 3 and 5 for sets of those sizes (`v5_hash_by_size`). They agree across
  mutability and reordering (`v5_hash_immutable_mutable`, `v5_hash_other_order`), differ
  between zero and one member (`v5_hash_empty_and_one`) and change after an addition
  (`v5_hash_changes_after_add`). The Swift `hashValue` agrees with `hash`
  (`v5_hashvalue_equals_hash`).
- V6. An `NSOrderedSet` and an equal `NSMutableOrderedSet` as members of a Swift
  `Set<NSOrderedSet>`: the count (1 or 2).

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

- O1. `sortedArray(comparator:)` on `c, a, b` by string order: the array; the receiver's members
  afterwards (unchanged expected).
- O2. `sortedArray(options: .stable, usingComparator:)` on 21, 13, 11, 22 with the comparator by
  the tens digit: the array (`13, 11, 21, 22` if stable); with `.concurrent`: the array sorted by
  the full value only.
- O3. `sort(comparator:)` on the mutable `c, a, b`: the members; on the empty set: `count`.
  `sort(options: .stable, usingComparator:)` as O2.
- O4. `sortRange(_:options:usingComparator:)` on `d, c, b, a` with the ranges (1, 2), (0, 4),
  (2, 0): the members. With (3, 2), alone, "may end the process".
- O5. A comparator that is not consistent (answers `.orderedAscending` always), on `c, a, b`,
  with `sort(comparator:)`, alone, "may end the process": the count and whether every member is
  still present.

### T: text

- T1. `description` of the empty set, of `a`, of `a, b`, of the numbers 1, 2, of a set holding an
  array `["x"]` and a string `"a b"`, each as `NSOrderedSet` and as `NSMutableOrderedSet`. The
  text is open in every part: the brackets, whether it names a class or an address, the line
  breaks and indentation, how strings with spaces are quoted.
- T2. `description(withLocale:)` with `nil`, with `Locale(identifier: "en_US_POSIX")` and with
  `Locale(identifier: "de_DE")` on a set holding the number 1.5: the text (whether the element
  shows `1,5` with the German locale).
- T3. Indents 0, 1 and 2 add four spaces per level on each line
  (`t3_description_indent_0`, `t3_description_indent_1`, `t3_description_indent_2`).
  At 100, 101 and −1 the delimiters have 400 leading spaces and the sole member has 404
  (`t3_description_indent_100`, `t3_description_indent_101`, `t3_description_indent_neg1`).
- T4. `debugDescription`, `String(describing:)` and `"\(s)"` of `a, b`: equal to `description` or
  not (each a `Bool`), and the text where not.
- T5. A string member outside ASCII (`"\u{E9}"`) and the empty string: the text as UTF-16 code
  units.

### M: changing a mutable set

- M1. `add(_:)` on `a, b, c`: of `"d"` (appended, by D32); of `"b"` (the members unchanged); of an
  `NSMutableString` `"b"` (which object the set then holds at index 1).
- M2. `add(_:count:)` on `a, b` with a pointer to `"c", "a", "d"` and count 3: the members; with
  count 0 and a `nil` pointer: the members.
- M3. `addObjects(from:)` on `a, b, c` with `["b", "d", "b", "e"]`: the members; with `[]`.
- M4. `insert(_:at:)` with one object, on `a, b, c`: `"x"` at 0, at 1, at 3 (the count); `"c"` at
  0 (an existing member: the members unchanged, by D33).
- M5. Inserting `x, y` at indexes 1 and 3 in `a, b, c` gives `a, x, b, y, c`
  (`m5_insert_indexset`). Inserting `x, a` at 0 and 1 gives `x, a, b, c`
  (`m5_insert_indexset_existing`). Skipping an existing member leaves the count unchanged
  for the next insertion. An index beyond that count ended the process (see below).
- M6. `remove(_:)` on `a, b, c`: of `"b"`; of `"z"`; of an `NSMutableString` `"c"`: the members.
- M7. `removeObject(at:)` on `a, b, c` at 0 and at 2: the members. At 3, alone, "may end the
  process".
- M8. `removeObjects(at:)` on `a, b, c, d` with `[0, 2]` and with `[]`: the members. With `[1, 9]`,
  alone, "may end the process".
- M9. `removeObjects(in:)` with an array, on `a, b, c`: `["c", "z", "a"]`; `[]`. With a range, on
  `a, b, c, d`: (1, 2), (0, 0), (4, 0). With (3, 2), alone, "may end the process".
- M10. Clearing `a, b` gives count 0, then adding `c` leaves only `c` (`m10_remove_all`).
  Clearing an empty set leaves count 0 (`m10_remove_all_empty`). Reading `m.array` separately
  before and after clearing gives counts 2 and 0, and `m.contains("a")` is then false
  (`m10_remove_all_array_view`). A2 checks Swift values saved before mutation.
- M11. `replaceObject(at:with:)` on `a, b, c`: index 1 with `"x"`; index 1 with `"b"` (itself);
  index 1 with an `NSMutableString` `"b"` (which object the set holds); index 0 with `"c"`, a
  member at another index. The last is the open case: the answers are `c, b` (the other copy
  removed), `a, b, c` unchanged, or `c, b, c` (a duplicate kept), told apart by the members and
  `count`. At 3, alone, "may end the process".
- M12. Replacing indexes 0 and 2 of `a, b, c, d` with `x, y` gives `x, b, y, d`
  (`m12_replace_objects_at_0_2`). With `d, x` the result is `b, d, x`. The second insertion
  still uses index 2 after the duplicate is skipped (`m12_replace_objects_at_two_collisions`).
- M13. Range replacement can grow, delete or append (`m13_replace_in_1_1_grows`,
  `m13_replace_in_1_2_delete`, `m13_replace_in_4_0_append`). Replacing the first three of
  `a, b, c, d, e` with `d, e, x` leaves `x, d, e`. The two duplicates do not advance the
  insertion position (`m13_replace_in_two_collisions`).
- M14. `setObject(_:at:)` on `a, b, c`: `"x"` at 3 (appended, by D35); `"x"` at 1 (replaced);
  `"c"` at 0 (a member elsewhere, as M11). At 4, alone, "may end the process".
- M15. The subscript setter, if K5 builds, on `a, b, c`: `m[1] = "x"`; `m[3] = "x"` (appended as
  `setObject(_:at:)`, or the process ends: alone, "may end the process"); `m[0] = "c"` as M11.
- M16. `moveObjects(at:to:)`: the page's example (`a, b, c, d, e`, `[1, 3]` to 2: `a, c, b, d,
  e` by D36); `[1, 3]` to 0; `[0]` to 4 (the end of what remains); `[]` to 1. With `[0]` to 5,
  past what remains, alone, "may end the process".
- M17. `exchangeObject(at:withObjectAt:)` on `a, b, c`: 0 with 2; 1 with 1. With 0 and 3, alone,
  "may end the process".

### W: the set operations of a mutable set

- W1. Union of `a, b` with the ordered set `c, a, d` gives `a, b, c, d` (`w1_union`).
  With a Swift set of five new strings, the appended suffix follows the argument's
  iteration order (`w1_unionset_order`).
- W2. `minus(_:)` on `a, b, c, d` with `d, b, z`; `minusSet(_:)` with `["a", "z"]`: the members in
  order.
- W3. `intersect(_:)` on `a, b, c, d` with `d, b, z`: the members in order (`b, d`, the receiver's
  order, or `d, b`, the other's); `intersectSet(_:)` with `["c", "a"]`.
- W4. Each operation with the empty set as argument, and with the receiver itself
  (`m.union(m)`, `m.minus(m)`, `m.intersect(m)`): the members.

### P: copying

- P1. `copy()` of an `NSOrderedSet`: whether it `===` the receiver; `isKind(of:
  NSMutableOrderedSet.self)`. `copy()` of an `NSMutableOrderedSet`: whether it `===`, whether it
  is mutable, and whether a later `add(_:)` to the receiver changes its count.
- P2. `mutableCopy()` of each: whether `===` (expected not), whether mutable, and whether adding to
  it leaves the receiver alone.
- P3. The members of a copy and of a mutable copy: whether each `===` the receiver's member at the
  same index.

### X: together

- X1. On a set of 50 numbers added in a fixed scrambled order: whether `for`-`in`,
  `enumerateObjects(_:)`, `objectEnumerator()`, `array` and `object(at:)` give the same order,
  recorded as one `Bool` per pair and the order once; whether `reverseObjectEnumerator()`,
  `reversed` and `enumerateObjects(options: .reverse)` give its reverse.
- X2. `objects(at:)` with every index equals `array` (one `Bool`), and `index(of:)` of each member
  equals its position (one `Bool`), on the set of X1.
- X3. After `sort(comparator:)` of the set of X1, `contains(_:)` and `index(of:)` of each member
  agree with its new position (one `Bool`).

## Boundaries and interactions of each symbol

- `init()` of both classes: K1, C1.
- `init(objects:count:)` (both) and the mutable one: K2, C8.
- `init(array:)`, `init(array:copyItems:)`, `init(array:range:copyItems:)`: C2–C4, C11, K3, C10.
- `init(object:)`: Q3, K3, C10.
- `init(orderedSet:)` and its two forms: C5, K3, C10.
- `init(set:)`, `init(set:copyItems:)`: C6, K3, K8.
- `init(objects:)`, `init(arrayLiteral:)`, `ExpressibleByArrayLiteral`: C7, K3.
- `init(capacity:)`: C9.
- `init(coder:)`, `NSCoding`, `NSSecureCoding`: compile probes only; behaviour in
  `Foundation/NSCoding`.
- `count`, `contains(_:)`, `index(of:)`, `firstObject`, `lastObject`, `object(at:)`, the
  subscript getter, `objects(at:)`: Q1–Q6, X2, X3.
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
- Archiving and unarchiving, `init(coder:)`, secure coding: `Foundation/NSCoding`.
- Key-value coding and observing of an ordered set, and the members taking `NSPredicate`,
  `NSSortDescriptor` or answering `NSOrderedCollectionDifference`: not entries ("Not in this
  area").
- The order of the calls under `.concurrent`, and the thread they run on: no answer is stable;
  only counts and sorted contents are recorded (S7, E2, O2).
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

For example, `m[3] = "x"` on a three-member set appends (`m15_subscript_set_append`).
For the three `NSNumber` objects representing 1, 1.0 and true, the set keeps only the first
object by identity (`c11_numbers_equal_across_types`). After a member's text changes, neither
the old nor the new text is found (`q6_*`). With `de_DE`, `description(withLocale:)` prints
`1,5` (`t2_description_locale_german`).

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

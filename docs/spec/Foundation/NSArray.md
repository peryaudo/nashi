<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSArray

Spec memo for the classes `NSArray` and `NSMutableArray` (creation, access by index, searching
by equality, by identity, by a test and by binary search, enumeration with options and with
enumerators, comparing, deriving new arrays, sorting with functions, selectors and comparators,
joining and describing, the path filter, the key-value members, writing to and reading from
property list files, mutation, `isEqual`, hashing and copying, archiving), for the option set
`NSBinarySearchingOptions` and the type alias `Comparator` that their members take, and for the
bridging between Swift's `Array` and `NSArray`, element types included (PROMPT.md §7.6 step 2).

Every statement under "Documented behavior" is an own-words summary of the cited source; nothing
is quoted. "Unspecified" marks what the sources do not say; each such item states the inputs that
make the open answers differ and the value that tells them apart. The oracle's first run of the
area refused some spellings at build time ("What the oracle's build refused") and ended its
process on some calls ("Ended the process"). The statements that rest on an observation are
those two sections, the answers they give to K1, K2, K6, K7 and M13, and every sentence that
says "the oracle answered", "Answer" or names a golden (in D13, D21, D27, D29, D50 and the
items F8, G7, G8, G9, I7, I13, S8, T6, T8 and T10); everything else rests on the cited pages. Where the memo names what the
oracle found for `Foundation/NSDictionary`, it says so, and that is a fact about the dictionary
classes only; for arrays it is a reason to keep a case apart, not an answer. Where a documented
statement and a golden later disagree, the golden decides (PROMPT.md §3), and the statement is
then marked so.

This area started as a baseline (PROMPT.md §7.6). `Foundation/NSDictionary`,
`Foundation/NSCoding` and `Foundation/NSError` already use arrays in their probes (ADR-0055).
The target judge is enabled by listing this area in `conformance/TARGET_AREAS.txt`
(PROMPT.md §6.3, ADR-0142).

The reference pages say that an array is an ordered collection indexed from 0, that `nil` is
not an element, which members raise on an index or a range outside the array, that searching
by equality uses `isEqual(_:)` and searching by identity uses addresses, what `NSNotFound`
stands for, how the block members pass the element, its index and a stop flag, what `.reverse`
and `.concurrent` change, every rule of the binary search and its three options, how
`isEqual(to:)` and `firstObjectCommon(with:)` compare, that sorting answers a new array of the
same objects in ascending order, what `.stable` promises, how `description(withLocale:indent:)`
renders each element, which kinds of object a written property list may hold, that what is read
back is immutable below the array (the simulator disagrees, D13), how insertion by index set proceeds (with worked examples),
and how the replacing members grow and shrink the array. The archived "Collections Programming
Topics" adds that elements are kept by strong reference and not copied, how the copying members
treat the mutability of each level, that fast enumeration raises when the array is changed under
it, and that an exhausted enumerator stays exhausted. The Swift pages say which element types
bridge and when bridging copies. No source gives which object receives `isEqual(_:)` in a search
(two pages disagree), the result class or identity of copies and of derived arrays, the value of
`hash`, the exact text of any description, the raw values of the option constants, what the
members without a stated exception do at their edges (an empty range at the end, an index set
that reaches the count, `removeLastObject()` on an empty array, a negative capacity), the format
of a written file, the error of a failed read or write, the contents of a sort hint, or how
elements of mixed Swift types convert when an `NSArray` is cast to a typed `Array`.

## Sources

Fetched 2026-12-05, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the archived guide was read as the HTML
pages named. The exact URL of each symbol is in `api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [NA] | https://developer.apple.com/documentation/foundation/nsarray (overview: static and dynamic arrays, array literals, subscripting, the primitive methods and designated initializers of the class cluster; lists of members and conformances) |
| [NAm] | the member pages under [NA] that `api-docs` lists for `NSArray`, among them `init()`, `init(object:)`, `init(objects:count:)-5odxv`, `init(objects:count:)-7dct1`, `init(objects:)`, `init(array:)-o72h`, `init(array:)-9rh7`, `init(array:copyitems:)`, `init(arrayliteral:)`, `init(contentsof:)`, `init(contentsof:error:)`, `init(contentsoffile:)`, `init(contentsofurl:)-4641t`, `init(contentsofurl:)-5ar39`, `init(contentsofurl:error:)`, `init(coder:)`, `contains(_:)`, `count`, `firstobject`, `lastobject`, `object(at:)`, `subscript(_:)`, `objects(at:)`, `objectenumerator()`, `reverseobjectenumerator()`, `index(of:)`, `index(of:in:)`, both `indexofobjectidentical`, the three `indexofobject`, the three `indexesofobjects`, `index(of:insortedrange:options:usingcomparator:)`, the three `enumerateobjects`, `firstobjectcommon(with:)`, `isequal(to:)`, `adding(_:)`, `addingobjects(from:)`, `subarray(with:)`, `sortedarrayhint`, `sortedarray(_:context:)`, `sortedarray(_:context:hint:)`, `sortedarray(using:)-9nhh9`, `sortedarray(comparator:)`, `sortedarray(options:usingcomparator:)`, `componentsjoined(by:)`, `description`, `description(withlocale:)`, `description(withlocale:indent:)`, the three `write` pages, `pathsmatchingextensions(_:)`, `value(forkey:)`, `setvalue(_:forkey:)`, `makeiterator()`, `underestimatedcount` |
| [NM] | https://developer.apple.com/documentation/foundation/nsmutablearray (overview: the five primitive methods, subscripting; lists of members and conformances) |
| [NMm] | the member pages under [NM] that `api-docs` lists for `NSMutableArray`: `init()`, `init(capacity:)`, `init(coder:)`, `init(contentsofurl:)`, `init(objects:count:)`, `add(_:)`, `addobjects(from:)`, `insert(_:at:)-5dbx5`, `insert(_:at:)-73pln`, `removeallobjects()`, `removelastobject()`, `remove(_:)`, `remove(_:in:)`, `removeobject(at:)`, `removeobjects(at:)`, both `removeobject(identicalto:)`, `removeobjects(fromindices:numindices:)`, `removeobjects(in:)-4yb26`, `removeobjects(in:)-1udmn`, `replaceobject(at:with:)`, `replaceobjects(at:with:)`, both `replaceobjects(in:withobjectsfrom:)`, `setarray(_:)`, `exchangeobject(at:withobjectat:)`, `sort(_:context:)`, `sort(using:)-537vs`, `sort(comparator:)`, `sort(options:usingcomparator:)` |
| [BS] | https://developer.apple.com/documentation/foundation/nsbinarysearchingoptions and its pages `firstequal`, `lastequal`, `insertionindex`, `init(rawvalue:)` |
| [Cm] | https://developer.apple.com/documentation/foundation/comparator ; https://developer.apple.com/documentation/foundation/comparisonresult (overview) |
| [NF] | https://developer.apple.com/documentation/foundation/nsnotfound-4qp9h |
| [En] | https://developer.apple.com/documentation/foundation/nsenumerator (overview) and its pages `allobjects`, `nextobject()`; https://developer.apple.com/documentation/foundation/nsfastenumerationiterator |
| [EO] | https://developer.apple.com/documentation/foundation/nsenumerationoptions and its pages `concurrent`, `reverse` |
| [SO] | https://developer.apple.com/documentation/foundation/nssortoptions and its pages `concurrent`, `stable` |
| [SwA] | https://developer.apple.com/documentation/swift/array (section "Bridging Between Array and NSArray", and the sentence of "Growing the Size of an Array" on storage that is an `NSArray`) |
| [WFT] | https://developer.apple.com/documentation/swift/working-with-foundation-types (the table of bridged value types, casting with `as`) |
| [G-Ar] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Collections/Articles/Arrays.html (archived "Collections Programming Topics", chapter "Arrays": fundamentals, mutable arrays, using arrays, sorting, filtering) |
| [G-Cp] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Collections/Articles/Copying.html (chapter "Copying Collections": shallow and deep copies, copying and mutability) |
| [G-En] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Collections/Articles/Enumerators.html (chapter "Enumeration": fast enumeration, block enumeration, enumerators) |

The guide [G-*] was last updated in 2010 and written for Objective-C; it names the methods by
their selectors (`objectAtIndex:` is `object(at:)`, `initWithArray:copyItems:` is
`init(array:copyItems:)`, `indexOfObjectIdenticalTo:` is `indexOfObjectIdentical(to:)`,
`subarrayWithRange:` is `subarray(with:)`, `removeObjectsInRange:` is `removeObjects(in:)`,
`sortedArrayUsingFunction:context:` is `sortedArray(_:context:)`, `copyWithZone:` is
`copy(with:)`). Its statements about retain and release messages describe memory management and
are not taken as behavior. Several reference pages still show Objective-C examples; their
outcomes are taken, their code is not.

## Scope

### The declarations

141 entries of `api-docs/Foundation.json` describe the area, and all carry
`"area": "Foundation/NSArray"`. 124 were added by this unit. 14 were added by `Foundation/Bridge`
when `NSMutableArray` was declared for the target. They carried
`"area": "Foundation/Bridge"` until the listing item `Foundation/NSArray` moved them here
(ADR-0142 Decision 2, as `Foundation/NSString` moved the entry of its class). The 14 entries are `NSArray`
(the class), `NSArray.count`, `NSArray.object(at:)`, `NSArray.init()`, the conformances
`NSArray:NSCopying` and `NSArray:NSFastEnumeration`, `NSMutableArray` (the class),
`NSMutableArray.init()`, `NSMutableArray.init(capacity:)`, `NSMutableArray.add(_:)`,
`NSMutableArray.insert(_:at:)` (the form taking one object and an `Int`),
`NSMutableArray.removeLastObject()`, `NSMutableArray.removeObject(at:)`,
`NSMutableArray.replaceObject(at:with:)`. Their behavior is specified here all the same, and the
table of "Boundaries and interactions of each symbol" has a row for each.

The 124 entries of this unit (as corrected after the oracle's first build, "What the oracle's
build refused"):

- `NSArray` [NA], 59 members: the initializers `init(object:)`, `init(objects:count:)` (two:
  the designated one, whose pointer is optional, and a `convenience` one, whose pointer is
  not), `init(objects:)`, `init(array:)` (two: one taking `[Any]`, one taking `NSArray`),
  `init(array:copyItems:)`, `init(arrayLiteral:)`, `init(contentsOf:)`,
  `init(contentsOf:error:)`, `init(contentsOfFile:)`, `init(contentsOfURL:)`,
  `init(contentsOfURL:error:)` (the last two unavailable, see below), `init(coder:)`;
  `contains(_:)`, `firstObject`, `lastObject`; `subscript(_:)`, read-only (the declaration with
  a setter of the same page is the entry of `NSMutableArray`, below); `objects(at:)`, `objectEnumerator()`,
  `reverseObjectEnumerator()`; `index(of:)`, `index(of:in:)`, `indexOfObjectIdentical(to:)`,
  `indexOfObjectIdentical(to:in:)`, `indexOfObject(passingTest:)`,
  `indexOfObject(options:passingTest:)`, `indexOfObject(at:options:passingTest:)`,
  `indexesOfObjects(passingTest:)`, `indexesOfObjects(options:passingTest:)`,
  `indexesOfObjects(at:options:passingTest:)`,
  `index(of:inSortedRange:options:usingComparator:)`; `enumerateObjects(_:)`,
  `enumerateObjects(options:using:)`, `enumerateObjects(at:options:using:)`;
  `firstObjectCommon(with:)`, `isEqual(to:)`; `adding(_:)`, `addingObjects(from:)`,
  `subarray(with:)`; `sortedArrayHint`, `sortedArray(_:context:)`,
  `sortedArray(_:context:hint:)`, `sortedArray(using:)` (the form taking a `Selector`),
  `sortedArray(comparator:)`, `sortedArray(options:usingComparator:)`; `componentsJoined(by:)`,
  `description`, `description(withLocale:)`, `description(withLocale:indent:)`; `write(to:)`,
  `write(to:atomically:)`, `write(toFile:atomically:)`; `pathsMatchingExtensions(_:)`;
  `value(forKey:)`, `setValue(_:forKey:)`; `makeIterator()`, `underestimatedCount`;
  `customMirror`, recorded as the requirement of `CustomReflectable` (no page of its own); and
  12 conformances: `CVarArg`, `CustomDebugStringConvertible`, `CustomReflectable`,
  `CustomStringConvertible`, `Equatable`, `ExpressibleByArrayLiteral`, `Hashable`, `NSCoding`,
  `NSMutableCopying`, `NSObjectProtocol`, `NSSecureCoding`, `Sequence` (with the two of
  `Foundation/Bridge`, the 14 that [NA] lists and this memo takes).
- `NSMutableArray` [NM], 24 members: `init(objects:count:)`, `init(contentsOfURL:)`
  (unavailable), `init(coder:)`; `subscript(_:)` with a setter, from the page of [NAm];
  `addObjects(from:)`, `insert(_:at:)` (the form taking `[Any]` and an
  `IndexSet`); `removeAllObjects()`, `remove(_:)`, `remove(_:in:)`, `removeObjects(at:)`,
  `removeObject(identicalTo:)`, `removeObject(identicalTo:in:)`,
  `removeObjects(fromIndices:numIndices:)` (unavailable), `removeObjects(in:)` (two: one taking `[Any]`, one
  taking `NSRange`); `replaceObjects(at:with:)`, `replaceObjects(in:withObjectsFrom:range:)`,
  `replaceObjects(in:withObjectsFrom:)`, `setArray(_:)`; `exchangeObject(at:withObjectAt:)`;
  `sort(_:context:)`, `sort(using:)` (the form taking a `Selector`), `sort(comparator:)`,
  `sort(options:usingComparator:)`; and 15 conformances: the 14 of `NSArray` and
  `SendableMetatype` (the `Sendable` that [NM] lists was refused by the oracle's build and has
  no entry).
- `NSBinarySearchingOptions`, kind `struct` [BS]; its three constants `firstEqual`,
  `lastEqual`, `insertionIndex`; `init(rawValue:)`; and 8 conformances: `BitwiseCopyable`,
  `Equatable`, `ExpressibleByArrayLiteral`, `OptionSet`, `RawRepresentable`, `Sendable`,
  `SendableMetatype`, `SetAlgebra`.
- `Comparator`, kind `typealias` [Cm].

Each of the 124 entries but the four the oracle's build found unavailable names a compile probe
under `compileProbe` (120), as the entries of the earlier areas do; the probes themselves are
the probe author's stage. Each of the 14 entries moved from `Foundation/Bridge` names one too:
`compile_class_NSArray` (`class NSArray` is the entry ADR-0142 counts),
`compile_class_NSMutableArray`, `compile_NSArray_count`, `compile_NSArray_object_at`,
`compile_NSArray_init`, `compile_NSArray_conforms_nscopying`,
`compile_NSArray_conforms_nsfastenumeration`, `compile_NSMutableArray_init`,
`compile_NSMutableArray_init_capacity`, `compile_NSMutableArray_add`,
`compile_NSMutableArray_insert_at_2` (`compile_NSMutableArray_insert_at` is the probe of the form
taking an `IndexSet`), `compile_NSMutableArray_removeLastObject`,
`compile_NSMutableArray_removeObject_at` and `compile_NSMutableArray_replaceObject_at_with`.
The five entries of `Array` with the bridge methods (`Array._ObjectiveCType` and the four
`_bridgeToObjectiveC`/`_…BridgeFromObjectiveC` members, from Apple's Swift sources) stay in
`Foundation/Bridge`, because they are members of `Array` and not of these classes.

Three entries of the area are in neither group. `NSArray:_HasCustomAnyHashableRepresentation`
and `NSArray._toCustomAnyHashable()` were added later by the work on `AnyHashable` of
`Foundation/NSDictionary`. `NSObject.classForCoder` was added because the probes of F8 and F10
call it: its page
(https://developer.apple.com/documentation/objectivec/nsobject-swift.class/classforcoder)
declares `var classForCoder: AnyClass { get }`, names the platforms without the versions that
introduced it (so the entry records no availability), says that `NSObject` answers the
receiver's class, that subclasses override it to substitute another class during coding, and
that the private classes of a class cluster substitute their public superclass. Its compile
probe is `compile_NSObject_classForCoder`, and F8 and F10 record its behavior for the
receivers listed below. See [NSCoding](NSCoding.md) Y15 for archived collection classes.

### Decisions taken from the pages

- Availability is as each page gives it. From iOS 2.0: the two classes and most members,
  `NSBinarySearchingOptions`, `Comparator`. From 4.0: `firstObject` and the block members (the
  three `indexOfObject`, the three `indexesOfObjects`, the binary search, the three
  `enumerateObjects`, `sortedArray(comparator:)`, `sortedArray(options:usingComparator:)`,
  `sort(comparator:)`, `sort(options:usingComparator:)`). From 8.0: the Swift-overlay members
  (`init(arrayLiteral:)`, `init(objects:)`, `init(array:)` taking `NSArray`, `makeIterator()`,
  `underestimatedCount`). From 11.0: `write(to:)`, `init(contentsOf:error:)`,
  `init(contentsOfURL:error:)`.
- Deprecated as of iOS 27.3, later than the oracle's runtime, so not deprecated there:
  `init(contentsOf:)`, `init(contentsOfURL:)` of `NSArray`, `init(contentsOfFile:)`,
  `write(to:atomically:)`, `write(toFile:atomically:)`. The entries carry `deprecated: true` and
  `deprecatedAt` as the pages give them, as `Foundation/NSDictionary` does for its five.
  `init(contentsOfURL:)` of `NSMutableArray` is not marked deprecated on its page and its entry
  is not either.
- `removeObjects(fromIndices:numIndices:)` is deprecated on its page from iOS 4.0 (introduced
  2.0), with `removeObjects(at:)` named as its replacement; the page lists no macOS, and the
  entry carries `null` for macOS. Whether it still builds is item K6. The oracle's build found
  it unavailable in iOS; the entry is corrected to that ("What the oracle's build refused").
- [NAm] has two pages for `init(contentsOfURL:)` of `NSArray` with the same signature, one
  declared `convenience`; one entry is kept, the `convenience` one, as `Foundation/NSDictionary`
  did. [NAm] also has two pages for the throwing initializer, `init(contentsOf:error:)` and
  `init(contentsOfURL:error:)`; both are entries, and which spelling builds is item K2. For the
  dictionary classes the oracle's build refused every `contentsOfURL` spelling as renamed in
  Swift 3 (`docs/spec/Foundation/NSDictionary.md`, "What the oracle's build refused"); that is
  not a fact about arrays, so the three entries here are as the pages give them, and each such
  spelling is built in a compile probe of its own, apart from everything else, so that a
  refusal costs one probe and corrects one entry (PROMPT.md §7.2 step 1). The oracle's build refused
  all three, as for the dictionary classes; the entries are corrected ("What the oracle's build
  refused").
- [NAm] gives the subscript one page with two declarations, one read-only and one with a
  setter, and [NM] has no subscript page although its overview describes subscripting. Both
  declarations are entries of `NSArray` as the page gives them; to which class the setter
  belongs is item K1, and the entry is renamed or removed by the compiler's answer (R28). The
  compiler's answer: the assignment builds on `NSMutableArray` and not on `NSArray`, so the
  entry with the setter is renamed to `NSMutableArray.subscript(_:)`, still citing the page of
  [NAm].
- `init(objects:count:)` has three pages: the designated initializer of `NSArray` (pointer
  optional), a `convenience` one of `NSArray` (pointer not optional), and one of
  `NSMutableArray` (pointer not optional). All three are entries; which a call resolves to is
  item K5.
- The declarations are kept as the pages spell them: `@nonobjc` on `init(array:)` taking
  `NSArray` and on `underestimatedCount`, `required convenience` on `init(arrayLiteral:)`,
  `final` on `makeIterator()`, the default arguments `= []` of the options parameters,
  `error: ()` on the throwing initializers, the unlabeled function parameter of
  `sortedArray(_:context:)` and `sort(_:context:)` with its `Int` result.
- [NA] lists `Copyable`, `Escapable`, `CKRecordValue` and `CKRecordValueProtocol` among the
  conformances of `NSArray`. None is an entry: the first two are what every type has, as in the
  earlier areas, and the other two belong to CloudKit. [NA] lists no `Sendable` for `NSArray`;
  [NM] lists `Sendable` and `SendableMetatype` for `NSMutableArray`, and the entries follow the
  page. For `NSMutableDictionary` the oracle's build refused the `Sendable` conformance; for
  arrays that is item K7, and its compile probe stands apart for the same reason as above.
  The oracle's build refused it for `NSMutableArray` too, and the entry is removed.
- `NSEnumerationOptions`, `NSSortOptions`, `NSEnumerator` and `NSFastEnumerationIterator` are
  entries of `Foundation/NSDictionary`, and `NSNotFound` is an entry of `Foundation/NSString`;
  the members here that take or return them rest on those entries. `ComparisonResult`, `NSRange`,
  `IndexSet`, `Data`, `URL`, `Selector`, `ObjCBool` and `NSCoder` are used as the types of
  parameters and results and are not entries of this area.

### Not in this area

- `filtered(using:)` of `NSArray` and `filter(using:)` of `NSMutableArray` [NAm], [NMm]: they
  take an `NSPredicate`; they belong to the area that takes that class. No BACKLOG line names it
  yet.
- `sortedArray(using:)` and `sort(using:)` in the forms taking `[NSSortDescriptor]`: the area
  that takes `NSSortDescriptor`. No BACKLOG line names it yet.
- The six key-value observing members of [NAm] (`addObserver(_:forKeyPath:options:context:)`,
  both `addObserver`/`removeObserver` forms with `toObjectsAt`/`fromObjectsAt`, the three other
  `removeObserver` forms): key-value observing is not part of M4's Foundation areas; four of the
  pages say only that the call raises because arrays are not observable.
- `shuffled()` and `shuffled(using:)`: GameplayKit adds them (the second takes a
  `GKRandomSource`), and the first is random.
- `NSOrderedCollectionDifference`, `NSOrderedCollectionDifferenceCalculationOptions` and their
  kin, which [NA] links: no member of `NSArray` that [NA] lists for Swift takes or returns them.
- `makeObjectsPerformSelector:` and `arrayWithObjects:` with a `nil` terminator, which [G-Ar]
  and [NA] mention: no Swift page.
- `NSEnumerator`, `NSFastEnumerationIterator`, `NSEnumerationOptions`, `NSSortOptions` as types:
  `Foundation/NSDictionary`. Here they are reached through the members of the array classes, and
  what an array's enumerators answer is specified here.
- `NSFastEnumeration`, `NSFastEnumerationState` and `countByEnumerating(with:objects:count:)`:
  entries of `Foundation/Bridge`; here fast enumeration is reached only through `for`-`in`,
  `makeIterator()` and `NSFastEnumerationIterator`.
- `NSPointerArray`, `CFArray`, `CFMutableArray` and toll-free bridging [NA], [NM], [G-Ar]: other
  types.
- `NSDictionary`, `NSSet`, `NSNull`, `NSNumber`, `NSString`, `NSData`, `NSDate`,
  `PropertyListSerialization`, `NSKeyedArchiver`, `NSKeyedUnarchiver`, `FileManager`: used here
  as elements and as tools (to read a written file, to archive, to make a temporary file).
- Key-value coding beyond what `value(forKey:)` and `setValue(_:forKey:)` of these classes say
  (key paths, the collection operators): `Foundation/KVC`.
- Subclassing `NSArray` or `NSMutableArray` ([NA], [NM] "Subclassing Notes"): what a subclass
  must override is recorded as D4; of a subclass of the probe's own only its coding classes are
  asked (F10).

## Documented behavior

### Arrays and elements

- D1. An array is an ordered collection of objects. `NSArray` is static: once made, no element
  can be added, removed or replaced. `NSMutableArray` is dynamic and adds insertion, removal and
  replacement to what it inherits [NA], [NM], [G-Ar]. The elements need not be of one class, and
  the mutability of the array says nothing of the mutability of an element: an element that can
  change can be changed while it sits in an immutable array [G-Ar].
- D2. `nil` is not a valid element [NA]. In Swift the parameters that take an element are of
  type `Any`, not optional, so no call can pass `nil`; the exceptions that [NAm] and [NMm]
  document for a `nil` object (`adding(_:)`, `add(_:)`, `insert(_:at:)`,
  `replaceObject(at:with:)`, the binary search) cannot be reached from Swift.
- D3. An element is kept by strong reference and is not copied when it enters the array; the
  one exception is `init(array:copyItems:)` with `true` [G-Ar].
- D4. Both classes front a class cluster. A subclass of `NSArray` must override `count` and
  `object(at:)`, on which every other member rests, and its initializer calls `init()` or
  `init(objects:count:)`, the designated initializers [NA], [G-Ar]. A subclass of
  `NSMutableArray` must also override its five primitive methods: `insert(_:at:)`,
  `removeObject(at:)`, `add(_:)`, `removeLastObject()`, `replaceObject(at:with:)` [NM], [G-Ar].
- D5. Indexes start at 0 [G-Ar]. `count` is the number of elements [NAm].
- D6. In Swift an `NSArray` can be written as an array literal, the class being expressible by
  one [NA]; `init(arrayLiteral:)` makes an instance from the listed elements [NAm]. An element
  can be read by subscript, which behaves as `object(at:)` does [NA], [NAm]; [NM] says the same
  of a mutable array and names `replaceObject(at:with:)` beside it.

### Creating

- D7. `init()` makes an array; an immutable one made this way cannot be changed afterwards. It is
  a designated initializer of both classes [NAm], [NMm].
- D8. `init(object:)` makes an array whose only element is the given object [NAm].
- D9. `init(objects:count:)` takes the first `count` objects of a C array, in their order, up to
  but not including the one at index `count`. The count must not be negative and must not exceed
  the number of objects the C array holds [NAm]. The designated form says the object returned
  may differ from the receiver.
- D10. `init(array:)`, in both forms, makes an array that holds the objects of the given array;
  the object returned may differ from the receiver [NAm]. With it an array of one mutability is
  made from one of the other [G-Ar].
- D11. `init(array:copyItems:)`: with `false` the new array holds the same objects. With `true`
  each object is sent `copy(with:)` and the copies are held instead; the objects must adopt
  `NSCopying` [NAm], and an object that does not is a runtime error [G-Cp]. The copy goes one
  level deep: with `true` the elements become immutable copies, with `false` their mutability is
  untouched, and in both cases every deeper level keeps the mutability it had [NAm], [G-Cp].
  Either way the new array itself has the mutability of the class it was made as [G-Cp].
- D12. `init(objects:)` has a declaration (a variadic list of `Any`) and no text [NAm].
- D13. `init(contentsOf:)` and `init(contentsOfFile:)` read a file that the writing members
  produced and answer `nil` when the place cannot be opened or its contents cannot be parsed
  into an array. The file must hold only property list objects, and the objects inside the
  result are immutable even when the array itself is mutable [NAm]. [NMm] says the same of
  `init(contentsOfURL:)` of `NSMutableArray`, whose result is a mutable array. The pages of
  `NSArray` list `NSString`, `NSData`, `NSArray` and `NSDictionary` as the property list
  objects; the page of `NSMutableArray` adds `NSDate` and `NSNumber`.
  The simulator contradicts the immutability (PROMPT.md §3; the golden decides): for every
  reading initializer, `NSArray(contentsOfFile:)` and `NSMutableArray`'s `init(contentsOf:)`
  and `init(contentsOfFile:)` alike, the archive readings of F8 (goldens `f8_archive_nsarray`,
  `f8_archive_mutable_contentsOf`, `f8_archive_mutable_contentsOfFile`, against the controls
  `f8_archive_control_immutable` and `f8_archive_control_mutable`) show the array itself, the
  nested array and the dictionary mutable; only the string element comes back immutable (its
  `classForKeyedArchiver` and `classForCoder` are `NSString`, goldens `f8_string_class_*`).
- D14. `init(contentsOf:error:)`, `init(contentsOfURL:error:)`, `init(contentsOfURL:)` of
  `NSArray`, `init(coder:)` of both classes, `init(objects:count:)` of `NSMutableArray` and
  `write(to:)` have declarations and no text [NAm], [NMm].
- D15. `init(capacity:)` makes a mutable array with room for the given number of objects. The
  number is only the initial capacity: the array grows as needed [NMm], and its count is still
  0, so nothing can be inserted beyond index 0 of a fresh one [NMm `insert(_:at:)`]. It is a
  designated initializer.

### Reading

- D16. `object(at:)` answers the object at the index; an index equal to or greater than `count`
  raises a range exception [NAm]. The subscript says the same [NAm].
- D17. `firstObject` and `lastObject` answer the first and the last object, and `nil` when the
  array is empty [NAm].
- D18. `objects(at:)` answers the objects at the indexes of the set, in ascending order of
  index. An index of the set outside the array raises a range exception [NAm].
- D19. `contains(_:)` checks each element from index 0 for equality with the object, by
  `isEqual(_:)`, until one matches or the array ends, and answers whether one matched. The page
  points to `indexOfObjectIdentical(to:)` compared with `NSNotFound` as the test for one
  particular instance [NAm].

### Finding

- D20. `NSNotFound` is the value the searching members answer when nothing is found; it is
  defined as the greatest `Int` [NF].
- D21. `index(of:)` answers the lowest index whose element equals the object, and `NSNotFound`
  when none does. [NAm] says that, from index 0, each element is handed as the argument of an
  `isEqual(_:)` message sent to the object searched for; [G-Ar] says the `isEqual:` message is
  sent to the elements. G7 settles it for [NAm]: the searched object receives `isEqual(_:)`
  with each element as the argument, and the elements receive none (goldens
  `g7_index_of_receiver` and `g7_contains_receiver`: two calls to the searched box, none to any
  element, for `index(of:)` and for `contains(_:)`); the statement of [G-Ar] does not hold.
- D22. `index(of:in:)` does the same within a range, from the range's location to its end, and
  answers `NSNotFound` when nothing in the range equals the object. A range that does not lie in
  the array raises a range exception [NAm].
- D23. `indexOfObjectIdentical(to:)` and `indexOfObjectIdentical(to:in:)` answer the lowest index
  (in the array, in the range) whose element is the very object given, two objects being
  identical when their addresses are the same; `NSNotFound` when there is none [NAm]. In the
  example of [G-Ar], an array holds three strings of which the second and third are equal and
  distinct: searching for the third by equality answers 1, by identity 2.
- D24. The block of the test members receives the element, its index, and a pointer to a stop
  flag, and answers whether the element passes. Setting the flag to `true` stops further
  enumeration; the block that set it still runs to its end; with `.concurrent` the enumeration
  ends once the blocks already running finish. The flag is only ever to be set to `true` [NAm].
- D25. `indexOfObject(passingTest:)` answers the lowest index whose element passes, and
  `NSNotFound` when none does; the block answering `true` ends the processing of the array
  [NAm].
- D26. `indexOfObject(options:passingTest:)`: without options the enumeration runs serially from
  the first element to the last and the index of the first passing element is answered; with
  `.reverse` the last passing element's index is answered; `NSNotFound` when none passes [NAm].
- D27. `indexOfObject(at:options:passingTest:)` enumerates only the indexes of the set, by
  default serially from the first to the last of them, and its page says it answers the lowest
  index whose element passes, `NSNotFound` when none does [NAm]. The page does not repeat what
  the page of D26 says of `.reverse` (item I7). The simulator contradicts "lowest" under
  `.reverse` (PROMPT.md §3): with the set {0, 1, 2, 3}, the test "even" and `.reverse` it
  answers 3, handing only index 3 to the block (golden `i7_at_options_reverse`), so the option
  acts as in D26: the highest passing index of the set is answered.
- D28. `indexesOfObjects(passingTest:)`, `indexesOfObjects(options:passingTest:)` and
  `indexesOfObjects(at:options:passingTest:)` answer the set of all indexes (of the array, of the
  given set) whose elements pass, and an empty set when none does [NAm].
- D29. `index(of:inSortedRange:options:usingComparator:)` searches a range of an array that is
  already sorted by the same comparator; on an array that is not, the result is undefined [NAm].
  Without `.insertionIndex`: an object that is found answers the index of some matching element
  when neither `.firstEqual` nor `.lastEqual` is given, the lowest index of the equal elements
  with `.firstEqual`, the highest with `.lastEqual`; an object that is not found answers
  `NSNotFound`. With `.insertionIndex` the answer is where the object would be inserted to keep
  the order: for an object that is found, with neither of the other options an index that
  equals a matching element's or is one greater (the simulator answers the matching element's
  index, item I13, golden `i13_insertion_present_5`), with `.firstEqual` the lowest index of the
  equal elements, with `.lastEqual` the highest index of the equal elements (as the page words
  it); for an object that is not found, the index of the least element greater than it, or the
  end of the array (of the range) when it is greater than all [NAm]. The simulator contradicts
  the `.lastEqual` case (item I13, PROMPT.md §3): on 1, 3, 5, 5, 5, 7, 9, searching for 5 with
  `[.insertionIndex, .lastEqual]` answers 5, the place after the last equal element, not 4
  (golden `i13_insertion_last_5`).
- D30. The binary search raises: a range exception when the range's location plus its length
  exceeds the count, and an invalid-argument exception when both `.firstEqual` and `.lastEqual`
  are given [NAm].
- D31. `NSBinarySearchingOptions` has three constants: `firstEqual` (answer the first of the
  equal objects in the range), `lastEqual` (the last), `insertionIndex` (answer where to insert
  to keep the array sorted) [BS].

### Enumerating

- D32. `enumerateObjects(_:)` runs the block for each element from the first to the last,
  synchronously, with the element, its index and the stop flag of D24 [NAm].
- D33. `enumerateObjects(options:using:)` does the same; `.concurrent` and `.reverse` change it
  [NAm]. `.reverse` asks for the reverse order and is defined for arrays; `.concurrent` asks for
  concurrent calls, whose order is then undefined, is a hint that may be ignored, and needs a
  block that is safe to call concurrently; the two together are undefined [EO].
- D34. `enumerateObjects(at:options:using:)` runs the block only for the indexes of the set, by
  default serially from the first to the last of them, synchronously [NAm].
- D35. `objectEnumerator()` answers an enumerator that hands out the elements from index 0
  upwards; `reverseObjectEnumerator()` one that hands them out from the highest index down to 0.
  A mutable array must not be changed while either is in use [NAm]. `nextObject()` answers the
  next object and `nil` once all are enumerated; an exhausted enumerator cannot be reset
  [En], [G-En]. `allObjects` answers the objects not yet enumerated, in the enumerator's order,
  and exhausts the enumerator [En]. The enumerator keeps its collection alive until it is
  exhausted [En].
- D36. Fast enumeration of an array yields its elements, and raises when the array is changed
  during it [G-En]. In Swift the class is a `Sequence` [NA]; `makeIterator()` answers an
  `NSFastEnumerationIterator`, and `underestimatedCount` is a value not greater than the number
  of elements [NAm].

### Comparing, deriving, copying

- D37. `isEqual(to:)` is `true` when both arrays hold the same number of objects and the objects
  at each index satisfy `isEqual(_:)` [NAm].
- D38. `firstObjectCommon(with:)` answers the first object of the receiver that equals, by
  `isEqual(_:)`, some object of the other array, and `nil` when there is none [NAm].
- D39. `adding(_:)` answers a new array that is the receiver's contents with the object at the
  end; `addingObjects(from:)` answers one with the other array's objects at the end [NAm].
- D40. `subarray(with:)` answers a new array of the elements within the range; a range not
  within the array raises a range exception [NAm].
- D41. `copy(with:)` makes a shallow copy whose surface is immutable; the elements are shared,
  and every deeper level keeps its mutability [G-Cp]. Archiving and unarchiving keeps the
  mutability of every level [G-Cp]. Both classes adopt `NSCopying`, `NSMutableCopying` and
  `NSCoding` [NA].

### Sorting

- D42. `Comparator` is the type of a block that takes two objects and answers a
  `ComparisonResult` saying how they are ordered [Cm]; `ComparisonResult` says how the first of
  two items is ordered relative to the second [Cm].
- D43. `sortedArray(comparator:)` and `sortedArray(options:usingComparator:)` answer an array of
  the receiver's elements in ascending order as the block decides [NAm]. `.stable` makes
  elements that compare equal keep their original order; without it they may or may not;
  `.concurrent` is a hint that may be ignored and needs a block safe to call concurrently [SO].
- D44. `sortedArray(_:context:)` answers a new array in ascending order as a comparison function
  decides. The function receives two elements and the context value on every call and answers
  ascending when the first is smaller, descending when it is larger, same when they are equal;
  in Swift its result is an `Int`. The new array holds the same objects, not copies [NAm].
- D45. `sortedArray(_:context:hint:)` answers the same as D44 and uses a hint to be faster on an
  array that was sorted and has changed little. The hint is taken from `sortedArrayHint` (a
  `Data`) while the array is sorted and kept until needed; computing it assumes that the
  elements implement `hash` [NAm], [G-Ar]. The page describes the hint as the hashes of the
  elements, one per element.
- D46. `sortedArray(using:)` with a selector answers a new array in ascending order, the
  selector being sent to an element with another element as its argument and answering a
  comparison result; the new array holds the same objects [NAm]. The page's example sorts
  strings with `caseInsensitiveCompare(_:)`.
- D47. `sort(_:context:)`, `sort(using:)`, `sort(comparator:)` and
  `sort(options:usingComparator:)` of `NSMutableArray` sort the receiver itself in ascending
  order by the same means [NMm], [G-Ar].

### Text, paths, key-value members

- D48. `componentsJoined(by:)` answers the elements with the separator placed between them, and
  the empty string for an empty array; every element must answer `description`. The page's
  example joins the three strings `here`, `be`, `dragons` with a space into `here be dragons`
  [NAm].
- D49. `description` is the contents formatted as a property list [NAm].
  `description(withLocale:)` answers the same kind of text; the locale is an `NSLocale`, an
  `NSDictionary` of formatting options, or `nil` for no formatting of the elements [NAm].
- D50. `description(withLocale:indent:)` renders the elements in order from first to last. For
  each element: a string is used as it is; otherwise, if the element responds to
  `description(withLocale:indent:)`, that is called; otherwise, if it responds to
  `description(withLocale:)`, that is called; otherwise its `description`. The page says of the
  level that 0 indents with four spaces and 1 with a tab [NAm].
  The simulator contradicts both statements (PROMPT.md §3). No level produces a tab: on the
  strings `a`, `b`, level 0 puts the brackets at the margin and the elements four spaces in,
  level 1 puts four spaces before the brackets and eight before the elements, level 2 eight and
  twelve (goldens `t6_indent_0_flat`, `t6_indent_1_flat`, `t6_indent_2_flat`; the nested forms
  are the `t6_*_nested` goldens). And for an element of the probe's own that answers
  `description`, `description(withLocale:)` and `description(withLocale:indent:)` with three
  different letters, every one of the nine readings of T8 (and the readings with a locale that
  is not `nil`) shows the letter of `description`: the order of this paragraph is not followed
  for such an element (goldens `t8_order_*`).
- D51. `pathsMatchingExtensions(_:)` answers the elements of the receiver whose file name
  extension is one of the given extensions, which are written without the dot [NAm].
- D52. `value(forKey:)` answers an array of what `value(forKey:)` with that key answers for each
  element, with `NSNull` in the place of every element that answers `nil` [NAm].
  `setValue(_:forKey:)` calls `setValue(_:forKey:)` with the value and key on each element
  [NAm].

### Files

- D53. `write(toFile:atomically:)` and `write(to:atomically:)` answer `true` when the file was
  written. With `atomically` the contents go to an auxiliary file that is then renamed, so that
  an existing file is never left damaged. `write(toFile:atomically:)` first checks, through
  every level, that all contained objects are property list objects, and answers `false` when
  one is not. A file so written can be read with `init(contentsOfFile:)` or `init(contentsOf:)`
  [NAm]. A tilde in the path is not expanded [NAm].

### Changing a mutable array

- D54. `add(_:)` puts the object at the end [NMm]. `addObjects(from:)` puts the other array's
  objects at the end [NMm].
- D55. `insert(_:at:)` with one object puts it at the index and moves the element there and all
  after it up by one. The index may be at most the count; a greater one raises a range exception
  [NMm].
- D56. `insert(_:at:)` with an array and an index set inserts each object in turn at the
  corresponding index of the set, taken in ascending order, each insertion being made after the
  earlier ones; the set must have as many indexes as there are objects. An index may therefore
  exceed the old count only if it equals the count the array has by then [NMm]. The page's
  examples, on the four strings `one`, `two`, `three`, `four`: inserting `a`, `b` at {1, 3}
  gives `one a two b three four`; at {4, 5} gives `one two three four a b`; at {5, 6} fails as
  out of bounds; inserting `a`, `b`, `c` at {1, 2, 4} gives `one a b two c three four`, and at
  {1, 2, 6} gives `one a b two three four c`.
- D57. `removeAllObjects()` empties the array; `removeLastObject()` removes the element with the
  highest index [NMm].
- D58. `remove(_:)` removes every element equal to the object by `isEqual(_:)` and does nothing
  when there is none. `remove(_:in:)` does so within a range; a range beyond the array raises a
  range exception [NMm].
- D59. `removeObject(at:)` removes the element at the index and moves every later element down
  by one; an index beyond the end raises a range exception [NMm].
- D60. `removeObjects(at:)` removes the elements at the indexes of the set, the indexes meaning
  positions in the array as it is when the call is made; they must lie within the array. The
  page's example removes {1, 3} from `one a two b three four` and leaves
  `one two three four` [NMm].
- D61. `removeObject(identicalTo:)` and `removeObject(identicalTo:in:)` remove every element (of
  the array, of the range) that is the very object given, by address, and do nothing when there
  is none; a range beyond the array raises a range exception [NMm].
- D62. `removeObjects(fromIndices:numIndices:)` removes the elements at the indexes of a C
  array, whose length is the second argument; it is deprecated in favor of `removeObjects(at:)`
  [NMm].
- D63. `removeObjects(in:)` with an array removes the receiver's elements that are in the other
  array, as `remove(_:)` would for each, and does nothing for objects the receiver lacks; it
  assumes the other array's elements answer `hash` and `isEqual(_:)`. `removeObjects(in:)` with
  a range removes the elements of the range [NMm]. In the example of [G-Ar] a mutable array gets
  one object added, a second inserted at 0, a third inserted at 1 and a fourth added; removing
  the range at location 1 of length 2 leaves the second and the fourth.
- D64. `replaceObject(at:with:)` puts the object in the place of the element at the index; an
  index beyond the end raises a range exception [NMm].
- D65. `replaceObjects(at:with:)` replaces the elements at the indexes of the set with the given
  objects, index and object being paired in the same order; the set must have as many indexes as
  there are objects [NMm].
- D66. `replaceObjects(in:withObjectsFrom:)` replaces the elements of the range with all objects
  of the other array, and `replaceObjects(in:withObjectsFrom:range:)` with those of a range of
  the other array. The two lengths need not agree: surplus elements of the receiver's range are
  removed, and surplus objects of the other array are inserted [NMm].
- D67. `setArray(_:)` makes the receiver's elements those of the other array [NMm].
  `exchangeObject(at:withObjectAt:)` swaps the elements at the two indexes [NMm].

### Bridging

- D68. `Array` is the Swift value type for both `NSArray` and `NSMutableArray`; a value of one
  is cast to the other with `as` [WFT]. An `Array` bridges to `NSArray` when its element type is
  a class, an `@objc` protocol, or a type that bridges to a Foundation type; the page's example
  says the compiler refuses the cast of an array of optional strings, whose element type does
  not bridge [SwA]. Answer of the oracle (item B12), which decides over the page: the cast of a
  `[String?]` builds in `b12_optional_strings_builds`. The direct cast in
  `b12_optional_strings` yields two elements: an `NSString` with text `a` and an `NSNull`.
  B8 separately shows `NSNull` for a missing optional bridged through `[Any]`.
- D69. Bridging an `Array` to `NSArray` takes constant time when the elements are already
  instances of a class or an `@objc` protocol, and time and space proportional to the count
  otherwise [SwA].
- D70. Bridging an `NSArray` to an `Array` whose element type is a class or an `@objc` protocol
  first calls `copy(with:)` on the array to get an immutable copy. For an array that is already
  immutable the copy is usually the same object, and then the `Array` and the `NSArray` share
  storage [SwA]. When the element type is not a class but bridges to a Foundation type (`Int`,
  for one), the elements are copied into contiguous storage, each bridged once [SwA].
- D71. `ContiguousArray` and `ArraySlice` do not bridge [SwA]. The oracle's compiler refuses
  `as NSArray` on both (item B12; "What the oracle's build refused"). The B12 run-time casts
  through `Any` return `nil` in `b12_contiguous` and `b12_slice`. The `AnyObject`
  conversions in `b12_contiguous_builds` and `b12_slice_builds` both record `false`
  for `is NSArray`.

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- **Record Swift values only.** `Bool`, `Int`, `String`, `Double`, and arrays and string-keyed
  dictionaries of them. Never hand an `NSArray`, an `NSString`, an `NSNumber`, an `IndexSet`, an
  `AnyHashable` or a value of type `Any` to the recorder (`nashi-probe-author.md` R58). An element
  is recorded by converting it in the probe: `as? String` for a string, `(x as? NSNumber)?.intValue`
  or `.doubleValue` for a number, `is NSNull` as a `Bool`; an absent value as `nil` through an
  optional, or, where an item asks, as a `Bool` "is nil" first. An `IndexSet` is recorded as the
  array of its members in ascending order. The contents of an array are recorded in the array's
  own order, which is defined (D1); nothing is sorted before it is recorded unless an item says
  so.
- **`NSNotFound`** is recorded as the `Bool` `result == NSNotFound`, and in one case of I1 also
  as the `Bool` `NSNotFound == Int.max`; the number itself is never recorded as the answer of a
  search.
- **The usual arrays.** Unless an item says otherwise, "the strings `a` to `e`" is an `NSArray`
  made with `NSArray(array:)` from a Swift array of the five one-letter strings, and "the
  numbers 1 to n" one made the same way from `Int`s; a mutable array is made with
  `NSMutableArray(array:)` from the same. Items of group B say which arrays are bridged with
  `as` instead.
- **The probe's own classes.** `Box` is a `final class` inheriting from `NSObject` with one
  stored integer `v` and one stored integer `tag`, `isEqual(_:)` and `hash` overridden to
  compare and hash `v` alone, and a counter of `isEqual(_:)` calls kept in the instance. Two
  boxes with the same `v` are equal and distinct. `CopyBox` is a `Box` that adopts `NSCopying`
  with a counter of `copy(with:)` calls kept in the instance (or in an object the probe holds),
  never in a global; its `copy(with:)` answers a new instance or `self` as the item says. No
  probe records the name of such a class.
- **Identity** is observed with `===` on two `AnyObject`s that are both alive at that point;
  every object whose identity matters is kept in a constant to the end of the probe, and an
  object meant to differ from another is made while the other still lives
  (`nashi-probe-author.md` R67). Identity is asked only of objects of the probe's own classes and of
  arrays; never of strings or numbers that came from Swift values (N6).
- **Hash values** are recorded as equalities between two hashes or with a count, never as
  numbers.
- **Class and mutability** of a result are recorded only through `isKind(of:)` or `is` with a
  public class the probe names (`NSMutableArray`, `NSArray`, `NSMutableString`,
  `NSMutableDictionary`, `NSNumber`, `NSString`, `NSNull`), never through `type(of:)` or a class
  name, which give private class names.
  `isKind(of:)` names the class an object belongs to, which for an object of a class cluster need
  not tell whether it can change: the first oracle run answered `true` for
  `isKind(of: NSMutableArray.self)` and `isKind(of: NSMutableDictionary.self)` on every level of
  an array read from a file, whichever class read it (F8). Whether `copy()` answers the very
  object is no reading of mutability either: Q6 shows an immutable array made with
  `init(array:)` answering itself, but no page says that every immutable object does (D70 says
  only that it usually is so of what bridging copies, which W5 records as such), and the
  second run of F8 answered a new object for the array, the nested array and the dictionary
  read from a file whichever class read it. Where mutability is the question, a probe archives
  the object with `NSKeyedArchiver`, unarchives it allowing the immutable and the mutable class
  of each kind it holds, and records `isKind(of:)` of the mutable class on each level of what
  comes back: archiving keeps the mutability of every level (D41), and R1 and R2 show the
  reading answering `false` for an immutable array and `true` for a mutable one. A probe that
  uses this reading on objects of a kind R1 and R2 do not cover has a control probe beside it
  that applies it to objects made in memory of the immutable and of the mutable classes. The
  F8 controls show the reading separating dictionaries but not strings: an `NSString` made with
  `init(string:)` comes back `isKind(of: NSMutableString.self)` too. For a string the probe
  instead records whether `classForKeyedArchiver` and `classForCoder`
  (https://developer.apple.com/documentation/objectivec/nsobject-swift.class/classforkeyedarchiver,
  https://developer.apple.com/documentation/objectivec/nsobject-swift.class/classforcoder) are
  `NSMutableString` or `NSString`, and whether archiving it alone and unarchiving it allowing
  `NSString` only throws, with the same two controls beside it.
- **Booleans and numbers stored as elements.** `true` placed where the API takes `Any` becomes
  an `NSNumber`; an item that cares records both `intValue` and whether `as? Bool` succeeds.
- **Text** that the array produces (descriptions, joined strings) is recorded as the string, and
  also as the array of its UTF-16 code units where an item involves a tab, a line break or
  anything outside ASCII. Text outside ASCII is written in the probe with `\u{...}` escapes.
- **Locales** are passed explicitly (`Locale(identifier: "en_US_POSIX")`, `"de_DE"`, or `nil`);
  nothing depends on the user's locale or time zone (`nashi-probe-author.md` R20).
- **Files.** A probe that writes takes its place from `FileManager.default.temporaryDirectory`
  with one file name per probe made from its id, removes the file before and after, and records
  neither the path nor anything derived from it. A file's first bytes are recorded as a string
  decoded from at most the first eight bytes; the full contents are never recorded.
- **Errors** are recorded as `domain` and `code` of `error as NSError`, never their text; whether
  a call threw is recorded as a `Bool` under its own key before anything that depends on it.
- **Dates** are recorded as `timeIntervalSinceReferenceDate`.
- **Blocks.** The calls of a block are counted in a local variable, and the indexes it is handed
  are appended to a local array. With `.concurrent` the probe guards its collection with an
  `NSLock` and records only counts and sorted contents, never the thread or the order
  (`nashi-probe-author.md` R67). The number of calls of a comparator is never recorded: no source
  bounds it.
- **C functions and pointers.** The comparison function of `sortedArray(_:context:)` is a
  closure that captures nothing; a context is passed as a pointer the probe gets from
  `withUnsafeMutablePointer(to:)` and is read back inside the function. The C array of
  `init(objects:count:)` is the base address of a Swift `[AnyObject]` inside
  `withUnsafeBufferPointer`.
- **May end the process.** Items so marked can raise an Objective-C exception, which Swift
  cannot catch, or trap. Each such call is alone in its probe, made after every other value of
  its case has been recorded, and handled by `nashi-probe-author.md` R64 if it ends the process. A
  loop that might not end (an enumerator of an array that grows) is bounded by the probe at 100
  turns. The calls that the pages say raise are not made at all (see "Not probed").
- **Building on Linux.** A baseline probe is built on Linux against the toolchain's Foundation.
  Members that module may lack or spell differently (`#selector` with `sortedArray(using:)`,
  `sortedArrayHint`, `pathsMatchingExtensions(_:)`, the deprecated members, `Comparator`) are
  found with `harness/build-request`, not from this memo.
- An item is a group for reference, not one behavior. Each case an item lists (one input, one
  member on one kind of receiver) is a behavior with an answer of its own; PROMPT.md §7.1 and
  `nashi-probe-author.md` R19 apply to the case, not to the item.

## What the oracle's build refused

The oracle's first build of this area (PROMPT.md §7.2 step 1) refused these spellings. Each is a
fact of the compiler, not of the pages, and the compiler decides what source can use
(PROMPT.md §7.5). The probes that held them were removed.

- `init(contentsOfURL:)` of `NSArray` and of `NSMutableArray`, and `init(contentsOfURL:error:)`
  of `NSArray`: each is refused as obsoleted in Swift 3 and renamed to `init(contentsOf:)` or
  `init(contentsOf:error:)`, which have entries (or, for `NSMutableArray`, a probe of K2) of their
  own. They are unavailable, not deprecated. The three entries carry `null` availability for
  every platform, `"deprecated": false`, and no compile probe, the form `Foundation/NSDictionary`
  uses for its like; no probe calls them.
- An assignment through the subscript on a receiver whose static type is `NSArray`: refused, the
  subscript being get-only there. The assignment on `NSMutableArray` builds (K1), so the entry
  with the setter is `NSMutableArray.subscript(_:)`, with a compile probe of its own; the
  read-only entry of `NSArray` stays.
- `NSMutableArray` where `Sendable` is required: refused, the conformance of `NSArray` to
  `Sendable` being unavailable and `NSMutableArray` inheriting it. The entry is removed and no
  probe requires the conformance; `SendableMetatype` keeps its entry and compile probe.
- `removeObjects(fromIndices:numIndices:)` of `NSMutableArray`: refused as unavailable in iOS.
  The entry carries `null` availability for every platform, `"deprecated": false`, and no
  compile probe, as the entries above; no probe calls it, so M13 and M14 have none.
- `s as NSArray` where `s` is a `ContiguousArray<String>` or an `ArraySlice<String>` (a later
  build than the first, item B12): each is refused, the value being unable to convert to
  `NSArray` in a coercion. No `api-docs` entry holds either spelling. The `b12_contiguous` and
  `b12_slice` probes keep their names and observe casts made at run time.

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Which of these build: reading `a[0]` on an `NSArray`; assigning `m[0] = x` on an
  `NSMutableArray`; assigning `a[0] = x` on a receiver whose static type is `NSArray` (the
  declaration with a setter is on the page of `NSArray`). The last is built in a compile probe
  of its own and never run; for `NSDictionary` the oracle's build refused the like.
  Answer to the assignment on an `NSArray`: it does not build ("What the oracle's build
  refused"); the other two forms are the `k1_` probes.
- K2. Whether `NSArray(contentsOf:error:)` and `NSArray(contentsOfURL:error:)` build (both names
  have pages), and whether `NSArray(contentsOfURL:)` and `NSMutableArray(contentsOfURL:)` build.
  One spelling per compile probe. Also whether `NSMutableArray(contentsOf:)` and
  `NSMutableArray(contentsOfFile:)` build (no page of [NM] gives them; the initializers of
  `NSArray` may be inherited), each alone.
  Answer to the three `contentsOfURL` spellings: none builds ("What the oracle's build
  refused"); the other spellings are the `k2_` probes.
- K3. Whether `let a: NSArray = [1, "a"]` and `let m: NSMutableArray = [1, 2]` build, and whether
  `m` then is an `NSMutableArray` at run time (`isKind(of:)`, a `Bool`) and `a` is not.
- K4. Whether `for x in a` builds on an `NSArray` with `x` of type `Any`, and whether
  `for x in a.objectEnumerator()` and `for x in a.reverseObjectEnumerator()` build.
- K5. `init(objects:count:)`: whether a call with a non-optional `UnsafePointer<AnyObject>` and
  one with an optional one (`buffer.baseAddress`, unwrapped or not) both build on `NSArray`, and
  whether `NSMutableArray(objects:count:)` builds with each; what the run-time results hold is
  C3.
- K6. Whether the members deprecated in 27.3 (`init(contentsOf:)`, `init(contentsOfFile:)`,
  `write(to:atomically:)`, `write(toFile:atomically:)`) build against the oracle's SDK without
  error, and whether `removeObjects(fromIndices:numIndices:)`, deprecated since 4.0, builds; the
  last alone in its compile probe. Answer to the last: it does not build, being unavailable in
  iOS ("What the oracle's build refused"); the other four are the `k6_` probes.
- K7. Whether `NSMutableArray` is accepted where `Sendable` is required (a generic function
  `func f<T: Sendable>(_: T.Type)` called with `NSMutableArray.self`), alone in its compile
  probe; and whether `NSMutableArray` and `NSArray` are accepted where `SendableMetatype` is.
  Answer to the first: it is refused ("What the oracle's build refused"); the other two are the
  `k7_` probes.
- K8. Whether `Comparator` names a type in Swift (`let c: Comparator = { _, _ in .orderedSame }`)
  and such a value is accepted by `sortedArray(comparator:)`, by `sort(comparator:)` and by the
  binary search; whether `NSBinarySearchingOptions.firstEqual.rawValue` is accepted as `UInt`.
- K9. Whether `NSArray(objects: 1, "a", 2.5)` builds with several arguments, with one, and with
  none (`NSArray(objects:)` cannot be written; the case with none is `NSArray()`), and whether
  `NSArray(arrayLiteral: 1, 2)` builds as an explicit call. Whether `NSArray(array: s)` with a
  Swift `[Int]` and `NSArray(array: n)` with an `NSArray` both build without an ambiguity, and
  whether `NSMutableArray(array:)` and `NSMutableArray(array:copyItems:)` build (inherited).
- K10. Whether a closure literal that captures nothing is accepted as the function of
  `sortedArray(_:context:)`, `sortedArray(_:context:hint:)` and `sort(_:context:)`, with `nil`
  and with a pointer as context; whether `#selector(NSNumber.compare(_:))` and
  `#selector(NSString.caseInsensitiveCompare(_:))` are accepted by `sortedArray(using:)` and
  `sort(using:)`.
- K11. The static types of results: that `adding(_:)`, `subarray(with:)`, `objects(at:)` and
  `sortedArray(comparator:)` are `[Any]`, that `value(forKey:)` is `Any` (not optional), that
  `firstObject` is `Any?`, that `indexesOfObjects(passingTest:)` is `IndexSet`, each bound to a
  constant of that type.

### C: creating

- C1. `NSArray()`: `count` (0), `firstObject` is `nil`, `isKind(of: NSMutableArray.self)`
  (`false` expected by D1; recorded). `NSMutableArray()`: `count` 0 and the same `isKind`.
- C2. `NSArray(object: box)`: `count`, and whether the element is the very box (`===`). With an
  `NSArray` as the object: `count` is 1 (the array is one element, not spread).
- C3. `init(objects:count:)` from a C array of three boxes: with count 3, the count and whether
  each element is the very box at that position; with count 2, the count and the same for two;
  with count 0, the count. With a `nil` pointer and count 0 on the designated form: the count;
  may end the process. The same three counts for `NSMutableArray(objects:count:)`, with
  `isKind(of: NSMutableArray.self)`.
- C4. `NSArray(array:)` from a Swift `[Any]` of three boxes: count and identity of each element.
  From an `NSArray` (the second form): the same. From an `NSMutableArray` that is then given a
  fourth element: the count of the new array afterwards (3 if it is independent).
- C5. Whether `NSArray(array: a)` is the very object `a` when `a` is an immutable `NSArray` made
  by `NSArray(array:)` from three boxes (a `Bool`; D10 says only that the result may differ from
  the receiver), and whether it is when `a` is an `NSMutableArray` (a `Bool`).
- C6. `NSArray(array: src, copyItems: false)` with three `CopyBox`es: the number of `copy(with:)`
  calls each got (0 expected by D11) and whether each element is the very box. With `true` and a
  `copy(with:)` that answers a new instance: the calls each got, whether each element is a
  different object, and whether it equals the original (`isEqual`). With `true` and a
  `copy(with:)` that answers `self`: the calls, and whether each element is the very box.
- C7. Depth of `copyItems`: the source holds one `NSMutableArray` that holds one
  `NSMutableArray` that holds a string. After `copyItems: true`: whether the element is
  `isKind(of: NSMutableArray.self)` (`false` by D11), whether it is the very inner array
  (`===`), and whether the array inside it still is mutable and the very same object. After
  `copyItems: false`: the same three. With an `NSMutableString` element and `true`: whether the
  element is `isKind(of: NSMutableString.self)` and its text.
- C8. The mutability of the result follows the class asked for: `NSMutableArray(array:)` and
  `NSMutableArray(array:copyItems:)` from an immutable array answer `isKind(of:
  NSMutableArray.self)` (`true` by D11) and accept `add(_:)` (count afterwards);
  `NSArray(array:)` from a mutable array answers `false`, and `as? NSMutableArray` on it is
  `nil` (a `Bool`).
- C9. `NSArray(objects: 1, "a", 2.5, true)` and the literal `[1, "a", 2.5, true] as NSArray`:
  the count, and for each element whether it `is NSNumber`, whether it `is NSString`, its
  `intValue` or text, and for the last whether `as? Bool` succeeds. `NSArray(arrayLiteral:)` with
  no element and the literal `[] as NSArray`: count 0.
- C10. `NSMutableArray(capacity: 0)`, `(capacity: 10)`, `(capacity: 1000)`: `count` of each (0 by
  D15). `NSMutableArray(capacity: 2)` after 20 calls of `add(_:)`: `count`. On a fresh
  `NSMutableArray(capacity: 10)`: `insert(_:at: 0)` succeeds (count 1); inserting at 5 is a
  documented raise (N1).
- C11. `NSMutableArray(capacity: -1)`: whether it answers an array (its count). May end the
  process; the like call ended it for `NSMutableDictionary`. It ended the process ("Ended the process").
- C12. One object entered twice (`NSArray(array: [box, box])`): `count` (2), `index(of:)` (0),
  and that both elements are the very box.

### G: reading and containing

- G1. `count` of an empty array, of one element, of the strings `a` to `e`, and of an
  `NSMutableArray` before and after one `add(_:)`.
- G2. `object(at:)` at 0, 2 and 4 of the strings `a` to `e`; the subscript at the same indexes;
  and, on an array of boxes, whether `a[1]` and `a.object(at: 1)` are the very same object.
- G3. `firstObject` and `lastObject`: on an empty array, both `nil` (two `Bool`s); on an array
  of one box, both the very box; on the strings `a` to `e`, the two texts; on an
  `NSMutableArray` after `removeAllObjects()`, both `nil`.
- G4. `objects(at:)` on the strings `a` to `e`: with the set {0, 2, 4}; with an empty set (count
  0); with a set built by inserting 4 and then 0 (ascending order, `a` then `e`, by D18); with
  the whole range `0..<5`; and whether the objects answered for an array of boxes are the very
  boxes.
- G5. `contains(_:)`: a box equal to an element and distinct from it (`true` by D19); a box
  equal to none (`false`); any object on an empty array (`false`); the string `"c"` given as a
  Swift `String`, as an `NSString`, and as an `NSMutableString` on the strings `a` to `e`.
- G6. `contains(_:)` and `index(of:)` across number types: on an array made from the `Int` 1,
  searching for `1` (an `Int`), `1.0` (a `Double`), `true`, `NSNumber(value: 1)`, and the string
  `"1"`: a `Bool` and an index for each.
- G7. Which object receives `isEqual(_:)` (D21: the two sources disagree). An array of three
  boxes with `v` 1, 2, 3; `index(of:)` with a fourth box of `v` 2: the result (1), the number of
  `isEqual(_:)` calls the searched box received, and the number each element received. The same
  for `contains(_:)`. The counts also tell whether the search stops at the first match (the
  element at index 2 is then never asked or never handed over).
  Answer: 1, the searched box receiving two calls and no element any (the search stops at the
  first match); `contains(_:)` the same (goldens `g7_index_of_receiver`,
  `g7_contains_receiver`). D21 is marked.
- G8. Asymmetric answers: an element class whose `isEqual(_:)` always answers `false` and a
  searched object whose `isEqual(_:)` always answers `true`, and the reverse pairing:
  `index(of:)` as a `Bool` "found" for each. And an element whose `isEqual(_:)` always answers
  `false`, searched for with itself: whether `contains(_:)` finds it (whether identity is tried
  before equality) and whether `indexOfObjectIdentical(to:)` does (0 by D23).
  Answer: found with the always-`false` elements and the always-`true` searched object, not
  found the other way round (the searched object receives the call, as in G7); the never-equal
  element is found by itself, `contains(_:)` answering `true` and `indexOfObjectIdentical(to:)`
  0 (goldens `g8_elements_false_searched_true`, `g8_elements_true_searched_false`,
  `g8_never_equal_itself`).
- G9. The identity shortcut and the receiver of `isEqual(_:)` in the members that search or
  compare by equality other than `contains(_:)` and `index(of:)` (G7, G8 settle only those two).
  `isEqual(to:)`/`isEqual(_:)` on two arrays holding the same never-equal object, and on
  distinct never-equal objects (`g8_isEqualToArray_*`); with call-counting boxes, equal and with
  a differing first element (`g7_isEqualToArray_*`); `remove(_:)` and `remove(_:in:)` with a
  never-equal element searched by itself (`g8_remove_*`) and with counting boxes, whose counts
  also show the walk direction (`g7_remove_*`); `firstObjectCommon(with:)` with the same
  never-equal object in both arrays and with counting boxes (`g8_firstObjectCommon_*`,
  `g7_firstObjectCommon_receiver`).
  Answer: identity is tried before `isEqual(_:)` in each. `isEqual(to:)` and `isEqual(_:)`,
  either way round, answer `true` for two arrays holding the same never-equal object without
  any `isEqual(_:)` call, and `false` for distinct never-equal objects, the receiver's element
  asked once and the argument's never (`g8_isEqualToArray_never_equal_self`,
  `g8_isEqualToArray_two_never_equal`); with counting boxes, equal arrays ask each element of
  the receiver once and none of the argument, and a differing first element ends the comparison
  after one call (`g7_isEqualToArray_receiver`, `g7_isEqualToArray_first_differs`).
  `remove(_:)` and `remove(_:in:)` remove a never-equal element searched by itself
  (`g8_remove_never_equal_self`, `g8_remove_in_never_equal_self`); with counting boxes the
  searched object receives one call per element of the array or of the range (4 and 3) and no
  element any, and both equal elements go (`g7_remove_receiver`, `g7_remove_in_receiver`).
  `firstObjectCommon(with:)` finds the same never-equal object in both arrays
  (`g8_firstObjectCommon_never_equal_self`); with the boxes 1, 2 against a box 2, each element
  of the receiver receives one call and the argument's element none, and the answer is the
  receiver's box 2 (`g7_firstObjectCommon_receiver`). Which of the two elements receives the
  call when the receiver's walk meets several elements of the argument is not observed.

### I: finding an index

- I1. `index(of:)` on the strings `a`, `b`, `a`, `b`: for `"b"` (1, the lowest, by D21), for
  `"a"` (0), for `"z"` (`NSNotFound`, as a `Bool`); on an empty array (`NSNotFound`). Once:
  `NSNotFound == Int.max` (a `Bool`, D20).
- I2. `index(of:in:)` on the same array: `"b"` in the range (2, 2) (3); `"a"` in (1, 1)
  (`NSNotFound`); `"a"` in (1, 2) (2); any object in the empty range (0, 0) (`NSNotFound`); the
  whole range (0, 4).
- I3. `index(of:in:)` with the empty range at the end, (4, 0) on four elements: the result. May
  end the process (D22 raises for a range that does not lie in the array; whether this one does
  is not said).
- I4. `indexOfObjectIdentical(to:)` on an array of two boxes `x1`, `x2` that are equal and
  distinct: for `x2` (1), while `index(of: x2)` answers 0; for `x1` (0); for a third equal box
  that is not in the array (`NSNotFound`). `indexOfObjectIdentical(to:in:)` on `x1`, `x2`, `x1`:
  for `x1` in (1, 2) (2, past the occurrence at 0); for `x2` in (0, 1) (`NSNotFound`: present
  only outside the range); for `x1` in the empty range (0, 0) (`NSNotFound`); for `x1` in (2, 1),
  the range ending at the count (2).
- I5. `indexOfObject(passingTest:)` on the numbers 1 to 5: the test "greater than 2" (2); a test
  nothing passes (`NSNotFound`); on an empty array (`NSNotFound`, 0 calls). For the first: the
  number of calls and the indexes handed to the block (0, 1, 2 if the search stops at the first
  pass, D25).
- I6. The stop flag in `indexOfObject(passingTest:)` on the numbers 1 to 5: a block that sets the
  flag on its first call and answers `false` (result, number of calls); a block that sets the
  flag and answers `true` on its first call (result, calls); a block that answers `false`
  throughout and sets the flag on its third call (calls).
- I7. `indexOfObject(options:passingTest:)` on the numbers 1 to 5 with the test "even": with
  `[]` (1); with `.reverse` (3, by D26), with the indexes handed to the block in order (4, 3 if
  it stops at the first pass). `indexOfObject(at:options:passingTest:)` with the set {0, 1, 2, 3}
  and the test "even": with `[]` (1); with `.reverse` (1 if the page of D27 is exact, 3 if the
  option acts as in D26), and the indexes handed to the block; with an empty set (`NSNotFound`,
  0 calls); with the set {4} and the test "even" (`NSNotFound`).
  Answer for the set with `.reverse`: 3, only index 3 handed over (golden
  `i7_at_options_reverse`); the option acts as in D26, and D27 is marked.
- I8. `indexOfObject(options: .concurrent, passingTest:)` on the numbers 1 to 50: with a test
  only 37 passes (36); with the test "even", only whether the result is the index of an even
  number (a `Bool`).
- I9. `indexesOfObjects(passingTest:)` on the numbers 1 to 6: the test "even" ({1, 3, 5}); a test
  nothing passes (empty set, its count); a test everything passes ({0…5}); on an empty array
  (empty, 0 calls). A block that answers `true` throughout and sets the stop flag on its third
  call: the set and the number of calls.
- I10. `indexesOfObjects(options:passingTest:)` on the numbers 1 to 6 with the test "even":
  `[]`; `.reverse` (the same set, and the indexes handed to the block in order, 5 down to 0);
  `.concurrent` on the numbers 1 to 50 (the set, as its sorted members).
  `indexesOfObjects(at:options:passingTest:)` with the set {0, 1, 2} ({1}); with `.reverse` (the
  set and the indexes handed over, 2, 1, 0); with an empty set (empty, 0 calls).
- I11. An index set that reaches beyond the array, {3, 9} on the numbers 1 to 5, in
  `indexOfObject(at:options:passingTest:)`, in `indexesOfObjects(at:options:passingTest:)` and
  in `enumerateObjects(at:options:using:)`: the indexes handed to the block and the result. Each
  alone in its probe; may end the process (D18 documents the raise for `objects(at:)` only).
  Bounded by the same calls with {3, 4}, which lie inside. Each of the three ended the process
  ("Ended the process").
- I12. The binary search on the numbers 1, 3, 5, 5, 5, 7, 9 with a comparator that compares
  `intValue`, over the whole range (0, 7). Without `.insertionIndex`: 3 with `[]` (1); 5 with
  `[]` (only whether the result is 2, 3 or 4, a `Bool`); 5 with `.firstEqual` (2); 5 with
  `.lastEqual` (4); 4 with `[]`, with `.firstEqual` and with `.lastEqual` (`NSNotFound`, three
  `Bool`s); 1 and 9, the ends (0 and 6).
- I13. The same array with `.insertionIndex`: 4, absent (2); 0, below all (0); 10, above all
  (7); 5, present, alone (whether the result is in 2…5, a `Bool`, and the result itself if the
  oracle's runs agree); 5 with `[.insertionIndex, .firstEqual]` (2); 5 with
  `[.insertionIndex, .lastEqual]` (4 if D29 is exact as worded, 5 if the answer is the place
  after the last equal element); 4 with `[.insertionIndex, .firstEqual]` and with
  `[.insertionIndex, .lastEqual]` (2 each).
  Exact index on equal runs other than the one above (R68; no rule is assumed, the recorded
  values tell the hypotheses apart): for 5 with `[]` and with `.insertionIndex`, on runs of two,
  six, eight at the start, five at the end, and twelve searched in the sub-range (2, 7), each
  the exact index (`i12_exact_none_*`, `i13_exact_insertion_*`), and on a run of eight the pairs
  the comparator received in order (`i12_trace_none_run8`, `i13_trace_insertion_run8`), which
  show the midpoint sequence.
  Answer for 5 with `[.insertionIndex, .lastEqual]`: 5, the place after the last equal element
  (golden `i13_insertion_last_5`); D29 is marked.
  Answer for 5 with `.insertionIndex` alone: 4 (golden `i13_insertion_present_5`), the index of
  an equal element, not the place after it. On the equal runs, with `[]` and with
  `.insertionIndex` alike: 2 on 1, 5, 5, 9; 4 on 0, 1, six fives, 8, 9; 4 on eight fives then
  9; 8 on 1, 2, 3, 4 then five fives; 6 on twelve fives searched in (2, 7); and on 1, eight
  fives, 9 the answer 8 after a single call of the comparator, with (5, 5) (goldens
  `i12_exact_none_*`, `i13_exact_insertion_*`, `i12_trace_none_run8`,
  `i13_trace_insertion_run8`). The probe order behind these answers is recorded by the sweeps
  of N14, whose answer is stated there.
- I14. The binary search in a part of that array: the range (2, 3), the three fives: 1 with `[]`
  (`NSNotFound`); 1 with `.insertionIndex` (2); 9 with `.insertionIndex` (5); 5 with
  `.firstEqual` (2). The empty range (0, 0): 5 with `[]` (`NSNotFound`) and with
  `.insertionIndex` (0). The empty range at the end, (7, 0), with `.insertionIndex` (7; D30
  raises only when location plus length exceeds the count). An empty array with the range
  (0, 0): `[]` and `.insertionIndex`.
- I15. The comparator's arguments in the binary search: on an array of boxes, searching for a
  box that is not an element, whether on every call exactly one argument is the searched box,
  and whether it is always the first, always the second, or either (two `Bool`s: "always first",
  "always second").
- I16. The binary search with an option bit no constant names
  (`NSBinarySearchingOptions(rawValue: 1 << 20)`) for 3 in the array of I12: the result. May end
  the process.

### E: enumerating

- E1. `enumerateObjects(_:)` on the strings `a` to `e`: the texts and the indexes in the order
  handed over; on an empty array, the number of calls (0); with the stop flag set on the call
  for index 1, the number of calls (2 by D24).
- E2. `enumerateObjects(options:using:)` on the same array: with `[]` (as E1); with `.reverse`
  (indexes 4 down to 0, and the texts); with `.reverse` and the stop flag set on the first call
  (1 call, index 4).
- E3. `enumerateObjects(options: .concurrent, using:)` on the numbers 1 to 50: the number of
  calls, the sorted indexes, and whether every element handed over was the one at its index (a
  `Bool`). With the stop flag set on the first call: only whether the number of calls is at
  least 1 and at most 50 (a `Bool`).
- E4. `enumerateObjects(options: [.concurrent, .reverse], using:)` on the numbers 1 to 50 (D33:
  undefined): the number of calls and the sorted indexes only.
- E5. `enumerateObjects(options: NSEnumerationOptions(rawValue: 1 << 20), using:)` on the
  strings `a` to `e`: the number of calls and the indexes in order.
- E6. `enumerateObjects(at:options:using:)` on the strings `a` to `e`: the set {1, 3} with `[]`
  (indexes 1, 3 and the texts); with `.reverse` (3, 1); an empty set (0 calls); the whole range;
  the set {0, 2, 4} with the stop flag set on the second call (2 calls); `.concurrent` with the
  set of the even indexes of the numbers 1 to 50 (the calls and the sorted indexes).
- E7. `objectEnumerator()` on the strings `a`, `b`, `c`: three `nextObject()` answers, then
  `nil`, then `nil` again. A new enumerator: one `nextObject()`, then `allObjects` (`b`, `c`),
  then `nextObject()` (`nil`), then `allObjects` again (count 0). On an empty array:
  `nextObject()` is `nil` at once and `allObjects` is empty.
- E8. `reverseObjectEnumerator()` on the same array: `c`, `b`, `a`, then `nil` twice. A new one:
  one `nextObject()` (`c`), then `allObjects` (`b`, `a`, in the enumerator's order by D35). On an
  empty array and on one element.
- E9. An enumerator and a change (D35: must not be done; no page says what happens). An
  `objectEnumerator()` of an `NSMutableArray` of three, one `nextObject()` taken, then one
  element added, then `nextObject()` until `nil` or 100 turns: the number of objects returned in
  all. The same with `removeLastObject()` instead of the addition, and with
  `reverseObjectEnumerator()` and an addition. Each alone; may end the process.
- E10. `makeIterator()` on the strings `a`, `b`, `c`: three `next()` answers, then `nil`, then
  `nil` again; on an empty array `nil` at once. `for x in a` collecting the texts.
  `NSFastEnumerationIterator(a)` made directly: the same three and `nil`.
  `NSFastEnumerationIterator(a.reverseObjectEnumerator())`: `c`, `b`, `a`.
- E11. `underestimatedCount` of an empty array, of three elements and of 1000 (each an integer;
  D36 says only "not greater than the count").
- E12. The `Sequence` members reached through the conformance: `a.map { $0 as! String }`,
  `Array(a).count`, `a.reversed()` as texts, `a.contains { ($0 as? String) == "b" }`,
  `a.enumerated()` offsets, `a.first { _ in true }`; and that `a.count` is the property of the
  class (an `Int`) beside them.
- E13. An array of 1000 numbers through `for`-`in`: the count of elements seen and their sum
  (whether fast enumeration in batches loses or repeats an element).
- E14. An `NSMutableArray` enumerated by `for`-`in` to its end, then changed, then enumerated
  again by a new `for`-`in`: the two collected contents (a change between two enumerations is
  not one "during" it, D36).

### Q: equality, hash, copying

- Q1. `isEqual(to:)`: two arrays made separately from equal, distinct boxes (`true` by D37); one
  element fewer (`false`); the same boxes in another order (`false`); two empty arrays (`true`);
  an `NSMutableArray` and an `NSArray` of the same contents (`true`); an array and itself.
- Q2. `isEqual(_:)`, the member every object has, on an array: with an equal `NSArray` (a
  `Bool`); with the equal contents as a Swift `[Any]` passed as `Any`; with a string, with
  `NSNull()`, with `nil` (`false` expected, three `Bool`s). `==` between two `NSArray` values
  with equal contents and with different contents, and `!=`.
- Q3. Equality through levels and types: `[[1, 2], [3]]` against the same built separately
  (`true` by D37 applied to the inner arrays); `[1]` against `[1.0]` and against `[true]`, all
  bridged from Swift (two `Bool`s); `["a"]` with an `NSString` element against one with an
  `NSMutableString` of the same text.
- Q4. `hash`: whether two equal arrays have equal hashes (a `Bool`; required of equal objects);
  whether `hash == count` for an empty array, for three boxes and for 100 numbers (three
  `Bool`s); whether two arrays of three different boxes each have equal hashes (a `Bool`);
  whether the hash of an `NSMutableArray` changes when an element is added (a `Bool`).
- Q5. `firstObjectCommon(with:)`: the strings `a`, `b`, `c` with `c`, `b` (`b`, the first in the
  receiver's order, by D38); with `x`, `y` (`nil`); with an empty array (`nil`); an empty
  receiver (`nil`). On boxes: receiver `x1`, other array `x2` (equal, distinct): whether the
  answer is the very `x1` (the receiver's object, by D38) and not `x2` (two `Bool`s).
- Q6. `copy()` of an immutable array of three boxes: `isKind(of: NSMutableArray.self)`
  (`false`), whether it is the very array (a `Bool`; [SwA] says "usually"), whether its elements
  are the very boxes. `copy()` of an `NSMutableArray`: the same three readings (not mutable, not
  the same object by D41), and its count after the original gets another element.
- Q7. `mutableCopy()` of an immutable array and of a mutable one: `isKind(of:
  NSMutableArray.self)` (`true`), not the very receiver, elements the very boxes; after
  `add(_:)` on the copy, the counts of the copy and of the original.
- Q8. Depth of `copy()` and `mutableCopy()`: an array holding one `NSMutableArray`; after each
  kind of copy, whether the element still is mutable and is the very inner array (D41: shared,
  mutability kept).
- Q9. Arrays as hashed values: a Swift `Set<NSArray>` given two equal arrays made separately
  (count 1 if `Hashable` follows `isEqual` and `hash`); an `NSDictionary` whose key is an array,
  looked up with an equal array made separately (found, a `Bool`).

### W: deriving new arrays

- W1. `adding(_:)` on the strings `a`, `b` with `"c"`: the result (`a`, `b`, `c`) and the
  receiver's count afterwards (2). On an empty array: one element. With an `NSArray` as the
  object: the result's count is the receiver's plus one (not spread). On an `NSMutableArray`
  receiver: the result, and the result's count after the receiver gets another element.
- W2. `addingObjects(from:)`: `a`, `b` with `c`, `d` (four, in order); with an empty array (the
  receiver's contents); an empty receiver; the receiver's own contents (doubled, in order).
  On boxes: whether the result's elements are the very boxes of both sources.
- W3. `subarray(with:)` on the strings `a` to `e`: (1, 3) (`b`, `c`, `d`); (0, 5), all; (0, 0)
  (count 0); (4, 1), the last. On boxes: the elements are the very boxes. On an
  `NSMutableArray` receiver: the result's contents after the receiver is emptied.
- W4. `subarray(with:)` with the empty range at the end, (5, 0) on five elements: the count. May
  end the process (D40 raises for a range "not within" the array; whether this one is within is
  not said).
- W5. Mutability of a derived array as a Swift caller receives it. `adding(_:)`,
  `subarray(with:)`, `objects(at:)` and `sortedArray(comparator:)` return `[Any]` in Swift, so a
  caller sees only the array bridged from what the member answered (D70: an immutable copy,
  "usually" the same object when that is already immutable); the class the member itself
  answers cannot be reached through these declarations (N13). For each of the four, on an
  immutable and on a mutable receiver, `x as NSArray` of the result:
  `isKind(of: NSMutableArray.self)` and whether `copy()` answers the very `x` (sixteen `Bool`s;
  `false` and `true` if what Swift receives is immutable, by D70; `true` and `false` if it is a
  mutable array).

### S: sorting

- S1. `sortedArray(comparator:)` on the numbers 3, 1, 2 comparing `intValue` ascending (1, 2,
  3); with the comparator's answers swapped (3, 2, 1); on an empty array (count 0); on one
  element. The receiver's contents afterwards (3, 1, 2). On boxes: whether every element of the
  result is one of the very boxes (D44, D46 say so of two other members).
- S2. Stability. Eight boxes whose `v` is 1 or 2, alternating, with `tag` 0 to 7, compared by
  `v`: `sortedArray(options: .stable, usingComparator:)`, the tags in order (0, 2, 4, 6, 1, 3,
  5, 7 by D43); with `options: []`, only whether the tags within each group of equal `v` are
  ascending (a `Bool`; D43 leaves it open) and that the `v` are in order.
  `sortedArray(comparator:)`: the same `Bool`.
- S3. `sortedArray(options: .concurrent, usingComparator:)` and
  `sortedArray(options: [.concurrent, .stable], usingComparator:)` on 50 distinct numbers in a
  fixed scrambled order: the result in order.
- S4. A comparator that answers `.orderedSame` for every pair, on the numbers 3, 1, 2: the
  result with `.stable` (3, 1, 2 by D43) and with `[]` (recorded).
- S5. Whether every argument the comparator of S1 receives is an element of the array (a
  `Bool`), on boxes.
- S6. `sortedArray(_:context:)` on the numbers 3, 1, 2 with a function answering -1, 0 or 1 from
  the `intValue`s and a `nil` context: the result, and whether the context the function received
  was `nil` (a `Bool`). With a pointer to an integer flag as context that the function reads to
  reverse its answer: the result (3, 2, 1) and whether the pointer received equals the one
  passed (a `Bool`). On an empty array.
- S7. `sortedArray(_:context:)` with a function that answers the difference of the two
  `intValue`s (values other than -1, 0, 1) on the numbers 30, 10, 20: the result.
- S8. `sortedArrayHint` of an empty array, of the numbers 1, 2, 3 and of ten numbers: `count` of
  the `Data` for each (D45: one hash per element; the width of one is not said) and `isEmpty`
  for the empty array.
  The content of the `Data` is not stated by D45 and `count` alone was recorded in the first
  goldens; the bytes are recorded for objects of known `hash` (1, 2, 3; 0x123456789; 0x01020304;
  -2; 30, 10, 20 in this order) in `s8_hint_bytes_*`.
  Answer: four bytes per element, in the array's order (30, 10, 20 stays in that order), each the
  low 32 bits of the element's `hash`, least significant byte first: 1, 2, 3 give
  `01 00 00 00 02 00 00 00 03 00 00 00`; 0x01020304 gives `04 03 02 01`; 0x123456789 gives
  `89 67 45 23`; -2 gives `fe ff ff ff` (goldens `s8_hint_bytes_small`, `s8_hint_bytes_order`,
  `s8_hint_bytes_wide`, `s8_hint_bytes_negative`, `s8_hint_bytes_unsorted`). The simulator is
  little-endian, so whether the order is the machine's or always least significant first is not
  observed.
- S9. `sortedArray(_:context:hint:)`: an `NSMutableArray` of the numbers 1 to 20 in order, its
  `sortedArrayHint` taken, then 0 appended and 21 inserted at index 3: the result with that hint
  (0 to 21 in order) and whether it equals what `sortedArray(_:context:)` answers (a `Bool`).
  With `hint: nil`: the same two. With `hint: Data()`: the result. With a hint taken from an
  array of other elements (the hint of ten strings): the result.
- S10. `sortedArray(_:context:hint:)` with a hint of eight zero bytes that no array produced:
  the result. May end the process.
- S11. `sortedArray(using:)` with a selector: `#selector(NSNumber.compare(_:))` on the numbers
  3, 1, 2; `#selector(NSString.compare(_:))` on the strings `b`, `A`, `a`, `B`;
  `#selector(NSString.caseInsensitiveCompare(_:))` on the same strings, with only the lower-cased
  texts recorded in order and, separately, whether equal-ignoring-case neighbors kept their
  original order (a `Bool`); on an empty array. On boxes compared through numbers: not asked
  (the selector must be a member of the element).
- S12. `sort(comparator:)` on an `NSMutableArray` of 3, 1, 2: its contents afterwards, and that
  the array is still the same object holding the very boxes when made of boxes. On an empty
  array and on one element (no change).
- S13. `sort(options:usingComparator:)`: with `.stable` on the eight boxes of S2 (the tags); with
  `[]` (the `Bool` of S2); with `.concurrent` on the 50 numbers of S3.
- S14. `sort(_:context:)` with the function and the two contexts of S6: the contents afterwards.
  `sort(using:)` with `#selector(NSNumber.compare(_:))` and with
  `#selector(NSString.caseInsensitiveCompare(_:))`: the contents afterwards.

### T: text and paths

- T1. `componentsJoined(by:)`: the strings `here`, `be`, `dragons` with `" "` (`here be dragons`
  by D48); an empty array (the empty string); one element (the element); an empty separator;
  the separator `", "`; a separator outside ASCII (`\u{2192}`), as code units too.
- T2. `componentsJoined(by: "|")` with elements that are not strings: the numbers 1, 2.5 and
  `true` bridged from Swift; `NSNull()`; a nested array of two strings; a dictionary of one
  entry; a box whose `description` is overridden to a fixed text (D48: `description` is what
  each element must answer).
- T3. `description` of: an empty array; the strings `a`, `b`; the numbers 1, 2.5, `true`; the
  strings `"a b"`, `""`, `"1"`, `"a-b"`, `"a\"b"`, `"\u{e9}"` and a string with a line break
  (each alone in an array, to see when a string is quoted and how it is escaped); `NSNull()`; a
  box with an overridden `description`; an `NSMutableArray` of `a`, `b` (the same text as the
  immutable one, a `Bool`, and the text). Each as text and as code units.
- T4. `description` of nested collections: an array holding an array of two strings; an array
  holding an empty array; an array holding a dictionary of one entry; three levels of arrays
  (the indentation of each level, as code units).
- T5. `description(withLocale:)`: with `nil`, whether the text equals `description` (a `Bool`)
  for the strings `a`, `b` and for the nested array of T4; with `Locale(identifier: "de_DE")`
  and with `Locale(identifier: "en_US_POSIX")` on an array of the numbers 1234.5 and 7 (whether
  the locale changes the digits' separators); with the dictionary `["NSDecimalSeparator": ","]`
  as the locale on the same array.
- T6. `description(withLocale:indent:)` with a `nil` locale on the strings `a`, `b` and on the
  nested array of T4, for the levels 0, 1 and 2: each text as code units (D50: 0 is four spaces
  and 1 a tab, as the page words it; what 2 is, and whether the level counts indentation units
  instead, the texts tell). With level 0, whether the text equals `description` (a `Bool`).
  Answer: no tab at any level; each level adds four spaces before the brackets, the elements
  sitting four spaces further in, and level 0 equals `description` (the `t6_` goldens); D50 is
  marked.
- T7. `description(withLocale:indent:)` with a negative level, -1, on the strings `a`, `b`: the
  text. May end the process.
- T8. The order of D50 for an element of the probe's own. A class with `description` answering
  `D`, an `@objc` method `description(withLocale:)` answering `L`, and one with both that and
  an `@objc` method `description(withLocale:indent:)` answering `I`: for an array holding one
  instance of each, which letter each of `description`, `description(withLocale: nil)` and
  `description(withLocale: nil, indent: 0)` shows (nine readings), found by whether the text
  contains the letter. The oracle answered `D` for all nine; D49 says a `nil` locale leaves the
  elements unformatted, so the same two members are also read with a locale that is not `nil`,
  `Locale(identifier: "en_US_POSIX")` and the dictionary `["NSDecimalSeparator": ","]` (indent 0
  for the second member). The four `t8_order_withLocale*_locale` and
  `t8_order_withLocale*_dictionary` goldens each record `D` for all three elements. D50's
  documented preference for the locale-aware methods does not appear in these calls.
- T9. What Swift's protocols show: `String(describing: a)` and `"\(a)"` against `a.description`
  (two `Bool`s); `a.debugDescription` against `a.description` (a `Bool`);
  `String(reflecting: a)` against `a.description` (a `Bool`). The oracle records inequality
  in `t9_debug_description` and `t9_reflecting`. The text of `a.debugDescription` and of
  `String(reflecting: a)` themselves, with the digits of every `0x` address replaced by a fixed
  word, for an empty, a flat and a nested array, immutable and mutable (probes `t9_text_*`).
  The two debug spellings give identical text in all six goldens. The text has an angle-bracketed
  class label and address followed by parentheses, with contents separated by comma and newline.
  String elements appear as-is, nested arrays use the same debug format, and there is a newline
  before and after the contents and after the closing parenthesis. The immutable labels recorded
  are `__NSArray0` for empty, `__NSSingleObjectArrayI` for the nested single-element array and
  `__NSArrayI` for the arrays of three. The mutable label is `__NSArrayM` throughout.
  `t9_string_describing` records equality with `description` for both describing and interpolation.
  Those texts hold only one-letter strings, short strings and arrays. Further `t9_text_*` probes
  record `debugDescription`, and whether `String(reflecting:)` equals it, for the elements and
  the ways of making an array that those leave open. Elements: strings that `description` quotes
  or escapes, numbers, `NSNull`, dictionaries, and an object whose `description` and
  `debugDescription` differ. Construction: arrays of one element, literals, arrays made empty by
  `array:` or `capacity:`, `copy()` of a mutable array, `mutableCopy()`, the Swift results of
  `subarray(with:)`, `adding(_:)` and `addingObjects(from:)` converted to `NSArray`, bridged Swift
  arrays, and application subclasses of `NSArray` and `NSMutableArray`.
  `t9_text_adding` and `t9_text_subarray` record `__NSArrayI_Transfer` for the nonempty
  derived results and `t9_text_subarray` records `__NSArray0` for the empty result.
  `t9_text_custom_element` records the element's `debugDescription` when it differs from
  its `description`.
- T10. `customMirror` of an empty array, of the strings `a`, `b`, `c` and of an `NSMutableArray`
  of two: the number of children, the `displayStyle` as a string made by the probe from the
  enum's case (or `"nil"`), the labels of the children (each a string or `"nil"`), whether the
  children's values are the elements in order, and whether `subjectType` is `NSArray.self`, the
  receiver's dynamic type (`type(of:)` of the array), or `NSMutableArray.self` (three `Bool`s; the
  type's name is never recorded). The oracle answered `false` to all three for all three
  receivers, so none of those candidates holds; the same receivers are also asked whether
  `subjectType` is `[AnyObject].self`, `[Any].self` or `NSObject.self`, whether it is a class
  type (`is AnyObject.Type`) and whether it conforms to `Collection` (`is any Collection.Type`),
  five `Bool`s that say what it is, not only what it is not.
- T11. `pathsMatchingExtensions(_:)` on the strings `a.txt`, `b.TXT`, `c.png`, `d`,
  `e.txt.bak`, `.txt`, `dir/f.txt`, `g.`: with `["txt"]` (the result in order; whether `b.TXT`
  and `.txt` are in it is not said by D51); with `["txt", "png"]`; with `["TXT"]`; with
  `[".txt"]`, the dot included; with `[]` (count 0); with `[""]`. On an empty receiver.
- T12. `pathsMatchingExtensions(["txt"])` on a receiver that holds a number among the strings
  (`a.txt`, 7, `b.txt`): the result. May end the process. It ended the process ("Ended the process"). Bounded by
  the same receiver with the number written as the string `7` (`a.txt`, `"7"`, `b.txt`).

### V: the key-value members

- V1. `value(forKey:)` on an array of the dictionaries `["n": 1]`, `["n": 2]`, `["m": 3]` with
  the key `"n"`: whether the result is an `NSArray` (`is`), its count (3), the first two as
  integers and whether the third `is NSNull` (`true` by D52). On an empty array: an array of
  count 0. On the strings `a`, `bb`, `ccc` with the key `"length"`: the three integers.
  The golden `v1_value_forKey_dictionaries` confirms the array of count 3, the integers 1 and 2,
  and the third element being `NSNull`.
- V2. `value(forKey:)` with keys the array itself could answer, on an array of the arrays `[1]`,
  `[1, 2]`: the key `"count"` (the elements' counts, 1 and 2, by D52, or the receiver's own
  count); the key `"@count"` (recorded; for `NSDictionary` a key that starts with `@` is
  answered by the receiver itself). Each alone; may end the process. The key `"count"` ended it
  ("Ended the process"); bounded by `"@count"` on the same receiver and by the key `"length"` on
  an array of the string arrays `["a"]`, `["a", "bb"]`, a key that the inner elements answer.
  The golden `v2_value_forKey_at_count` records a non-array result with integer value 2;
  `v2_value_forKey_nested_length` records two inner arrays with values `[1]` and `[1, 2]`.
- V3. `setValue(_:forKey:)` on an array of two `NSMutableDictionary` objects: after
  `setValue(5, forKey: "k")`, `"k"` of each (5 and 5 by D52); after `setValue(nil, forKey: "k")`,
  whether each still has the key (for `NSMutableDictionary`, setting `nil` removes). On an
  empty array: no effect (count 0 afterwards). On an immutable `NSArray` holding the two mutable
  dictionaries: the same readings (the array is not changed, its elements are).

### M: changing a mutable array

- M1. `add(_:)`: on an empty array (count 1, `lastObject`); three times (the contents in order);
  the same box twice (count 2, both the very box); an `NSArray` as the object (count grows by
  1).
- M2. `addObjects(from:)`: `c`, `d` onto `a`, `b`; an empty array (no change); onto an empty
  receiver; the receiver's own contents taken as a Swift array first (doubled).
- M3. `insert(_:at:)` with one object on the strings `a`, `b`, `c`: at 0, at 1, and at 3, the
  count (the contents each time, D55); on an empty array at 0.
- M4. `insert(_:at:)` with an array and an index set, the four outcomes D56 gives on `one`,
  `two`, `three`, `four`: `a`, `b` at {1, 3}; `a`, `b` at {4, 5}; `a`, `b`, `c` at {1, 2, 4};
  `a`, `b`, `c` at {1, 2, 6}. Also: an empty array of objects with an empty set (no change); one
  object at {0} of an empty receiver; `a`, `b` at {0, 1}.
- M5. `insert(_:at:)` with two objects and a set of one index, and with one object and a set of
  two (D56: the counts must agree; no raise is stated): the contents afterwards. Each alone; may
  end the process. Both ended it ("Ended the process").
- M6. `removeAllObjects()` on three elements and on an empty array: the count (0), and
  `firstObject` is `nil`. `removeLastObject()` on `a`, `b`, `c` (`a`, `b`) and on one element
  (empty).
- M7. `removeLastObject()` on an empty `NSMutableArray`: the count afterwards. May end the
  process (D57 does not say).
- M8. `remove(_:)` on the strings `a`, `b`, `a`, `c`, `a`: `"a"` (`b`, `c`: every occurrence, by
  D58); `"z"` (no change); on an empty array. On boxes: a box equal to two elements and distinct
  from both removes both (count). `remove(_:in:)` on the same strings: `"a"` in (1, 3) (`a`,
  `b`, `c`, `a`); `"a"` in (1, 1) (no change); `"a"` in the empty range (0, 0).
- M9. `removeObject(at:)` on the strings `a`, `b`, `c`: at 0, at 1, at 2 (the contents each
  time, D59); on one element at 0 (empty).
- M10. `removeObjects(at:)`: the example of D60 ({1, 3} from `one a two b three four`); an empty
  set (no change); every index (empty); {0} and {5} of six.
- M11. `removeObjects(at:)` with a set that reaches beyond the array, {1, 9} on three elements:
  the contents. May end the process (D60: "must lie within"; no raise is stated). Bounded by M10.
  It ended the process ("Ended the process").
- M12. `removeObject(identicalTo:)` on `x1`, `x2`, `x1` where the boxes are equal and distinct:
  for `x1` (one element left, the very `x2`); for a third equal box not in the array (no change,
  count 3); on an empty array (count 0); after removing `x1`, `index(of: x1)`, which compares by
  equality, finds the equal `x2` that survived (0). `removeObject(identicalTo:in:)`: `x1` in
  (1, 2) (`x1`, `x2` left); `x1` in (1, 1) (no change); `x1` in the empty range (0, 0) (no
  change); `x1` in (2, 1), the range ending at the count (`x1`, `x2` left).
- M13. `removeObjects(fromIndices:numIndices:)` on `one a two b three four`: the indexes 1, 3
  with count 2 (as D60); the indexes 3, 1, unsorted, with count 2; count 0 (no change); the
  indexes 1, 3 with count 1 (only the first is used). K6 found that it does not build, so these
  cases have no probe and the entry is corrected ("What the oracle's build refused").
- M14. `removeObjects(fromIndices:numIndices:)` with the index 1 twice, count 2, on three
  elements: the contents. May end the process. No probe: the member does not build (K6).
- M15. `removeObjects(in:)` with an array, on the strings `a`, `b`, `c`, `a`, `d`: `a`, `d`
  (`b`, `c`); `x`, `b` (the absent one ignored, by D63); an empty array (no change); `a`, `a`
  (`b`, `c`, `d`); the receiver's own contents taken as a Swift array (empty). On boxes: equal,
  distinct boxes in the other array remove the receiver's (count).
- M16. `removeObjects(in:)` with a range: the example of D63 (four boxes entered as told, then
  (1, 2) removed: the second and fourth remain, by `tag`); (0, 0) (no change); the whole range
  (empty); the last element alone.
- M17. `replaceObject(at:with:)` on the strings `a`, `b`, `c`: at 0 and at 2 (the contents), the
  count unchanged; on boxes, whether the element afterwards is the very new box.
- M18. `replaceObjects(at:with:)` on the strings `a`, `b`, `c`: {0, 2} with `x`, `y` (`x`, `b`,
  `y`, by D65); {1} with `z`; an empty set with an empty array (no change).
- M19. `replaceObjects(at:with:)` with two indexes and one object, and with one index and two
  objects: the contents. Each alone; may end the process (D65: the counts must agree; no raise
  is stated). Both ended it ("Ended the process").
- M20. `replaceObjects(in:withObjectsFrom:)` on the strings `a`, `b`, `c`, `d`: (1, 2) with `x`
  (`a`, `x`, `d`: shrinks, by D66); (1, 2) with `x`, `y`, `z` (grows); (1, 2) with an empty
  array (`a`, `d`); (1, 2) with `x`, `y` (same length); (0, 0) with `x` (in front); (4, 0) with
  `x` (at the end).
- M21. `replaceObjects(in:withObjectsFrom:range:)` on the strings `a`, `b`, `c`, `d` with the
  other array `p`, `q`, `r`, `s`: (1, 1) and the other range (1, 2) (`a`, `q`, `r`, `c`, `d`);
  (1, 2) and (0, 1) (`a`, `p`, `d`); (1, 2) and (0, 0) (`a`, `d`); (0, 4) and (0, 4) (the other
  array's contents); the other array being the receiver's own contents taken as a Swift array,
  (0, 1) and (2, 2).
- M22. `setArray(_:)`: `a`, `b` set to `x`, `y`, `z` (the contents; the array is still the same
  object, a `Bool`); set to an empty array (count 0); set to its own contents taken as a Swift
  array (unchanged). On boxes: the elements are the very boxes of the other array.
- M23. `exchangeObject(at:withObjectAt:)` on the strings `a`, `b`, `c`: 0 and 2 (`c`, `b`, `a`);
  2 and 0 (the same); 1 and 1 (no change).
- M24. `exchangeObject(at:withObjectAt:)` with one index equal to the count, (0, 3) on three
  elements: the contents. May end the process (no raise is stated on its page). It ended the process ("Ended the process").
- M25. The subscript of a mutable array (K1): `m[1] = "x"` on `a`, `b`, `c` (`a`, `x`, `c`, as
  `replaceObject(at:with:)`, D6); reading `m[1]` afterwards. `m[3] = "x"` on three elements,
  the index equal to the count: the contents and count afterwards (whether it appends). The last
  alone; may end the process.
- M26. The inherited members see every change: on one `NSMutableArray`, after each of `add(_:)`,
  `insert(_:at:)`, `removeObject(at:)` and `replaceObject(at:with:)`, the readings `count`,
  `firstObject`, `lastObject`, `contains(_:)` of the changed element and `index(of:)` of it.
- M27. An `NSMutableArray` seen as an `NSArray` (`let a: NSArray = m`): after a change through
  `m`, `a.count` and `a === m` (the same object, so the change shows).

### B: bridging

- B1. `[1, 2, 3] as NSArray`: the count, that each element `is NSNumber`, the `intValue`s.
  `["a", "b"] as NSArray`: each `is NSString`, the texts. `[1.5, 2.5] as NSArray`, `[true, false]
  as NSArray`: the `doubleValue`s; for the booleans whether `as? Bool` succeeds on the element
  and its value. `[] as [Int] as NSArray`: count 0.
- B2. `NSArray` to a typed `Array`, by `as?`: an array of the `Int`s 1, 2, 3 to `[Int]` (the
  values), to `[Double]`, to `[String]` (`nil` expected; recorded as "is nil"), to `[Bool]`, to
  `[NSNumber]`, to `[Any]` and to `[AnyObject]` (count). An array of the booleans to `[Bool]` and
  to `[Int]`. An array of 1 and 2.5 to `[Int]` and to `[Double]`. An array of 1 and `"a"` to
  `[Int]`, to `[String]`, to `[Any]`. An empty `NSArray` to `[Int]` and to `[String]` (whether
  each is non-`nil` and empty).
- B3. Class elements keep identity (D69): a Swift `[Box]` cast to `NSArray`: each element is the
  very box; cast back with `as! [Box]`: each is the very box. An `NSArray` of boxes cast to
  `[NSObject]` and to `[Box]`.
- B4. Bridging and later changes (D70): an `NSMutableArray` of three cast to `[Any]`, then given
  a fourth element: the count of the Swift array (3). A Swift `var` array cast to `NSArray`, then
  appended to: the count of the `NSArray` (unchanged).
- B5. Sharing (D70): an immutable `NSArray` `a` of three boxes, `let s = a as! [Box]`,
  `let back = s as NSArray`: whether `back === a` (a `Bool`; [SwA] says the storage is shared
  when the copy is the same array). The same starting from an `NSMutableArray` (`false`
  expected: its copy is another object).
- B6. Elements that are Swift values without a Foundation counterpart: an array of a `struct` of
  the probe (one `Int` field) cast to `NSArray`: the count, whether an element comes back with
  `as? TheStruct` and its field, and whether the element `is NSObject` (a `Bool`).
- B7. Nested and mixed: `[[1, 2], [3]] as NSArray`: each element `is NSArray`, and the whole
  cast back with `as? [[Int]]` (the values). `[["k": 1]] as NSArray`: the element
  `is NSDictionary`, and back with `as? [[String: Int]]`. `[1, "a", 2.5] as [Any] as NSArray`:
  the classes of the three elements as in C9.
- B8. `NSNull` and optionals: `[NSNull()] as NSArray` cast with `as? [Int]` ("is nil") and with
  `as? [Int?]` (whether non-`nil`, and whether its element is `nil`). `[1, nil] as [Int?] as
  [Any] as NSArray`, in a probe of its own: the count and whether the second element
  `is NSNull`.
- B9. What a member typed `[Any]` hands back: `a.adding("c") as? [String]` on the strings `a`,
  `b` (the texts); `objects(at:)` and `subarray(with:)` the same; and an `NSArray` handed to a
  parameter of type `[Any]` (`x.isEqual(to: y as! [Any])`, a `Bool`).
- B10. `Array(slice) as NSArray` and `Array(contiguous) as NSArray` (the counts and
  elements): the spellings that build whatever B12 answers.
- B12. `b12_optional_strings_builds` confirms the direct `as NSArray` coercion of
  `["a", nil] as [String?]`. In `b12_optional_strings`, the array has two elements. The
  first is an `NSString` with text `a`, and the second is an `NSNull` with no string value.
  The compiler refused direct coercion of both `ContiguousArray<String>` and
  `ArraySlice<String>` ("What the oracle's build refused"). The public probes
  `b12_contiguous` and `b12_slice` cast through `Any` and record `nil` for both casts
  with `as? NSArray`. The public probes `b12_contiguous_builds` and `b12_slice_builds`
  bridge through `AnyObject` and record `false` for both `is NSArray` checks.
  Each case has a holdout twin.
- B11. A large bridged array: 1000 `Int`s cast to `NSArray`: `count`, `object(at: 999)`,
  `index(of: 500)`, and back with `as! [Int]` (the sum).

### F: files

- F1. `write(to:)` of an array holding a string, the integer 7, the double 2.5, `true`, a nested
  array of two strings and a dictionary of one entry, then `NSArray(contentsOf:error:)` of the
  same URL: whether the write threw, whether the read threw, the count, and each element
  converted (whether the integer still is one, the double a double, and whether `as? Bool`
  succeeds on the fourth). The first eight bytes of the file as a string (which format is
  written).
- F2. `write(toFile:atomically:)` with `true` and with `false`, and `write(to:atomically:)` with
  `true` and with `false`, on the strings `a`, `b`: the `Bool` each answers (D53), and the
  contents read back with `NSArray(contentsOfFile:)` and `NSArray(contentsOf:)`.
- F3. Elements a property list also holds, beyond the lists of D13: an array of a `Data` of
  three bytes and a `Date` at reference time 1000: `write(to:)`, then read: the bytes and the
  interval.
- F4. An element that is no property list object (a box; `NSNull()`):
  `write(toFile:atomically:)` (`false` by D53) and whether a file exists afterwards (a `Bool`);
  `write(to:atomically:)` (a `Bool`); `write(to:)` (whether it threw, `domain` and `code`). The
  same with the offending object one level down, inside a nested array.
- F5. A place that cannot be written (a file inside a directory that does not exist, under the
  temporary directory): the `Bool` of the two `atomically` members; whether `write(to:)` threw,
  its `domain` and `code`.
- F6. Reading what is not there or not an array: a missing file with `NSArray(contentsOfFile:)`
  and `NSArray(contentsOf:)` ("is nil", `true` by D13) and with `NSArray(contentsOf:error:)`
  (threw, `domain`, `code`); a file holding a property list whose root is a dictionary (the same
  three); a file of bytes that are no property list (`hello`); an empty file.
- F7. Reading a text property list in the old style, the file's bytes being `( a, b, "c d" )`:
  `NSArray(contentsOfFile:)` ("is nil", and the texts if not). Reading an XML property list the
  probe writes itself, an array of two strings.
- F8. Mutability of what is read (D13): an array holding a nested array, a dictionary and a
  string that holds letters outside ASCII and is longer than one letter is written, then read with
  `NSArray(contentsOfFile:)`. For the result and for each of the three elements: whether it
  `isKind(of:)` the mutable class (`NSMutableArray`, `NSMutableDictionary`, `NSMutableString`),
  and whether `copy()` answers the very object (eight `Bool`s); and, the reading that decides
  (see "Means of observation"), the result archived and unarchived: whether it threw, the count,
  and whether each of the four levels comes back as the mutable class. By D13 the elements come
  back immutable (`false`) and the result of `NSArray(contentsOfFile:)` too; by D13 and [NMm]
  the result of `NSMutableArray`'s initializers comes back mutable (`true`). The oracle runs
  answered `isKind(of:)` `true` on every level, and `copy()` a new object for the array, the
  nested array and the dictionary and the very string, the same for `NSArray(contentsOfFile:)`
  as for `NSMutableArray`'s initializers; neither reading tells an immutable level from a mutable
  one, so neither settles the item. The same readings for the spellings of `NSMutableArray`'s
  initializer that K2 finds to build: `init(contentsOf:)` and `init(contentsOfFile:)`;
  `init(contentsOfURL:)` does not build. Two control probes archive an array of the same shape
  made in memory, one of the immutable classes at every level and one of the mutable classes.
  Their goldens show that the archive reading separates arrays and dictionaries (the immutable
  control answers `false` for the array, the nested array and the dictionary, the mutable one
  `true`) but not strings (both controls answer `true` for the string). For the array, the
  nested array and the dictionary read with `NSArray(contentsOfFile:)` the archive reading
  answered `true`, the same as for `NSMutableArray`'s initializers: the simulator hands back
  mutable containers where D13 says immutable ones (PROMPT.md §3; the golden decides). The string
  level is read another way, for the same three readers and the same two controls: whether the
  string's `classForKeyedArchiver` and `classForCoder` are `NSMutableString` or `NSString`
  (compared by identity), and whether archiving the string alone and unarchiving it allowing
  `NSString` only throws. Both getters identify `NSString` in
  `f8_string_class_control_immutable` and `NSMutableString` in
  `f8_string_class_control_mutable`. Both identify `NSString` for all three readers in
  `f8_string_class_nsarray`, `f8_string_class_mutable_contentsOf` and
  `f8_string_class_mutable_contentsOfFile`. Strict unarchiving succeeds in all five probes.
- F9. An empty array written and read back by each pair of members (count 0, and not `nil`).
- F10. `classForCoder`, which the string-level reading of F8 calls
  (https://developer.apple.com/documentation/objectivec/nsobject-swift.class/classforcoder), on
  other receivers: for an `NSArray` of two strings, an empty one and an `NSMutableArray`, whether
  it is `NSArray`, `NSMutableArray` or the receiver's dynamic class (three `Bool`s); for an
  `NSObject` subclass that overrides nothing, whether it is that subclass; and for a subclass
  that overrides only `classForCoder` to answer `NSString`, whether `classForKeyedArchiver` is
  `nil`, is `NSString` or is the subclass itself. The `f10_class_for_coder_array` and
  `f10_class_for_coder_empty` goldens record `NSArray`, and `f10_class_for_coder_mutable`
  records `NSMutableArray`, each distinct from the receiver's dynamic class.
  `f10_class_for_coder_subclass` records the plain subclass itself.
  `f10_class_for_coder_override` records `NSString` for `classForKeyedArchiver`.
  For an application subclass with `count` and `object(at:)` only,
  `f10_class_for_coder_array_subclass` and `f10_keyed_class_array_subclass` record
  `NSArray` for the inherited `classForCoder` and `classForKeyedArchiver`, respectively.
  When the subclass overrides `classForCoder` to return its own class,
  `f10_keyed_class_array_subclass_self` records that class for `classForKeyedArchiver`.
  The last case has a holdout twin.
  For an application `NSMutableArray` subclass that implements the primitive methods and
  holds two strings, `f10_class_for_coder_mutable_array_subclass` and
  `f10_keyed_class_mutable_array_subclass` each record `NSMutableArray` for the inherited
  getter. `f10_keyed_class_mutable_array_subclass_self` records the subclass when its
  `classForCoder` override returns its own class. The last case has a holdout twin.

### R: archiving

- R1. `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding: true)` of an `NSArray`
  holding two strings and a number, then
  `NSKeyedUnarchiver.unarchivedObject(ofClasses:from:)` with `NSArray`, `NSString` and
  `NSNumber`: whether either threw, whether the result `isEqual` to the original, and whether it
  `isKind(of: NSMutableArray.self)` (`false`, D41).
- R2. The same for an `NSMutableArray` (allowing `NSMutableArray`): equal, and
  `isKind(of: NSMutableArray.self)` (`true`, D41: archiving keeps mutability); and for an
  `NSArray` that holds an `NSMutableArray`: the mutability of each level.
- R3. An empty array, immutable and mutable, through the same round trip: the count and the
  mutability.
- R4. `NSArray.supportsSecureCoding` and `NSMutableArray.supportsSecureCoding` (two `Bool`s).
  An archive of an array holding a string, unarchived allowing only `NSArray`: whether it threw,
  and `domain` and `code` if so.

In `r1_archive_immutable` and `r2_archive_mutable`, both reads yield equal arrays
and only the second is mutable. In `r2_archive_nested_mutable` the outer array is
immutable and the inner one mutable. In `r3_archive_empty_immutable` and
`r3_archive_empty_mutable` both counts are zero and each keeps its mutability.
Both classes report true in `r4_supports_secure_coding`. The read allowing only
the array class does not throw in `r4_unarchive_only_nsarray`. See
[NSCoding](NSCoding.md) Y10, Y10a and Y15 for the keys and archived classes.

### O: the option set

- O1. The raw values of `NSBinarySearchingOptions.firstEqual`, `.lastEqual` and
  `.insertionIndex`, each as an integer; that the three differ and that each is a single bit
  (`nonzeroBitCount == 1`, three `Bool`s).
- O2. The set algebra the conformances give: `[.firstEqual, .insertionIndex].rawValue` against
  the sum of the two; `contains`; `union`, `intersection`, `subtracting` of two values (raw
  values); `NSBinarySearchingOptions(rawValue: 0).isEmpty` and `== []`;
  `NSBinarySearchingOptions(rawValue: 1 << 20).rawValue` (whether an unnamed bit is kept).

### X: together

- X1. One `NSMutableArray` through a sequence: `add` `a`, `b`, `c`; `insert("x", at: 1)`;
  `removeObject(at: 0)`; `replaceObject(at: 0, with: "y")`; `exchangeObject(at: 0,
  withObjectAt: 2)`; `removeLastObject()`: the contents after each step.
- X2. Elements that change (D1): an array holding an `NSMutableString` `ab`; after `append("c")`
  on the string, the element's text read through the array, `contains("abc")`, `index(of:
  "ab")` as "is `NSNotFound`", and whether the array still `isEqual(to:)` a copy of its former
  self taken with `NSArray(array:copyItems: true)` before the change.
- X3. Arrays in other collections: an array as a value of an `NSDictionary` read back (the very
  array); two equal arrays in an `NSSet` made from both (count 1); an array holding an
  `NSDictionary` holding an array, compared with an equal structure built separately.
- X4. Size: 10 000 numbers added one by one: `count`, `index(of:)` of the last, `lastObject`;
  after `removeObjects(in:)` with the range of the first half, `count` and `firstObject`.
- X5. Search, change, search: on the strings `a`, `b`, `c` as a mutable array, `index(of: "c")`
  before and after `insert("z", at: 0)` and after `remove("a")`.
- X6. Sorting then searching: an `NSMutableArray` of the numbers 9, 1, 5, 3, 7 after
  `sort(comparator:)`, searched with the binary search and the same comparator for 5 (2) and,
  with `.insertionIndex`, for 4 (2).
- X7. A derived array is independent: `subarray(with:)`, `adding(_:)` and `objects(at:)` of an
  `NSMutableArray`, each kept, after the receiver is emptied: the three counts; and the receiver
  after the derived arrays are dropped.
- X8. Enumerating a derived view while the source changes: the Swift `[Any]` got from
  `m as! [Any]` is iterated by `for`-`in` while each turn appends to `m`: the number of turns
  (3 for three elements, by D70) and the final count of `m`.
- X9. An array as a `CVarArg` (the conformance of both classes): normal,
  `String(format: "%@", NSArray(array: ["a", "b"]))` against `description` (a `Bool`, and the
  text); boundary, an empty `NSArray` and an `NSMutableArray` of one formatted with `%@`;
  interaction, `String(format: "%@", arguments: [NSArray(array: ["a"])])` against `description`
  of that array (a `Bool`). `String(format:arguments:)` is the `Foundation/String` entry; its
  declaration takes `[any CVarArg]`, not a `va_list`
  (https://developer.apple.com/documentation/swift/string/init(format:arguments:)), so
  `withVaList` does not apply; `NSString(format:arguments:)` has no entry and is not used. What
  the probe records: whether the formatted text equals `description`, and the formatted text
  itself. The oracle records equality with `description` in `x9_format_strings`,
  `x9_format_empty`, `x9_format_mutable_one` and `x9_format_arguments`. Each golden also
  records the formatted text and its UTF-16 code units. The text is `"(\n)"` in
  `x9_format_empty`, `"(\n    a,\n    b\n)"` in `x9_format_strings`, and `"(\n    a\n)"`
  in both `x9_format_mutable_one` and `x9_format_arguments`. Each case has a holdout twin.
- X10. `NSObjectProtocol` used on purpose through a value of that type,
  `let o: NSObjectProtocol = a` on the strings `a`, `b`: `o.isEqual(NSArray(array: ["a", "b"]))`,
  `o.hash == a.hash`, `o.isKind(of: NSArray.self)`, `o.responds(to: #selector(NSArray.object(at:)))`
  and `o.isProxy()` (five `Bool`s); boundary, the same on an empty array; interaction, an
  `NSMutableArray` through the same value after `add(_:)` (`hash`, `isEqual`). The five members
  are the `NSObjectProtocol` entries of `Foundation/NSObject`, called on a constant whose
  static type is the protocol, so the call goes through the protocol and not through the
  class's own members. The `hash` reading is a comparison. The value itself is not specified
  (Q-items), so the probe records only the `Bool`. The oracle records true for equality,
  hash agreement, the class check and the selector check, and false for `isProxy()`, in
  `x10_protocol_members` and `x10_protocol_members_empty`. After the append,
  `x10_protocol_mutable_add` records `hash_agrees: true`, `is_equal_new: true` and
  `is_equal_old: false`. Hash agreement compares the protocol and class readings after
  mutation. Each case has a holdout twin of other strings. Q2 and Q4 already reach
  `isEqual(_:)` and `hash` through the class's own type.

## Boundaries and interactions of each symbol

Where the three kinds of case of §7.6 step 4 lie for each symbol; the item names are those above.
The first 11 rows cover the 14 catalog entries moved from `Foundation/Bridge` to
`Foundation/NSArray`. The last row covers a symbol outside this area's catalog entries.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `NSArray` (the class), `NSArray:NSCopying`, `NSArray:NSFastEnumeration` | C4 | C1 | Q6, E10 |
| `NSArray.count` | G1 | G1 (empty) | M26 |
| `NSArray.object(at:)` | G2 | G2 (index 4) | M26, X1 |
| `NSArray.init()`, `NSMutableArray.init()` | C1 | C1 | Q1 (two empty arrays) |
| `NSMutableArray` (the class) | M1 | M6 | M27, Q7 |
| `NSMutableArray.init(capacity:)` | C10 | C10 (0), C11 | C10 (grows) |
| `NSMutableArray.add(_:)` | M1 | M1 (empty) | X1, M26 |
| `NSMutableArray.insert(_:at:)` (one object) | M3 | M3 (at the count, empty) | X1, X5 |
| `NSMutableArray.removeLastObject()` | M6 | M6 (one element), M7 | X1 |
| `NSMutableArray.removeObject(at:)` | M9 | M9 (one element) | X1, M26 |
| `NSMutableArray.replaceObject(at:with:)` | M17 | M17 (last) | X1, M25 |
| `NSObjectProtocol` of both classes | Q2, X10 | Q4 (empty), X10 (empty) | Q9, X10 (mutable) |
| `CVarArg` of both classes | X9 | X9 (empty, one) | X9 (`String(format:arguments:)`) |
| the other 10 conformances of `NSArray` | C9, Q2, T9 | Q9, T10 (empty) | R1, R4, E12 |
| `init(object:)` | C2 | C2 (an array as the object) | C12 |
| `init(objects:count:)` (both of `NSArray`, that of `NSMutableArray`) | C3 | C3 (0, `nil`) | K5 |
| `init(objects:)`, `init(arrayLiteral:)` | C9 | C9 (none) | K3, K9 |
| `init(array:)` (both) | C4 | C5 | C8, K9 |
| `init(array:copyItems:)` | C6 | C6 (`self`) | C7, X2 |
| `init(contentsOf:)`, `init(contentsOfFile:)` | F2 | F6 | F7, F8 |
| `init(contentsOf:error:)` | F1 | F6 | F3 |
| `init(contentsOfURL:)` (both classes), `init(contentsOfURL:error:)` | none: unavailable (K2) | none | none |
| `init(coder:)` (both classes) | R1, R2 | R3 | R4 |
| `contains(_:)` | G5 | G5 (empty) | G6, G7, G8 |
| `firstObject`, `lastObject` | G3 | G3 (empty) | M26 |
| the subscripts | G2 | K1 | M25 |
| `objects(at:)` | G4 | G4 (empty set) | W5, X7 |
| `objectEnumerator()`, `reverseObjectEnumerator()` | E7, E8 | E7, E8 (empty, exhausted) | E9, E10 |
| `index(of:)`, `index(of:in:)` | I1, I2 | I2 (empty range), I3 | G6, G7, X5 |
| `indexOfObjectIdentical(to:)`, `indexOfObjectIdentical(to:in:)` | I4 | I4 (absent box; empty range; range ending at the count) | G8 for `indexOfObjectIdentical(to:)`; I4 (`x2` present only outside the range) for the ranged form |
| `indexOfObject(passingTest:)` | I5 | I5 (empty) | I6 |
| `indexOfObject(options:passingTest:)` | I7 | I7 (`.reverse`) | I8 |
| `indexOfObject(at:options:passingTest:)` | I7 | I7 (empty set), I11 | I7 (`.reverse`) |
| `indexesOfObjects(passingTest:)` | I9 | I9 (none, empty) | I9 (stop) |
| `indexesOfObjects(options:passingTest:)` | I10 | I10 (`.reverse`) | I10 (`.concurrent`) |
| `indexesOfObjects(at:options:passingTest:)` | I10 | I10 (empty set), I11 | I10 (`.reverse`) |
| `index(of:inSortedRange:options:usingComparator:)` | I12 | I13, I14 | I15, X6 |
| `enumerateObjects(_:)` | E1 | E1 (empty) | E1 (stop) |
| `enumerateObjects(options:using:)` | E2 | E5 | E3, E4 |
| `enumerateObjects(at:options:using:)` | E6 | E6 (empty set), I11 | E6 (`.reverse`, stop) |
| `firstObjectCommon(with:)` | Q5 | Q5 (empty) | Q5 (boxes) |
| `isEqual(to:)` | Q1 | Q1 (empty) | Q3, X2, B9 |
| `adding(_:)`, `addingObjects(from:)` | W1, W2 | W1, W2 (empty) | W5, X7, B9 |
| `subarray(with:)` | W3 | W3 (empty range), W4 | W5, X7 |
| `sortedArrayHint`, `sortedArray(_:context:hint:)` | S9 | S8, S10 | S9 (other hint) |
| `sortedArray(_:context:)` | S6 | S6 (empty) | S7 |
| `sortedArray(using:)` | S11 | S11 (empty) | K10 |
| `sortedArray(comparator:)`, `Comparator` | S1 | S1 (empty, one) | S5, K8, X6 |
| `sortedArray(options:usingComparator:)` | S2 | S4 | S3 |
| `componentsJoined(by:)` | T1 | T1 (empty, one) | T2 |
| `description` | T3 | T3 (empty) | T4, T9 |
| `description(withLocale:)` | T5 | T5 (`nil`) | T8 |
| `description(withLocale:indent:)` | T6 | T6 (levels), T7 | T8 |
| `write(to:)` | F1 | F9 | F4, F5 |
| `write(to:atomically:)`, `write(toFile:atomically:)` | F2 | F9 | F4, F5 |
| `pathsMatchingExtensions(_:)` | T11 | T11 (empty lists) | T12 |
| `value(forKey:)` | V1 | V1 (empty) | V2 |
| `setValue(_:forKey:)` | V3 | V3 (empty) | V3 (`nil`, immutable receiver) |
| `makeIterator()`, `underestimatedCount` | E10 | E11 | E12, E13, E14 |
| `customMirror` | T10 | T10 (empty) | T10 (mutable) |
| the 15 conformances of `NSMutableArray` | K3, K7 | R3 | R2, Q7 |
| `addObjects(from:)` | M2 | M2 (empty) | M2 (own contents) |
| `insert(_:at:)` (objects and index set) | M4 | M4 (empty) | M5 |
| `removeAllObjects()` | M6 | M6 (empty) | G3 |
| `remove(_:)`, `remove(_:in:)` | M8 | M8 (absent, empty range) | X5 |
| `removeObjects(at:)` | M10 | M10 (empty set) | M11 |
| `removeObject(identicalTo:)`, `removeObject(identicalTo:in:)` | M12 | M12 (absent box; empty array; empty range; range ending at the count) | M12 (`index(of:)` after the removal finds the equal box that survived; a range that holds `x2` and not `x1`) |
| `removeObjects(fromIndices:numIndices:)` | none: unavailable (K6) | none | none |
| `removeObjects(in:)` (array) | M15 | M15 (empty) | M15 (own contents) |
| `removeObjects(in:)` (range) | M16 | M16 (empty range) | X4 |
| `replaceObjects(at:with:)` | M18 | M18 (empty) | M19 |
| `replaceObjects(in:withObjectsFrom:)` | M20 | M20 (empty ranges) | M20 (grows, shrinks) |
| `replaceObjects(in:withObjectsFrom:range:)` | M21 | M21 (empty other range) | M21 (own contents) |
| `setArray(_:)` | M22 | M22 (empty) | M22 (own contents) |
| `exchangeObject(at:withObjectAt:)` | M23 | M23 (same index), M24 | X1 |
| `sort(_:context:)`, `sort(using:)` | S14 | S12 (empty) | K10 |
| `sort(comparator:)`, `sort(options:usingComparator:)` | S12, S13 | S12 (empty, one) | X6 |
| `NSBinarySearchingOptions`, `firstEqual`, `lastEqual`, `insertionIndex`, `init(rawValue:)`, the 8 conformances | O1 | O2 | I12, I13, I16 |
| `NSObject.classForCoder` | F10 (arrays), F10 (plain subclass) | F10 (empty array) | F10 (`classForKeyedArchiver` with an override; `NSArray` and `NSMutableArray` subclasses), F8 (strings of an array read from a file) |
| the bridge between `Array` and `NSArray` (D68 to D71) | B1, B2, B3 | B2 (empty), B8, B10 | B4, B5, B6, B7, B9, B11, X8 |

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named
(`nashi-implementer.md` R62).

- N1. The exceptions the pages document. An index equal to or beyond the count in
  `object(at:)`, the subscript, `removeObject(at:)` and `replaceObject(at:with:)` (D16, D59,
  D64); an index beyond the count in `insert(_:at:)` (D55); a set with an index outside the
  array in `objects(at:)` (D18); a range that reaches beyond the array in `index(of:in:)`,
  `subarray(with:)`, `remove(_:in:)`, `removeObject(identicalTo:in:)` and the binary search
  (D22, D40, D58, D61, D30); `.firstEqual` together with `.lastEqual` (D30); the index set
  {5, 6} of D56; `init(array:copyItems: true)` with an element that does not adopt `NSCopying`
  (D11); a change of the array during fast enumeration (D36). Each would end the process; the
  pages say what happens. The nearest inputs that the pages allow are probed instead: the last
  valid index (G2, M9, M17), insertion at the count (M3), ranges that end at the count (I2, W3,
  M8, I14), each option alone (I12), the sets {4, 5} and {1, 2, 6} of D56 (M4).
- N2. A count for `init(objects:count:)` that is negative or greater than the C array holds
  (D9): it reads memory that is not the probe's. It would be settled by nothing a probe may do.
- N3. An array that holds itself (directly or through a dictionary): its description, debug description,
  `isEqual(_:)` and hash might not end. It would be settled by a timeout, which a probe
  cannot record.
- N4. Several threads changing one `NSMutableArray` at once: no page says whether the class may
  be shared, although [NM] lists `Sendable`. It would be settled by two threads adding distinct
  objects and the final count.
- N5. A comparator that is not a consistent order (answers ascending for every pair, or changes
  its answers between calls), and the binary search on an array that is not sorted (D29:
  undefined): the result depends on the algorithm. It would be settled by fixed scrambled inputs
  and the resulting orders or indexes.
- N6. Identity of elements that came from Swift values: whether `indexOfObjectIdentical(to:)`
  finds a string or a number that was bridged from a `String` or an `Int` anew for the call. The
  answer depends on how the platform represents small values, not on the array. It would be
  settled by `indexOfObjectIdentical(to: "a")` on an array bridged from `["a"]`.
- N7. A change of the array from inside the block of `enumerateObjects` or of a test member, and
  the stop flag set back to `false` after it was set (D24: only ever set it to `true`). They
  would be settled by a block that appends on its first call, with the number of calls recorded.
- N8. `value(forKey:)` and `setValue(_:forKey:)` when an element does not answer the key (a
  string asked for `"n"`): it raises through key-value coding of the element, which is
  `Foundation/KVC`.
- N9. Any timing: the constant-time and linear-time notes of [G-Ar] and [SwA], and whether a
  hint makes sorting faster (D45).
- N10. Withdrawn: an array passed as a `CVarArg` is item X9.
- N11. A subclass of `NSArray` or `NSMutableArray` written by the probe that overrides only the
  primitive methods (D4), and whether the other members then work through them. It would be
  settled by such a subclass counting the calls of `count` and `object(at:)` under
  `index(of:)`, `contains(_:)` and `for`-`in`.
- N12. `description` of very large or very deeply nested arrays, and the locale's effect on
  element classes other than numbers (dates, for one): the areas of those classes.
- N13. The class of the array that `adding(_:)`, `addingObjects(from:)`, `subarray(with:)`,
  `objects(at:)`, `sortedArray(comparator:)` and the other members that answer `[Any]` hand back
  before Swift bridges it: every Swift declaration of these members returns an `Array`, and
  bridging takes an immutable copy (D70), so no call through the documented declarations reaches
  the object itself. What a caller receives is W5. It would be settled only by sending the
  message through the Objective-C runtime, which these probes do not do.

- N14. The order in which the binary search probes a range is recorded whole by the sweeps `i12_sweep_*` and
  `i13_sweep_*` (`nashi-probe-author.md` R68); no rule is assumed, and none may be taken from the final indices of I13 alone.
  `*_distinct_*` (one per option set: `[]`, `.insertionIndex`, `.firstEqual`, `.lastEqual`): distinct numbers 0, 2, 4, ...
  with lengths 1 to 17, every target from -1 to twice the length (present and absent), searched over the whole array
  and over a sub-range after three leading elements, recording the index and every pair the comparator received.
  `*_runs_*` (the same four option sets): 5 searched on every run of fives (every start and length) in arrays of
  lengths 1 to 10, between 1s and 9s, whole and sub-range. Any probe-order rule in the implementation is a reading
  of these goldens.
  Answer (goldens `i12_sweep_distinct_none`, `_first`, `_last`, `i13_sweep_distinct_insertion`,
  `i12_sweep_runs_none`, `_first`, `_last`, `i13_sweep_runs_insertion`, every key): while more than
  one candidate is left (at first the whole range), the search compares the candidate at the
  start of the candidates plus the greatest power of two below their number. An ascending answer
  keeps that element and the ones after it, a descending one the elements before it; an equal one
  is answered at once without `.firstEqual` and `.lastEqual` (with or without `.insertionIndex`),
  goes left with `.firstEqual` and right with `.lastEqual`. The one candidate left is then
  compared once more, even when it was compared already: equal answers it (the place after it
  with `.lastEqual` and `.insertionIndex`); ascending answers the place after it with
  `.insertionIndex`, or with `.firstEqual` when the element after it compared equal, and
  otherwise `NSNotFound`; descending answers it with `.insertionIndex` and otherwise
  `NSNotFound`. Lengths beyond 17 (distinct) and 10
  (runs), and `.firstEqual` or `.lastEqual` together with `.insertionIndex` on the sweeps' inputs,
  are not probed by a sweep; the sweeps at those lengths and option sets would settle them.

- N15. Debug descriptions beyond T9. The public probe `n15_text_derived_numbers` compares
  address-normalized debug text from `adding(_:)` and `subarray(with:)` with direct
  construction of the same numeric contents. It covers singleton and two-element results
  from both methods, plus the empty subarray. Its golden records `__NSArrayI_Transfer`
  for both nonempty results from each method. Direct construction records
  `__NSSingleObjectArrayI` for the singleton and `__NSArrayI` for the pair. Both the
  empty subarray and the directly constructed empty array record `__NSArray0`.
  For each set of matching contents, the numeric text after the label and address agrees.

## Ended the process

Each case below ended the oracle host's process on the area's first run
(`nashi-probe-author.md` R64, `nashi-spec-author.md` R66). The probe was removed; the precondition
is stated as a property of the receiver and the inputs, and the probes named bound the case. The
other calls marked "May end the process" (C3 with the `nil` pointer, I3, I16, E9, W4, S10, T7, M7,
M25 at the count) did not end it and have goldens; M14 has no probe (K6).

- C11. `NSMutableArray(capacity: -1)`, the class itself (probe `c11_capacity_negative`,
  removed). Precondition: the capacity is not negative; the parameter is an `Int` and no page
  gives a meaning to a negative one. Bounded by `c10_capacity_0` (the nearest input, 0),
  `c10_capacity_10` and `c10_capacity_1000`.
- I11. `indexOfObject(at:options:passingTest:)`, `indexesOfObjects(at:options:passingTest:)` and
  `enumerateObjects(at:options:using:)`, each with the set {3, 9} on an immutable `NSArray` of
  the numbers 1 to 5 made with `init(array:)` (probes `i11_indexOfObject_at_beyond`,
  `i11_indexesOfObjects_at_beyond`, `i11_enumerate_at_beyond`, removed). Precondition: every
  index of the set is below the receiver's count, the condition D18 states for `objects(at:)`.
  Bounded by `i11_indexOfObject_at_inside`, `i11_indexesOfObjects_at_inside` and
  `i11_enumerate_at_inside` (the set {3, 4}, whose last index is the last of the array).
- M5. `insert(_:at:)` with an array and an index set on an `NSMutableArray` made with
  `init(array:)` from strings: two objects with a set of one index, and one object with a set of
  two (probes `m5_two_objects_one_index`, `m5_one_object_two_indexes`, removed). Precondition:
  the number of objects equals the number of indexes in the set (D56). Bounded by the `m4_`
  probes, whose counts agree, among them `m4_insert_set_into_empty` (one object, one index).
- M11. `removeObjects(at:)` with the set {1, 9} on an `NSMutableArray` of three strings (probe
  `m11_removeObjects_at_beyond`, removed). Precondition: every index of the set is below the
  receiver's count (D60). Bounded by `m10_removeObjects_at_ends` ({0, 5} of six, the last index
  of the array) and `m10_removeObjects_at_all`.
- M19. `replaceObjects(at:with:)` on an `NSMutableArray` of three strings with two indexes and
  one object, and with one index and two objects (probes `m19_two_indexes_one_object`,
  `m19_one_index_two_objects`, removed). Precondition: the number of objects equals the number of
  indexes in the set (D65). Bounded by `m18_replace_set_0_2`, `m18_replace_set_1` and
  `m18_replace_set_empty`, whose counts agree.
- M24. `exchangeObject(at:withObjectAt:)` with 0 and 3 on an `NSMutableArray` of three strings
  (probe `m24_exchange_at_count`, removed). Precondition: both indexes are below the receiver's
  count. Bounded by `m23_exchange_0_2` and `m23_exchange_2_0` (the last index, 2) and
  `m23_exchange_1_1`.
- T12. `pathsMatchingExtensions(["txt"])` on an immutable `NSArray` made with `init(array:)` from
  `a.txt`, the number 7 and `b.txt` (probe `t12_paths_with_number`, removed). Precondition: every
  element of the receiver is a string; D51 speaks of the elements as file names. Bounded by
  `t12_paths_with_digit_string` (the same receiver with the string `"7"` in place of the number)
  and the `t11_` probes.
- V2. `value(forKey: "count")` on an immutable `NSArray` of the two number arrays `[1]` and
  `[1, 2]` (probe `v2_value_forKey_count`, removed). Precondition: every element answers the key
  through its own `value(forKey:)`, and an element that is an array does so only when each of its
  own elements answers the key (D52 applied to that element); a number element does not answer
  `"count"`. Bounded by `v2_value_forKey_at_count` (the same receiver, `"@count"`),
  `v2_value_forKey_nested_length` (an array of string arrays with the key `"length"`, which the
  inner elements answer) and `v1_value_forKey_length`.

## Probes

What the probe files of the area hold; nothing here is a statement about Apple's behavior.

- Public probes are in `conformance/probes/Foundation/NSArray/`: the 135 compile probes the
  `api-docs` entries name, and 647 probes of the items above. Each probe's name begins with the
  item it observes in lower case (`c1_`, `i13_`), and each case of an item that a section above
  lists has its own probe; every item of "Unspecified" has at least one public probe whose inputs
  make the answers it leaves open differ (`nashi-probe-author.md` R59): K (45), C (35), G (36), I
  (95), E (42), Q (30), W (18), S (43), T (86), V (8), M (88), B (48), F (61), R (7), O (4) and X
  (17), except the cases the oracle's first run answered without a golden: the spellings of K1, K2,
  K6 and K7 that did not build ("What the oracle's build refused"), with them M13 and M14, which
  call a member that does not build, and the calls of C11, I11, M5, M11, M19, M24, T12 and V2 that
  ended the process ("Ended the process"), whose probes were removed and which the probes named
  there bound. The `b12_contiguous` and `b12_slice` probes ask at run time since the build
  refused their first spelling. The spellings of
  K1, K2, K6 and K7 that build are each in a probe that holds nothing else, and the other calls
  marked "May end the process" are each alone in a public probe.
- The holdout, in `conformance/holdout/Foundation/NSArray/`, holds 219 probes (21.5% of 1017):
  34 compile probes that reach a declaration in another form than its public compile probe, and
  185 probes of the groups K (8), C (7), G (8), I (18), E (11), Q (9), W (5), S (12), T (33),
  V (3), M (22), B (19), F (15), R (2), O (1) and X (12). Each holdout probe has a public probe
  that observes the same case of the same item with other inputs (`nashi-probe-author.md` R60); no
  item and no case is observed by the holdout alone, and no call marked "May end the process" is in
  the holdout. The holdout has a probe in every group but not of every item: B6, B8, C1, C5, C7,
  C8, E4, E5, E9, F7, I3, I8, I11, I16, K2, K6, K7, K11, M7, M25, M27, O1, Q8, R3, R4, S5, S10,
  T7, T12, V2, W4, W5, X2, X4 and X8 have public probes only, and of F8 the holdout holds the
  `isKind(of:)` and `copy()` readings and the string-level class reading, not the archive reading.

## For the implementer

Not a statement about Apple's behavior.

- `NSArray` and `NSMutableArray` reach the target through `M4/target-carries-nsarray-sources`
  and the listing item `Foundation/NSArray` (ADR-0055, ADR-0142). The listing item puts the area
  in `conformance/TARGET_AREAS.txt`; from then on the goldens of these probes judge Nashi's
  classes. `[String?] as NSArray` has to build on the target, as the oracle's build
  accepts it. For `ContiguousArray` and `ArraySlice`, the oracle compiler rejects direct
  `as NSArray` coercions ("What the oracle's build refused"). Target conformance checks
  the conditional casts through `Any` and the type checks after conversion to `AnyObject`.
  The two `_builds` probes for those types exercise the latter checks at run time.
- The F8 string-class probes and the F10 probes call `NSObject.classForCoder`
  (https://developer.apple.com/documentation/objectivec/nsobject-swift.class/classforcoder),
  an entry of this area ("The declarations"). The target has to declare it, overridable, with
  the answers the F8 and F10 goldens record, and `classForKeyedArchiver` has to follow an
  override of it (`f10_class_for_coder_override`). Nashi's string storage uses the
  `NSMutableString` class for both frozen and mutable strings. Both coding class properties
  report `NSString` for the frozen instances used by the F8 probes. The implementation shares
  the default coding-class substitution across clusters. The inherited `classForKeyedArchiver`
  forwards to `classForCoder`, including when an override returns the receiver's own class
  as in the F10 array-subclass probes.
- The K10, S11 and S14 number selector probes call `compare:` on numbers on the simulator, and
  their goldens sort the numbers. The target exposes its existing `NSNumber.compare(_:)` as
  `compare:` for selector dispatch.
- The documented exceptions of N1 are preconditions the pages state; an implementation traps on
  them as the pages word them (an index not below the count, a range whose end exceeds the
  count), never on the inputs of a probe (`nashi-implementer.md` R10, R64).
- Where a source and a golden disagree (D13 with F8; D21 with G7; D27 with I7; D29 with I13;
  D50 with T6 and T8; D68 with B12) the golden decides, and each of those statements is marked with the
  golden's answer (PROMPT.md §3, `nashi-implementer.md` R63).

<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSDictionary

Spec memo for the classes `NSDictionary` and `NSMutableDictionary` (creation, lookup by key,
keys and values, equality of keys, enumeration, sorting and filtering keys by value, mutation,
`isEqual`, hashing and copying, the text descriptions, writing to and reading from property list
files, the file-attribute accessors, archiving), for the iterator `NSDictionary.Iterator`, for
the enumerator class `NSEnumerator` and the iterator `NSFastEnumerationIterator` that the
enumeration members hand out, for the option sets `NSEnumerationOptions` and `NSSortOptions`
that they take, and for the bridging between Swift's `Dictionary` and `NSDictionary`, keys and
values included (PROMPT.md §7.6 step 2).

Every statement under "Documented behavior" is an own-words summary of the cited source; nothing
is quoted. "Unspecified" marks what the sources do not say; each such item states the inputs that
make the open answers differ and the value that tells them apart. The statements that rest on an
observation are those of "What the oracle's build refused", "Ended the process" and the answers
added to K1, K2, K5, K6, C9, L4 and O2, all from the oracle's first run of this area, and the
answers under "Unspecified" that cite their goldens. Where a documented statement
and a golden disagree, the golden decides (PROMPT.md §3).

The public probes of this area are judged on the Nashi target through
`conformance/TARGET_AREAS.txt`.

The reference pages say that keys are unique under `isEqual(_:)`, that keys are copied and
values are kept by strong reference, that neither may be `nil`, which initializers raise on
which bad input, that `allKeys`, `allValues` and the order of entries are undefined, how
`value(forKey:)` treats a key that starts with `@`, that `setValue(_:forKey:)` with `nil`
removes, how `isEqual(to:)` compares, how `description` orders string keys and how the
`description(withLocale:indent:)` family indents and renders each element, which kinds of
object a written property list may hold, what each file-attribute accessor answers when its key
is missing, that `.reverse` is undefined for dictionaries, and how bridging to `Dictionary`
copies. The archived "Collections Programming Topics" adds that keys must implement `hash` and
`isEqual:` as well, how the copying members treat the mutability of each level, that fast
enumeration of a dictionary yields its keys and raises when the dictionary is changed under it,
and that an exhausted enumerator stays exhausted. No source gives the order in which entries
come out, which of two equal keys or values survives, how numbers, strings and booleans of
different classes compare as keys, the exact text of any description, what `value(forKey:)`
answers for `@count` and its kin, the result class of copies and of the initializers that take
a dictionary, the value of `hash`, the raw values of the option constants, the format of a
written file, or the error of a failed read or write.

## Sources

Fetched 2026-12-04, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the archived guide was read as the HTML
pages named. The exact URL of each symbol is in `api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [ND] | https://developer.apple.com/documentation/foundation/nsdictionary (overview: entries, unique keys, `NSCopying` keys, no `nil`, literals, subscripting, `for`-`in`, the primitive methods of the class cluster; lists of members and conformances) |
| [NDm] | the member pages under [ND] that `api-docs` lists for `NSDictionary`, among them `init(objects:forkeys:)`, `init(objects:forkeys:count:)`, `init(object:forkey:)`, `init(dictionary:)-9fw1u`, `init(dictionary:)-4gc13`, `init(dictionary:copyitems:)`, `init(dictionaryliteral:)`, `init(contentsof:)`, `init(contentsof:error:)`, `init(contentsofurl:error:)`, `init(contentsofurl:)-1pcl`, `init(contentsofurl:)-7fxy9`, `init(contentsoffile:)`, `init(coder:)`, `sharedkeyset(forkeys:)`, `count`, `isequal(to:)`, `allkeys`, `allkeys(for:)`, `allvalues`, `value(forkey:)`, `objects(forkeys:notfoundmarker:)`, `object(forkey:)`, `subscript(_:)-52n56`, `subscript(_:)-1bt1b`, `keyenumerator()`, `objectenumerator()`, both `enumeratekeysandobjects`, `makeiterator()`, `underestimatedcount`, the three `keyssortedbyvalue`, both `keysofentries`, the three `write` pages, the sixteen `file...()` pages, `description`, `descriptioninstringsfileformat`, `description(withlocale:)`, `description(withlocale:indent:)` |
| [It] | https://developer.apple.com/documentation/foundation/nsdictionary/iterator and its member page `next()` |
| [NM] | https://developer.apple.com/documentation/foundation/nsmutabledictionary (overview: primitive methods, subscripting; lists of members and conformances) |
| [NMm] | the member pages under [NM] that `api-docs` lists for `NSMutableDictionary`: `init(capacity:)`, `init()`, `init(sharedkeyset:)`, `setobject(_:forkey:)`, `setvalue(_:forkey:)`, `addentries(from:)`, `setdictionary(_:)`, `removeobject(forkey:)`, `removeallobjects()`, `removeobjects(forkeys:)`, `init(coder:)`, `subscript(_:)`, `init(contentsofurl:)` |
| [NMo] | https://developer.apple.com/documentation/foundation/nsmutabledictionary/initwithcontentsofurl: (fetched 2026-12-13: the Objective-C page of the mutable class's own URL initializer; declaration and availability only, no text; [NM] lists it only in its Objective-C variant) |
| [OSS-ND] | https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/NSDictionary.swift (Apple's official OSS, fetched 2026-12-13: the Swift overlay's `_HasCustomAnyHashableRepresentation` conformance of `NSDictionary`) |
| [En] | https://developer.apple.com/documentation/foundation/nsenumerator (overview) and its pages `allobjects`, `nextobject()`, `makeiterator()`; https://developer.apple.com/documentation/foundation/nsfastenumerationiterator and its page `init(_:)` |
| [EO] | https://developer.apple.com/documentation/foundation/nsenumerationoptions and its pages `concurrent`, `reverse`, `init(rawvalue:)` |
| [SO] | https://developer.apple.com/documentation/foundation/nssortoptions and its pages `concurrent`, `stable`, `init(rawvalue:)` |
| [OST] | https://developer.apple.com/documentation/kernel/ostype (fetched 2026-12-13) |
| [FCC] | https://developer.apple.com/documentation/kernel/fourcharcode (fetched 2026-12-13) |
| [SwD] | https://developer.apple.com/documentation/swift/dictionary (section "Bridging Between Dictionary and NSDictionary") |
| [WFT] | https://developer.apple.com/documentation/swift/working-with-foundation-types (the table of bridged value types, casting with `as`) |
| [G-Di] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Collections/Articles/Dictionaries.html (archived "Collections Programming Topics", chapter "Dictionaries": fundamentals, mutable dictionaries, sorting, custom keys) |
| [G-Cp] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Collections/Articles/Copying.html (chapter "Copying Collections": shallow and deep copies, copying and mutability) |
| [G-En] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Collections/Articles/Enumerators.html (chapter "Enumeration": fast enumeration, block enumeration, enumerators) |

The guide [G-*] was last updated in 2010 and written for Objective-C; it names the methods by
their selectors (`initWithDictionary:copyItems:` is `init(dictionary:copyItems:)`,
`addEntriesFromDictionary:` is `addEntries(from:)`, `keysSortedByValueUsingComparator:` is
`keysSortedByValue(comparator:)`, `copyWithZone:` is `copy(with:)`). Its statements about
retain and release messages describe memory management and are not taken as behavior.

## Scope

### The declarations

150 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSDictionary"`:

- `NSDictionary`, kind `class` [ND]; 61 members: `init()`, `init(objects:forKeys:)`,
  `init(objects:forKeys:count:)`, `init(object:forKey:)`, `init(dictionary:)` (two: one taking
  `[AnyHashable : Any]`, one taking `NSDictionary`), `init(dictionary:copyItems:)`,
  `init(dictionaryLiteral:)`, `init(contentsOf:)`, `init(contentsOf:error:)`,
  `init(contentsOfURL:)`, `init(contentsOfURL:error:)`, `init(contentsOfFile:)`, `init(coder:)`;
  the class method `sharedKeySet(forKeys:)`; `count`, `isEqual(to:)`, `allKeys`,
  `allKeys(for:)`, `allValues`, `value(forKey:)`, `objects(forKeys:notFoundMarker:)`,
  `object(forKey:)`; two entries named `subscript(_:)` told apart by declaration (a key of
  type `any NSCopying` read-only, and a key of type `Any` read-only; the form with a setter that
  [NDm] also gives did not build, see "What the oracle's build refused");
  `keyEnumerator()`, `objectEnumerator()`, `enumerateKeysAndObjects(_:)`,
  `enumerateKeysAndObjects(options:using:)`, `makeIterator()`, `underestimatedCount`;
  `keysSortedByValue(using:)`, `keysSortedByValue(comparator:)`,
  `keysSortedByValue(options:usingComparator:)`, `keysOfEntries(passingTest:)`,
  `keysOfEntries(options:passingTest:)`; `write(to:)`, `write(to:atomically:)`,
  `write(toFile:atomically:)`; the sixteen file-attribute accessors `fileSize()`,
  `fileType()`, `fileCreationDate()`, `fileModificationDate()`, `filePosixPermissions()`,
  `fileOwnerAccountID()`, `fileOwnerAccountName()`, `fileGroupOwnerAccountID()`,
  `fileGroupOwnerAccountName()`, `fileExtensionHidden()`, `fileIsImmutable()`,
  `fileIsAppendOnly()`, `fileSystemFileNumber()`, `fileSystemNumber()`, `fileHFSTypeCode()`,
  `fileHFSCreatorCode()`; `description`, `descriptionInStringsFileFormat`,
  `description(withLocale:)`, `description(withLocale:indent:)`; `customMirror`, recorded as the
  requirement of `CustomReflectable` (no page of its own); and 14 conformances: `CVarArg`,
  `CustomDebugStringConvertible`, `CustomReflectable`, `CustomStringConvertible`, `Equatable`,
  `ExpressibleByDictionaryLiteral`, `Hashable`, `NSCoding`, `NSCopying`, `NSFastEnumeration`,
  `NSMutableCopying`, `NSObjectProtocol`, `NSSecureCoding`, `Sequence`. Two more entries come
  from Apple's official OSS [OSS-ND] and have no page: the conformance
  `_HasCustomAnyHashableRepresentation` and its requirement `_toCustomAnyHashable()`, which wraps
  in an `AnyHashable` the receiver force-cast to a Swift dictionary whose keys and values are
  `AnyHashable`.
- `NSDictionary.Iterator`, kind `class` [It]; `next()`; the conformance `IteratorProtocol`.
- `NSMutableDictionary`, kind `class` [NM]; 14 members: `init(capacity:)`, `init()`,
  `init(sharedKeySet:)`, `init(coder:)`, `init(contentsOfURL:)`, `init(contentsOf:)` [NMo], `setObject(_:forKey:)`,
  `setValue(_:forKey:)`, `addEntries(from:)`, `setDictionary(_:)`, `removeObject(forKey:)`,
  `removeAllObjects()`, `removeObjects(forKeys:)`, the overriding `subscript(_:)` with a key of
  type `Any` and a setter; and 15 conformances: the 14 of `NSDictionary` and `SendableMetatype`
  (the `Sendable` that [NM] lists did not build, see "What the oracle's build refused").
- `NSEnumerator`, kind `class` [En]; `allObjects`, `nextObject()`, `makeIterator()`; and 8
  conformances: `CVarArg`, `CustomDebugStringConvertible`, `CustomStringConvertible`,
  `Equatable`, `Hashable`, `NSFastEnumeration`, `NSObjectProtocol`, `Sequence`.
- `NSFastEnumerationIterator`, kind `struct` [En]; `init(_:)`; `next()`, recorded as the
  requirement of `IteratorProtocol` (no page of its own; the declaration
  `mutating func next() -> Any?` follows from the element type the iterator's use gives); the
  conformance `IteratorProtocol`.
- `NSEnumerationOptions` [EO] and `NSSortOptions` [SO], kind `struct`; each with its two
  constants (`concurrent`, `reverse`; `concurrent`, `stable`), `init(rawValue:)`, and 8
  conformances: `BitwiseCopyable`, `Equatable`, `ExpressibleByArrayLiteral`, `OptionSet`,
  `RawRepresentable`, `Sendable`, `SendableMetatype`, `SetAlgebra`.

Each entry names a compile probe under `compileProbe`, as the entries of the earlier areas do;
the probes themselves are the probe author's stage.

### Decisions taken from the pages

- Availability is as each page gives it. From iOS 2.0: the two classes and most members,
  `NSEnumerator` with `allObjects` and `nextObject()`, both option sets. From 4.0: the block
  members (`enumerateKeysAndObjects` both, `keysSortedByValue(comparator:)`,
  `keysSortedByValue(options:usingComparator:)`, both `keysOfEntries`). From 6.0:
  `sharedKeySet(forKeys:)`, `init(sharedKeySet:)`. From 8.0: the Swift-overlay members
  (`init(dictionaryLiteral:)`, `init(dictionary:)` taking `NSDictionary`, the subscripts with a
  key of type `Any`, `makeIterator()` of both classes, `underestimatedCount`,
  `NSDictionary.Iterator`, `NSFastEnumerationIterator`). From 11.0: `write(to:)`,
  `init(contentsOf:error:)`. The three `init(contentsOfURL:...)` entries carry `null`
  availability after the oracle's build (see "What the oracle's build refused").
- Deprecated as of iOS 27.3, later than the oracle's runtime, so not deprecated there:
  `init(contentsOf:)`, `init(contentsOfURL:)` of `NSDictionary`, `init(contentsOfFile:)`,
  `write(to:atomically:)`, `write(toFile:atomically:)`. The entries carry `deprecated: true` and
  `deprecatedAt` as the pages give them, as `Foundation/NSCoding` and `Foundation/Threading` do
  for the members deprecated in 27.3, except `init(contentsOfURL:)`, which the oracle's build
  refused and which now carries `null` availability and `deprecated: false`, as every refused
  initializer does. `init(contentsOfURL:)` of `NSMutableDictionary` is not marked deprecated on
  its page and its entry is not either.
- [NDm] has two pages for `init(contentsOfURL:)` of `NSDictionary` with the same signature, one
  declared `convenience`; one entry is kept, the `convenience` one. [NDm] also has two pages for
  the throwing initializer, `init(contentsOf:error:)` and `init(contentsOfURL:error:)`, with the
  same text; both are entries, and which of the spellings builds is item K2 (answered there:
  only `init(contentsOf:error:)`).
- `init(contentsOf:)` of `NSMutableDictionary` has no Swift page. [NMo] gives the mutable class
  its own Objective-C URL initializer, available from iOS 2.0 and not deprecated, and the oracle's
  build refused `NSMutableDictionary(contentsOfURL:)` as renamed to `init(contentsOf:)`, while
  `NSMutableDictionary(contentsOf:)` built with an optional result (`f8_mutable_contentsOf`). The
  entry takes the declaration `convenience init?(contentsOf url: URL)`, the form of the
  initializer of `NSDictionary`, the availability of [NMo], `deprecated: false`, the URL of
  [NMo], and the compile probe `compile_NSMutableDictionary_init_contentsOf`. Whether the
  compiler gives the mutable class an initializer of its own or the inherited one is not
  observable from source; what a probe tells apart is the class of the result (F8).
- [NDm] gives the subscript with a key of type `any NSCopying` two declarations, one read-only
  and one with a setter, on the page of the immutable class; both were entries as given, and
  what builds is item K1. The oracle's build refused the setter, and the entry with it is
  removed (see "What the oracle's build refused").
- The declarations are kept as the pages spell them: the `@objc(...)` name of
  `init(dictionary:)` taking `NSDictionary`, `@objc dynamic` and `@objc override dynamic` on the
  subscripts with a key of type `Any`, `@nonobjc` on `underestimatedCount`, `final` on the
  iterator class and its `next()`, the default arguments `= []` of the options parameters,
  `error: ()` on the throwing initializers.
- [ND] lists `Copyable`, `Escapable` and `NSFetchRequestResult` (Core Data) among the
  conformances of `NSDictionary`, and [En] lists `Copyable` and `Escapable` for `NSEnumerator`.
  None is an entry: the first two are what every type has, as in the earlier areas, and the
  third belongs to Core Data. [ND] lists no `Sendable` for `NSDictionary`; [NM] lists `Sendable`
  and `SendableMetatype` for `NSMutableDictionary`; the entries followed the pages, and the
  `Sendable` entry is removed after the oracle's build refused it (see "What the oracle's build
  refused").
- `NSEnumerationOptions`, `NSSortOptions`, `NSEnumerator` and `NSFastEnumerationIterator` are
  taken here because this is the first area whose members take or return them; the members of
  `Foundation/NSArray` that take or return them can rest on these entries.

### Not in this area

- The members of [NM] that the pages give for IOBluetooth's OBEX headers
  (`init(obexHeadersData:)`, `init(obexHeadersData:headersDataSize:)`, the twenty
  `add...Header` methods and `getHeaderBytes()`): they belong to IOBluetooth, a macOS framework.
- `NSArray`, `NSMutableArray`, `NSSet` and `NSNull` as classes: `NSArray` has entries of
  `Foundation/Bridge` and its own baseline area, `NSSet` and `NSNull` are `Foundation/NSSet`.
  Here they appear as the types of results (`allKeys` comes back as `[Any]`) and as values.
- `NSFastEnumeration`, `NSFastEnumerationState` and `countByEnumerating(with:objects:count:)`:
  entries of `Foundation/Bridge`; here fast enumeration is reached only through `for`-`in`,
  `makeIterator()` and `NSFastEnumerationIterator`.
- `NSMapTable`, `CFDictionary` and toll-free bridging [ND]: other types.
- `PropertyListSerialization`, `NSKeyedArchiver`, `NSKeyedUnarchiver`, `FileManager` and
  `FileAttributeKey`: used here as tools (to read a written file, to archive, to make a
  temporary file, to name the keys of the file-attribute accessors).
- Key-value coding beyond what `value(forKey:)` and `setValue(_:forKey:)` of these classes say
  (key paths, collection operators of other classes).

## Documented behavior

### Entries and keys

- D1. A dictionary holds entries, each an object for the key and an object for its value; no two
  keys of one dictionary are equal under `isEqual(_:)` [ND], [G-Di]. Keys must adopt
  `NSCopying` and implement `hash` and `isEqual:` [ND], [G-Di]; the dictionary is a hash table
  inside [G-Di].
- D2. Neither a key nor a value may be `nil`; `NSNull` stands for an absent value [ND],
  [NMm `setobject(_:forkey:)`].
- D3. `NSDictionary` is immutable after creation: entries cannot be added, removed or replaced,
  though a value that is itself mutable can still change [G-Di], [NDm
  `init(dictionary:copyitems:)`]. `NSMutableDictionary` adds the members that change entries
  [NM].
- D4. Every member that puts an entry into a dictionary, at creation or later, copies the key
  with `copy(with:)` and stores the copy; the value is stored by strong reference and not copied,
  unless `init(dictionary:copyItems:)` is given `true` [NDm `init(objects:forkeys:)`,
  `init(objects:forkeys:count:)`], [NMm `setobject(_:forkey:)`, `addentries(from:)`], [G-Di]. A
  key must not be changed after it has been copied in [G-Di].
- D5. The primitive members of the class cluster are `init(objects:forKeys:count:)`, `count`,
  `object(forKey:)` and `keyEnumerator()` for `NSDictionary`, and `setObject(_:forKey:)` and
  `removeObject(forKey:)` for `NSMutableDictionary`; every other member works through them
  [ND], [NM].

### Creating

- D6. `init()` makes an empty dictionary; for `NSMutableDictionary` it makes an empty mutable
  one [NDm], [NMm]. `init(capacity:)` makes an empty mutable dictionary whose argument is only a
  first size; the dictionary grows as needed [NMm].
- D7. `init(objects:forKeys:)` walks the two arrays together, adding one entry per position; it
  raises an invalid-argument exception when the arrays differ in length [NDm].
- D8. `init(objects:forKeys:count:)` takes C arrays and the number of elements to use, which may
  not exceed either array; it raises when a key or value is `nil` [NDm].
- D9. `init(object:forKey:)` makes a dictionary of one entry; it raises when either argument is
  `nil` [NDm].
- D10. `init(dictionary:)` makes a dictionary of the keys and values of the one given; the
  result may be another object than the receiver [NDm]. A dictionary of one class can be made
  from one of the other this way [G-Di].
- D11. `init(dictionary:copyItems:)` with `true` sends each value `copy(with:)` and stores the
  copy, so each value must adopt `NSCopying`; with `false` it stores the values themselves
  [NDm], [G-Cp]. The copy goes one level deep: with `true` the values become immutable copies
  and deeper levels keep their mutability; with `false` the mutability of the first level is
  untouched [NDm], [G-Cp]. Either way the new dictionary itself has the mutability of the class
  it was made as [G-Cp].
- D12. `init(dictionaryLiteral:)` takes key-value pairs, key first; it is what makes a Swift
  dictionary literal produce an `NSDictionary` [NDm], [ND].
- D13. `sharedKeySet(forKeys:)` makes a key set for dictionaries made later with
  `init(sharedKeySet:)`; duplicates in the array are ignored, and an empty array gives an empty
  key set [NDm]. `init(sharedKeySet:)` makes a mutable dictionary tuned for those keys; keys
  outside the set can still be stored; a key set not made by `sharedKeySet(forKeys:)` makes it
  raise [NMm].

### Looking up

- D14. `count` is the number of entries [NDm].
- D15. `object(forKey:)` answers the value of the key, or `nil` when no key is equal to it
  [NDm]. The subscript with a key of type `any NSCopying` behaves the same [NDm
  `subscript(_:)-52n56`]; the subscript with a key of type `Any` answers `nil` for a key the
  dictionary does not hold [NDm `subscript(_:)-1bt1b`].
- D16. `value(forKey:)` calls `object(forKey:)` unless the key starts with `@`; when it does, it
  drops the `@` and answers what the key-value coding of `NSObject` answers for the rest of the
  key [NDm].
- D17. `objects(forKeys:notFoundMarker:)` answers an array with one element per key, in the order
  of the keys: the key's value, or the marker where the dictionary has none [NDm].
- D18. `allKeys` and `allValues` are new arrays of all keys and of all values, empty for an empty
  dictionary; their order is not defined [NDm].
- D19. `allKeys(for:)` answers every key whose value is equal to the object under `isEqual(_:)`,
  or an empty array [NDm].

### Enumerating

- D20. `keyEnumerator()` and `objectEnumerator()` answer enumerators of the keys and of the
  values [NDm]. An enumerator answers the next object at each `nextObject()` and `nil` once the
  collection is exhausted, and cannot be reset [En], [G-En]. `allObjects` answers the objects not
  yet returned, in order, and leaves the enumerator exhausted [En]. The entries of a mutable
  dictionary must not be changed while an enumerator of it is in use; [NDm] says to take a
  snapshot through `allKeys` or `allValues` instead, and [En] says some enumerators may tolerate
  it without a promise.
- D21. `enumerateKeysAndObjects(_:)` and `enumerateKeysAndObjects(options:using:)` call the block
  with each key, its value, and a pointer to a stop flag; setting the flag to `true` stops the
  enumeration [NDm].
- D22. Fast enumeration (`for`-`in` in Objective-C) of a dictionary yields its keys, and raises
  when the dictionary is changed during it [G-En]. In Swift the class is a `Sequence` [ND];
  `makeIterator()` answers an `NSDictionary.Iterator`, whose `next()` answers the next pair as a
  tuple of key and value, and `nil` once all pairs are done [NDm], [It].
  `underestimatedCount` is at most the number of elements [NDm].
- D23. `NSEnumerator` is a `Sequence` whose `makeIterator()` answers an
  `NSFastEnumerationIterator`; `NSFastEnumerationIterator(_:)` takes any `NSFastEnumeration`
  [En].
- D24. `NSEnumerationOptions.concurrent` asks for concurrent block calls in an undefined order and
  may be ignored; `.reverse` is defined for arrays and index sets and undefined for dictionaries
  and sets, and with `.concurrent` [EO].

### Sorting and filtering

- D25. The three `keysSortedByValue` members answer the keys in the order their values would have
  if sorted: by the method a selector names, sent to one value with the other as argument and
  answering ascending, descending or same [NDm], [G-Di]; or by a comparator block, with sort
  options for the third member [NDm].
- D26. `NSSortOptions.stable` keeps items that compare the same in the order they had; without it
  their order may or may not be kept. `.concurrent` is a hint that may be ignored [SO].
- D27. The two `keysOfEntries` members answer the set of keys for whose entry the block answers
  `true`; the block also gets a stop flag [NDm].

### Changing a mutable dictionary

- D28. `setObject(_:forKey:)` stores the pair; when an equal key is already there, the new value
  takes the place of the old one [NMm]. It raises when the key or the value is `nil` [NMm].
- D29. `setValue(_:forKey:)` calls `setObject(_:forKey:)`, except that a `nil` value makes it call
  `removeObject(forKey:)` [NMm].
- D30. `addEntries(from:)` adds every entry of the other dictionary, keys copied and values kept;
  for a key both hold, the other dictionary's value replaces the receiver's [NMm], [G-Di].
- D31. `setDictionary(_:)` removes every entry and then adds every entry of the other dictionary
  [NMm].
- D32. `removeObject(forKey:)` removes the entry of the key and does nothing when there is none
  [NMm]. `removeAllObjects()` empties the dictionary [NMm]. `removeObjects(forKeys:)` removes the
  entry of each key and skips keys that are not there [NMm].
- D33. The subscript of `NSMutableDictionary` with a key of type `Any` reads like the inherited one
  and also sets [NMm].

### Comparing, copying

- D34. `isEqual(to:)` is `true` when both hold the same number of entries and, for each key, the
  two values are equal under `isEqual(_:)` [NDm].
- D35. `copy(with:)` of a collection makes a shallow copy whose surface level is immutable;
  deeper levels keep their mutability [G-Cp]. Archiving and unarchiving keeps the mutability of
  every level [G-Cp].

### Describing

- D36. `description` is the contents in property-list form, meant for reading while debugging and
  not for storage; when every key is a string the entries are listed in ascending key order, and
  otherwise the order is undefined [NDm].
- D37. `description(withLocale:)` and `description(withLocale:indent:)` take a locale or a
  dictionary of options, or `nil` for no formatting; the indent is four spaces per level. Each
  key and value is rendered as: a string as it is; else through its own
  `description(withLocale:indent:)`, else its `description(withLocale:)`, else its
  `description`. When every key responds to `compare:`, the entries are in ascending key order;
  otherwise the order is undefined [NDm]. For `description` with `NSNumber` keys the golden of
  `t3_number_keys` records the entries unsorted (see T3). The locale forms also disagree
  with the documented sorting rule for the keys in T11.
- D38. `descriptionInStringsFileFormat` is the contents in the format of a `.strings` file, in an
  undefined order, and fails when the dictionary cannot be written in that format [NDm].

### Files

- D39. The three `write` members write a property list of the contents. They first check, all the
  way down, that every object is a property-list object (string, data, date, number, array or
  dictionary): `write(to:)` throws when one is not, the other two answer `false` [NDm].
  `atomically` (`useAuxiliaryFile`) set to `true` writes to another place first and renames it;
  `write(to:atomically:)` ignores it for a URL that cannot be written atomically [NDm].
- D40. The `init(contentsOf...)` and `init(contentsOfFile:)` members read a property list whose
  root is a dictionary and hold only property-list objects; the deprecated ones answer `nil` and
  the throwing ones throw when the file cannot be read or does not hold such a dictionary; the
  objects inside are immutable even when the dictionary is mutable [NDm]. The F8 and F8a
  goldens disagree for the nested containers in the XML file they read.
- D41. Each file-attribute accessor answers the value under one key of a file-attribute
  dictionary, or, when the key is missing, `0` (`fileSize()`, `filePosixPermissions()`,
  `fileSystemFileNumber()`, `fileSystemNumber()`, `fileHFSTypeCode()`, `fileHFSCreatorCode()`),
  `nil` (`fileType()`, `fileCreationDate()`, `fileModificationDate()`, `fileOwnerAccountID()`,
  `fileOwnerAccountName()`, `fileGroupOwnerAccountID()`, `fileGroupOwnerAccountName()`) or
  `false` (`fileExtensionHidden()`, `fileIsImmutable()`, `fileIsAppendOnly()`) [NDm]. The type
  of the two HFS accessors, `OSType`, is another name of `FourCharCode` [OST], an unsigned
  integer of the C type `unsigned int` [FCC], which Swift calls `UInt32`. Both pages list
  macOS alone, so the two `api-docs` entries state no iOS availability; that iOS source can
  name the types is what their compile probes (`compile_NSDictionary_typealias_*`) ask.

### Bridging

- D42. Swift's `Dictionary` and `NSDictionary` convert into each other with `as` when keys and
  values are classes, `@objc` protocols or types that bridge to Foundation types [SwD], [WFT].
  Converting to `NSDictionary` takes constant time, and elements of non-class types are bridged
  when first reached [SwD]. Converting from `NSDictionary` first takes `copy(with:)` of it (an
  immutable dictionary usually answers itself), so later changes to a mutable source do not
  reach the Swift value [SwD].

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- **Record Swift values only.** `Bool`, `Int`, `String`, `Double`, and arrays and string-keyed
  dictionaries of them. Never hand an `NSDictionary`, an `NSString`, an `NSNumber`, an
  `NSArray`, an `AnyHashable` or a value of type `Any` to the recorder
  (`nashi-probe-author.md` R58). A key or value is recorded by converting it in the probe:
  `as? String` for a string, `(x as? NSNumber)?.intValue` or `.doubleValue` for a number,
  `is NSNull` as a `Bool`; an absent value as `nil` through an optional, or, where an item asks, as
  a `Bool` "is nil" first.
- **Order.** The order of keys, values and enumeration is undefined (D18, D36). Wherever an item
  does not ask about order, a probe sorts what it records (strings by `<`, numbers by value).
  The items that ask about order (A2, A3) record it as it comes; an order that varies between
  the oracle's runs is quarantined there and not elsewhere (PROMPT.md §7.2). Correspondence
  between two orders (A1) is recorded as a `Bool` computed in the probe, not as the orders.
- **Dictionaries made for order items.** Only dictionaries made with `init(objects:forKeys:)` or
  `setObject(_:forKey:)` from `NSString` or `NSNumber` keys are used where order is recorded,
  never one bridged from a Swift `Dictionary`, whose order follows Swift's per-process hashing
  (B-group items say which dictionaries are bridged).
- **Hash values** are recorded as equalities between two hashes, never as numbers.
- **Identity** is observed with `===` on two `AnyObject`s that are both alive at that point; every
  object whose identity matters is kept in a constant to the end of the probe
  (`nashi-probe-author.md` R67).
- **The probe's own classes.** A key class of the probe is a `final class` inheriting from
  `NSObject` and adopting `NSCopying`, with `isEqual(_:)` and `hash` overridden to compare and
  hash one stored integer, and a counter of `copy(with:)` calls kept in the instance (or in a box
  object the probe holds), never in a global; its `copy(with:)` answers a new instance or `self`
  as the item says. A value class of the probe adopts `NSCopying` the same way when an item
  copies values. No probe records the name of such a class.
- **Class and mutability** of a result are recorded only through `isKind(of:)` or `is` with a
  public class the probe names (`NSMutableDictionary`, `NSMutableString`, `NSMutableArray`,
  `NSNumber`, `NSString`, `NSNull`), never through `type(of:)` or a class name, which give
  private class names.
- **Booleans and numbers stored as values.** `true` placed where the API takes `Any` becomes an
  `NSNumber`; an item that cares records both `intValue` and whether `as? Bool` succeeds.
- **Text** that the dictionary produces (descriptions) is recorded as the string, and also as the
  array of its UTF-16 code units where an item involves anything outside ASCII. Text outside
  ASCII is written in the probe with `\u{...}` escapes.
- **Locales** are passed explicitly (`Locale(identifier: "en_US_POSIX")`, `"de_DE"`, or
  `nil`); nothing depends on the user's locale or time zone (`nashi-probe-author.md` R20).
- **Files.** A probe that writes takes its place from `FileManager.default.temporaryDirectory`
  with one file name per probe made from its id, removes the file before and after, and records
  neither the path nor anything derived from it. A file's first bytes are recorded as a string
  decoded from at most the first eight bytes; the full contents are never recorded.
- **Errors** are recorded as `domain` and `code` of `error as NSError`, never their text; whether
  a call threw is recorded as a `Bool` under its own key before anything that depends on it.
- **Dates** are recorded as `timeIntervalSinceReferenceDate`.
- **Blocks.** The number of calls of a block is counted in a local variable; with `.concurrent`
  the probe guards its collection with an `NSLock` and records only counts and sorted contents,
  never the thread or the order (`nashi-probe-author.md` R67).
- **May end the process.** Items so marked can raise an Objective-C exception, which Swift cannot
  catch, or trap. Each such call is alone in its probe, made after every other value of its case
  has been recorded, and handled by `nashi-probe-author.md` R64 if it ends the process. The calls
  that the pages say raise are not made at all (see "Not probed").
- **Building on Linux.** A baseline probe is built on Linux against the toolchain's Foundation.
  Members that module may lack or spell differently (the `NSCopying` subscripts, `#selector`
  with `keysSortedByValue(using:)`, the file-attribute accessors, the deprecated members) are
  found with `harness/build-request`, not from this memo.
- An item is a group for reference, not one behavior. Each case an item lists (one input, one
  member on one kind of receiver) is a behavior with an answer of its own; PROMPT.md §7.1 and
  `nashi-probe-author.md` R19 apply to the case, not to the item.

## What the oracle's build refused

The oracle's first build of this area (PROMPT.md §7.2 step 1) refused these spellings. Each is a
fact of the compiler, not of the pages, and the compiler decides what source can use
(PROMPT.md §7.5).

- `init(contentsOfURL:)` of `NSDictionary` and of `NSMutableDictionary`, and
  `init(contentsOfURL:error:)` of `NSDictionary`: each is refused as obsoleted in Swift 3 and
  renamed to `init(contentsOf:)` or `init(contentsOf:error:)`, which have entries of their own.
  They are unavailable, not deprecated. The three entries carry `null` availability for every
  platform, `"deprecated": false`, and no compile probe, the form `Foundation/NSNumber` and
  `Foundation/NSCoding` use for the initializers renamed in Swift 3; no probe calls them.
- An assignment through the subscript with a key of type `any NSCopying` on a receiver whose
  static type is `NSDictionary`: refused, the subscript being get-only there. The entry with the
  setter is removed; the read-only entry stays, and the subscript of `NSMutableDictionary` keeps
  its setter (K1).
- `NSMutableDictionary` where `Sendable` is required: refused, the conformance of `NSDictionary`
  to `Sendable` being unavailable and `NSMutableDictionary` inheriting it. The entry is removed
  and no probe requires the conformance; `SendableMetatype` keeps its entry and compile probe.

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Which of these build: reading `d[k]` on an `NSDictionary` where `k` is declared
  `any NSCopying` (`"a" as NSString as NSCopying`); assigning `m[k] = v` on an
  `NSMutableDictionary` with the same `k`; assigning `d[k] = v` on an `NSDictionary` (the setter
  of the second declaration on [NDm]); reading `d["a"]` with a string literal without an
  ambiguity between the subscripts. A statement that builds and would change an immutable
  dictionary is compiled and never run.
  Answer to the assignment on an `NSDictionary`: it does not build (the oracle's build, see
  "What the oracle's build refused"); the other three forms are the `k1_` probes.
- K2. Whether `NSDictionary(contentsOf:error:)` and `NSDictionary(contentsOfURL:error:)` build
  (both names have pages), and whether `NSDictionary(contentsOfURL:)` and
  `NSMutableDictionary(contentsOfURL:)` build.
  Answer from the oracle's build: only `NSDictionary(contentsOf:error:)` builds
  (`k2_contentsOf_error_builds`); the three spellings with `contentsOfURL` are refused as renamed
  in Swift 3 (see "What the oracle's build refused").
- K3. Whether `let d: NSDictionary = ["a": 1]` and `let m: NSMutableDictionary = ["a": 1]` build,
  and whether `m` then is an `NSMutableDictionary` at run time (`isKind(of:)`, a `Bool`).
- K4. Whether `for (k, v) in d` builds on an `NSDictionary` (the element as a labeled tuple
  `(key: Any, value: Any)`), and whether `for x in d.keyEnumerator()` builds with `x` of type
  `Any`.
- K5. Whether `NSEnumerator()` builds (no page lists an initializer; `NSObject` gives `init()`).
  Answer: it builds (`k5_nsenumerator_init`).
- K6. Whether the five members deprecated in 27.3 build against the oracle's SDK without error.
  Answer: `init(contentsOfURL:)` does not build (renamed in Swift 3, see "What the oracle's build
  refused"); the other four are the `k6_` probes.
- K7. Whether `NSEnumerationOptions.concurrent.rawValue` and `NSSortOptions.stable.rawValue` are
  accepted as `UInt`.

### C: creating

- C1. `init(objects:forKeys:)` with the keys `["a", "b", "a"]` and the values `[1, 2, 3]`: the
  count, and the value of `"a"` (`1`, the first, or `3`, the last).
- C2. `init(objects:forKeys:)` with keys `NSNumber(value: 1)` and `NSNumber(value: 1.0)` and
  values `"x"`, `"y"`: the count, the value of `NSNumber(value: 1)`, and whether the one key left
  is `===` to the first key object or to the second (the keys are kept in constants).
- C3. A dictionary literal typed `NSDictionary` with a repeated key (`["a": 1, "a": 2]`): the
  count and the value of `"a"`. May end the process.
- C4. `init(objects:forKeys:count:)` with count `0` and `nil` for both pointers (count `0`), and
  with arrays of three elements and count `2` (the count and which keys are present, sorted).
- C5. `NSDictionary(dictionary:)` and `NSMutableDictionary(dictionary:)` made from an
  `NSMutableDictionary` of two entries: whether each result `isKind(of:
  NSMutableDictionary.self)`; whether each is `===` to the source; the count of each after the
  source gets a third entry.
- C6. `init(dictionary:copyItems: true)` and `false` with values of the probe's own copyable
  class: the number of `copy(with:)` calls per value, and whether the stored value is `===` to
  the original.
- C7. `init(dictionary:copyItems:)` where one value is an `NSMutableString` and one is an
  `NSMutableDictionary` holding an `NSMutableDictionary`: with `true` and with `false`, whether
  the first-level values and the value inside the inner dictionary are
  `isKind(of: NSMutableString.self)` / `isKind(of: NSMutableDictionary.self)`, and the content
  read through the new dictionary after the original string is appended to (unchanged or
  changed).
- C8. `NSDictionary()` and `NSMutableDictionary()`: count `0`; whether two `NSDictionary()` are
  `===` to each other (both kept alive).
- C9. `NSMutableDictionary(capacity:)` with `0` and with `1000`: count; then 100 entries added:
  count. With `-1`: may end the process. Answer from the oracle's first run for `-1`: the call
  ends the process (see "Ended the process").
- C10. `init(object:forKey:)` with `"v"` and `"k"`: count, the value; whether the result
  `isKind(of: NSMutableDictionary.self)` when made as `NSMutableDictionary(object:forKey:)`.
- C11. `sharedKeySet(forKeys:)` with `["a", "b", "a"]` and with `[]`: an
  `NSMutableDictionary(sharedKeySet:)` made from each has count `0`; after setting `"a"`, `"b"`
  and `"z"` (outside the set) to values, the count and each value; whether such a dictionary
  `isEqual(_:)` an ordinary `NSMutableDictionary` of the same entries; whether its `copy()`
  holds the same entries.

### L: looking up and the equality of keys

- L1. A dictionary with the key `NSNumber(value: 1)` (value `"int"`): `object(forKey:)` with
  `NSNumber(value: 1.0)`, `NSNumber(value: true)`, `NSNumber(value: Int8(1))`, the Swift values
  `1`, `1.0`, `true`, and the string `"1"`: for each, found (`Bool`) and the value.
- L2. A dictionary with the key `"\u{E9}"` (precomposed) made with `setObject(_:forKey:)` from
  an `NSString`: `object(forKey:)` with `"e\u{301}"` (decomposed) passed as an `NSString` and as
  a Swift `String`: found or not. The same with the dictionary bridged from the Swift literal
  `["\u{E9}": 1]`.
- L3. `object(forKey:)` with a key of another class that equals nothing in the dictionary
  (`NSDate(timeIntervalSinceReferenceDate: 0)`, an `NSArray`): `nil`, and whether the call
  returns (it may end the process if the dictionary compares keys of unrelated classes in a way
  that raises).
- L4. `value(forKey:)` on a dictionary of three string keys `"a"`, `"b"`, `"count"`: with `"a"`,
  with `"count"`, with `"@count"`, with `"@allKeys"` (the result's count), with `""`, with
  `"@"` alone. For each: `nil` or not, and the value as an integer or string where it is one.
  The cases `"@count"`, `"@allKeys"` and `"@"` may end the process. Answer from the oracle's
  first run for `"@"` alone: the call ends the process (see "Ended the process"); the other
  cases are the `l4_` probes.
- L5. `objects(forKeys:notFoundMarker:)` with `[]` (empty result), with `["a", "x", "a"]` on
  `{"a": 1}` with the marker an object of its own identity (a new `NSObject`, not a singleton such
  as `NSNull`, so that the caller's object and a new one differ): the three elements, `is NSNull`
  for each, and whether the marker element is `===` to the marker passed.
- L6. `allKeys(for:)` on `{"a": 1, "b": 1, "c": 2}` with `1` (sorted keys), with
  `NSNumber(value: 1.0)`, with `true`, with `3` (empty).
- L7. The subscript with a key of type `Any` given a key that is not an object type (a Swift
  struct of the probe that is not `Hashable`): `nil`, or the call ends the process. May end the
  process.
- L8. `object(forKey:)` and the subscript on an empty dictionary: `nil`.

### Y: keys

- Y1. With a key of the probe's own class whose `copy(with:)` answers a new instance: the number
  of `copy(with:)` calls made by `setObject(_:forKey:)`, the `Any` subscript setter,
  `init(objects:forKeys:)`, `init(object:forKey:)`, `init(dictionary:)` from a dictionary
  holding the key, `addEntries(from:)`, `NSDictionary(dictionaryLiteral:)` (through a literal),
  `copy()` and `mutableCopy()` of a dictionary holding the key (each a separate case, an
  integer); and whether the element of `allKeys` is `===` to the key passed.
- Y2. With a key class whose `copy(with:)` answers `self`: set the value for `k1`, then for `k2`
  (equal to `k1`, a distinct object): count `1`, the value (the second), and whether the one key
  in `allKeys` is `===` to `k1` or to `k2`.
- Y3. A key that is an `NSMutableString` `"ab"` used with `setObject(_:forKey:)`, then appended
  to (`"abc"`): `object(forKey: "ab")` found, `object(forKey: "abc")` found, the string of the
  one key in `allKeys`, and whether that key `isKind(of: NSMutableString.self)`.
- Y4. Keys of mixed classes in one dictionary (`"1"`, `NSNumber(value: 1)`,
  `NSDate(timeIntervalSinceReferenceDate: 0)`): the count, and each value read back.

### V: values

- V1. A value that is an `NSMutableString` stored with `setObject(_:forKey:)`, then appended to:
  the string read back through `object(forKey:)`, and whether the value read back is `===` to
  the object stored.
- V2. `NSNull()` as a value: count, and `is NSNull` of the value read back; `allKeys(for:
  NSNull())`.
- V3. `Optional<Int>.none` passed as the value of `setObject(_:forKey:)` (as `Any`), and the
  Swift dictionary `["a": nil] as [String: Int?]` bridged: whether the value read back
  `is NSNull`.
- V4. The same object stored under two keys: whether both values read back are `===` to it and to
  each other.

### A: keys, values and their order

- A1. On a dictionary of five entries made with `init(objects:forKeys:)` from `NSString` keys:
  whether `object(forKey: allKeys[i])` `isEqual(_:)` `allValues[i]` for every `i`; whether the
  order of `keyEnumerator()`, of `NSFastEnumerationIterator(d)`, of `for (k, _) in d`, of the keys
  given to `enumerateKeysAndObjects(_:)`, and of `allKeys` all agree; whether `objectEnumerator()`
  agrees with `allValues`. Each a `Bool`.
- A2. The order of `allKeys` for a dictionary made with `init(objects:forKeys:)` from the
  `NSNumber` keys `0` through `7` in ascending order, and for one made from the `NSString` keys
  `"a"` through `"h"`; and whether making the same dictionary from the keys in descending order
  gives the same order (a `Bool`).
- A3. On a `NSMutableDictionary` of the `NSString` keys `"a"` through `"e"` set in order: the order
  of `allKeys`; after removing `"b"` and setting it again: the order again.
- A4. `allKeys` and `allValues` of an empty dictionary: empty arrays.

### E: enumerating

- E1. `enumerateKeysAndObjects(_:)` on five entries where the block sets the stop flag on its first
  call, and where it sets it on its third call: the number of calls.
- E2. `enumerateKeysAndObjects(options: .reverse, using:)`: the number of calls and whether the keys
  come in exactly the reverse of the order of `options: []` on the same dictionary (a `Bool`).
- E3. `enumerateKeysAndObjects(options: .concurrent, using:)` on 50 entries: the number of calls and
  the sorted keys seen. And with the stop flag set on the first call: whether the number of calls
  is less than 50 (a `Bool`).
- E4. `enumerateKeysAndObjects(options: NSEnumerationOptions(rawValue: 1 << 20), using:)` (a bit no
  constant names): the number of calls.
- E5. `keyEnumerator()` on three entries: three `nextObject()` answers that are not `nil` (the
  sorted keys), then `nil`, then `nil` again. A new enumerator: one `nextObject()`, then
  `allObjects` (its count), then `nextObject()` (`nil`), then `allObjects` again (count `0`).
- E6. `objectEnumerator()`: the same readings as E5 for values.
- E7. An enumerator of an `NSMutableDictionary` taken, then an entry added, then `nextObject()`
  called until `nil`: the number of objects returned. May end the process.
- E8. `makeIterator()`: on three entries, three tuples (the sorted keys as strings, each with its
  value as an integer), then `nil`, then `nil` again. On an empty dictionary: `nil` at once.
- E9. `underestimatedCount` of an empty dictionary and of three entries (each an integer).
- E10. `NSFastEnumerationIterator(d)`: the elements are the keys (sorted strings), or something
  else. `NSFastEnumerationIterator(d.objectEnumerator())`: the values (sorted). `for x in
  d.keyEnumerator()`: the keys (sorted).
- E11. The `Sequence` methods reached through the conformance: `d.map { $0.key as! String }`
  sorted, and `d.count` versus `Array(d).count`.
- E12. An `NSDictionary.Iterator` taken from an `NSMutableDictionary`, then an entry added, then
  `next()` called until `nil`: the number of pairs. May end the process.

### S: sorting and filtering

- S1. `keysSortedByValue(comparator:)` on `{"a": 3, "b": 1, "c": 2}` comparing `intValue`
  ascending: the keys in order. On an empty dictionary: `[]`.
- S2. `keysSortedByValue(options: .stable, usingComparator:)` on eight entries whose values are
  two distinct numbers four times each: whether, within each group of equal values, the keys come
  in the order that `allKeys` has (a `Bool`); the same with `options: []`.
- S3. In S1, whether every argument the comparator receives is one of the values (and never a
  key) (a `Bool`).
- S4. `keysSortedByValue(using: #selector(NSNumber.compare(_:)))` on NSNumber values and
  `#selector(NSString.compare(_:))` on string values: the keys in order. The goldens of
  `s4_selector_numbers` and `s4_selector_strings` both record `["b", "c", "a"]`. The golden
  of `s4_selector_numbers_responds` records that `NSNumber` responds to `compare:`.
- S5. `keysSortedByValue(options: .concurrent, usingComparator:)` on 50 entries with distinct
  values: the keys in order.
- S6. `keysOfEntries(passingTest:)` on `{"a": 1, "b": 2, "c": 3, "d": 4}` keeping even values: the
  sorted keys. With a block that sets the stop flag and answers `true` on its first call: the
  number of keys in the result and the number of calls; with a block that sets the flag and
  answers `false` on its first call: the same two numbers.
- S7. `keysOfEntries(options: .concurrent, passingTest:)` on 50 entries keeping even values: the
  sorted keys.

### M: changing a mutable dictionary

- M1. `setObject(_:forKey:)` for a new key and then for the same key with another value: the count
  after each and the value after the second.
- M2. `setValue(_:forKey:)` with a value for a new key, with `nil` for a key that is there, and
  with `nil` for a key that is not: the count after each. With the key `"@x"`: whether the
  value is then found under `"@x"` with `object(forKey:)`, and the count.
- M3. `addEntries(from:)` on `{"a": 1, "b": 2}` with `{"b": 20, "c": 30}`: the sorted keys and each
  value. With an empty dictionary: unchanged.
- M4. `setDictionary(_:)` on `{"a": 1}` with `{"b": 2}`: the sorted keys; with `[:]`: count `0`;
  with the receiver's own contents (`m.setDictionary(m as! [AnyHashable: Any])`): the count and
  values.
- M5. `removeObject(forKey:)` of a key that is there and of one that is not: the count after each.
  `removeObjects(forKeys:)` with `["a", "x", "a"]` on `{"a": 1, "b": 2}`: the sorted keys left;
  with `[]`: unchanged.
- M6. `removeAllObjects()` on three entries and on an empty dictionary: count `0`.
- M7. The `Any` subscript of `NSMutableDictionary`: set a value (count, value), set `nil` on that
  key (count; whether the key is gone), set `nil` on a key that is not there (count), set
  `NSNull()` (count; `is NSNull`).
- M8. An immutable `NSDictionary()`, one made with `init(objects:forKeys:)`, and one bridged from a
  Swift dictionary, each converted with `as AnyObject as? NSMutableDictionary`: whether the cast
  succeeds (three `Bool`s). No change is made through a successful cast.
- M9. Each of `removeObject(forKey:)` and `setObject(_:forKey:)` on a dictionary made with
  `init(sharedKeySet:)`, for a key in the set and one outside it: the count after each.

### Q: equality, hash, copying

- Q1. `isEqual(to:)` of `{"a": NSNumber(value: 1)}` with the Swift dictionaries `["a": 1]`,
  `["a": 1.0]`, `["a": true]`, `["a": "1"]`, `["a": 1, "b": 2]`, `[:]`; and of an empty dictionary
  with `[:]`. Each a `Bool`.
- Q2. `isEqual(_:)` (and `==`) of an `NSDictionary` with an `NSMutableDictionary` of the same
  entries, with an `NSArray`, with `nil`, with itself; and of two dictionaries whose values are
  equal `NSArray`s of different objects. Each a `Bool`.
- Q3. Hashes: whether `hash` of two equal dictionaries (one immutable, one mutable) is equal;
  whether `hash` of `{"a": 1}` equals `hash` of `{"b": 2}` (same count, different entries); whether
  `hash` of `[:]` equals that of `{"a": 1}`; whether `hash` changes when a mutable dictionary gets
  a second entry. Each a `Bool`.
- Q4. `copy()` of an `NSDictionary` made with `init(objects:forKeys:)`: whether it is `===` to the
  original. `copy()` of an `NSMutableDictionary`: whether it is `===`, whether it `isKind(of:
  NSMutableDictionary.self)`, its count after the original gets another entry, and whether its
  values are `===` to those of the original.
- Q5. `mutableCopy()` of an `NSDictionary` and of an `NSMutableDictionary`: whether it is `===`,
  whether it `isKind(of: NSMutableDictionary.self)`, the original's count after the copy gets
  another entry.
- Q6. `copy()` of a dictionary bridged from a Swift dictionary: whether `===`; and its count.

### B: bridging

- B1. `["a": 1, "b": 2] as NSDictionary` (from `[String: Int]`): the count; whether the value of
  `"a"` `is NSNumber` and its `intValue`; whether each element of `allKeys` `is NSString`.
- B2. An `NSDictionary` of `NSString` keys and `NSNumber` integer values cast with `as? [String:
  Int]` (succeeds; the sorted pairs), `as? [String: String]` (`nil` or not), `as? [String: Any]`
  (the count), `as? [Int: Int]` (`nil` or not), `as! [NSString: NSNumber]` (the count).
- B3. An `NSDictionary` whose one value is `NSNumber(value: 1.5)` cast `as? [String: Int]` and `as?
  [String: Double]`; one whose value is `NSNumber(value: true)` cast `as? [String: Bool]` and `as?
  [String: Int]`: `nil` or not, and the value where not.
- B4. An `NSMutableDictionary` cast `as! [String: Int]`, then the mutable dictionary changed (a
  value replaced, an entry added): the Swift dictionary's count and the replaced key's value
  (unchanged by D42, or changed).
- B5. `[String: Int]` bridged to `NSDictionary` and back with `as! [String: Int]`: equal to the
  original (`==`, a `Bool`).
- B6. `[AnyHashable: Any]` with the keys `1` and `"1"` bridged: the count; `object(forKey:
  NSNumber(value: 1))` and `object(forKey: "1")`.
- B7. An `NSDictionary` made with the key `NSNumber(value: 1)` cast `as! [AnyHashable: Any]`:
  lookups with `AnyHashable(1)`, `AnyHashable(1.0)`, `AnyHashable(true)`, `AnyHashable(Int8(1))`:
  found or not for each.
- B8. A Swift dictionary `[String: P]` where `P` is a struct of the probe (not a class, not
  bridged) cast `as NSDictionary`: the count; whether `object(forKey: "a") as? P` gives the
  struct back and its stored integer; whether `allValues[0] as? P` does too.
- B9. A Swift dictionary bridged to `NSDictionary` and an `NSDictionary` of the same entries made
  with `init(objects:forKeys:)`: `isEqual(_:)` in both directions; whether their hashes are
  equal. Each a `Bool`.
- B10. `NSDictionary(dictionary:)` given a Swift `[String: Int]` and the overload given an
  `NSDictionary`: the counts, and `isEqual(_:)` with the source.
- B11. `_toCustomAnyHashable()` [OSS-ND], reached through `AnyHashable`: for `d` an `NSDictionary`
  of `{"a": 1}`, whether `AnyHashable(d) == AnyHashable(["a": 1] as [AnyHashable: AnyHashable])`,
  whether `AnyHashable(d).base is [AnyHashable: AnyHashable]` and whether it `is NSDictionary`
  (three `Bool`s); for two `NSDictionary`s of equal entries made apart, whether their
  `AnyHashable`s are equal and their `hashValue`s equal; and for an `NSMutableDictionary` of
  `{"a": 1}` put in a Swift `Set<AnyHashable>` and then changed by `setObject(_:forKey:)` of `2`
  under `"a"`, whether the set still `contains` `AnyHashable(["a": 1] as [AnyHashable:
  AnyHashable])` (the wrapped value being a copy taken when the `AnyHashable` was made, per
  [OSS-ND] and D42). The probe names `_toCustomAnyHashable` in a comment so that
  `tools/api-coverage` can count it; it does not call the underscored member.

### T: text

- T1. `description` of `{"b": 2, "a": 1}` (string keys, number values), of an empty dictionary,
  and of a dictionary of one entry whose value is an `NSDictionary` of one entry and another whose
  value is an `NSArray` of two numbers: each exact string.
- T2. `description` of single-entry dictionaries whose value is each of: `"hello world"`, `""`,
  `"a-b"`, `"a_b"`, `"a.b"`, `"1"`, `"\u{E9}"`, `"a\"b"`, `"a\nb"`, `NSNumber(value: 1.5)`,
  `NSNumber(value: true)`, `NSNumber(value: -0.0)`, `NSNull()`: each exact string (as code units
  where the item involves non-ASCII text); and the same with each of those strings as the key.
- T3. `description` of `{3: "c", 1: "a", 2: "b"}` with `NSNumber` keys: the exact string (whether
  the entries are sorted is part of it).
  Answer from the golden of `t3_number_keys` (keys 3, 1, 2 made in that order, values `v3`,
  `v1`, `v2`): the entries come out in the order 3, 1, 2, not sorted.
- T4. `description(withLocale: nil, indent:)` with `0`, `1` and `2` on `{"a": {"b": 1}}`: each exact
  string. With `-1`: the string, or the call ends the process. May end the process.
- T5. `description(withLocale:)` of `{"a": NSNumber(value: 1.5)}` with `nil`,
  `Locale(identifier: "en_US_POSIX")` and `Locale(identifier: "de_DE")` (and the same with an
  `NSLocale`): each exact string.
- T6. `descriptionInStringsFileFormat` of `{"b": "y", "a": "x"}`, of an empty dictionary, of a
  dictionary whose value contains a quote and a newline: each exact string. Of
  `{"a": NSNumber(value: 1)}`: the string, or the call ends the process. May end the process.
- T7. Whether `debugDescription` and `String(describing:)` each equal `description` for `{"a": 1}`
  (two `Bool`s).
- T8. `customMirror` of `{"a": 1, "b": 2}`: the number of children, the `displayStyle` (by case
  name, through a `switch`, or `"nil"`), whether every child label is `nil`; and of an empty
  dictionary: the number of children.
- T9. `description` of a dictionary whose keys are `"a"` and `NSNumber(value: 1)` (mixed classes,
  so `compare:` between them may raise): the string, or the call ends the process. May end the
  process.
- T10. `description` of a dictionary bridged from `["b": 2, "a": 1]`: the exact string (whether it
  equals T1's).
- T11. `description(withLocale:)` with `nil` and with `Locale(identifier: "en_US_POSIX")`, and
  `description(withLocale: nil, indent: 0)` and `indent: 1`, of the dictionary of
  `t3_number_keys` (the `NSNumber` keys 3, 1, 2 inserted in that order, the values `"v3"`,
  `"v1"`, `"v2"`): each exact string.
  The goldens of `t11_locale_nil`, `t11_locale_posix`, `t11_indent_0` and `t11_indent_1`
  record 3, 1, 2 in that order. The golden of `t11_numeric_order` for the keys 10, 9, 100
  records 9, 10, 100. The outputs alone do not establish numeric sorting for either locale
  form.

### F: files

- F1. `write(to:)` of a dictionary holding a string, an integer, a double, `true`, `Data([1, 2])`,
  `Date(timeIntervalSinceReferenceDate: 0)`, an array of two numbers and a nested dictionary,
  then `NSDictionary(contentsOf:error:)` of the same file: whether the write threw, whether the
  read is `isEqual(_:)` the original, and for the read-back `true` whether it `as? Bool`
  succeeds and its `intValue`.
- F2. The first bytes of the file F1 writes (up to eight, as a string).
- F3. `write(to:)` of a dictionary holding a value of the probe's own `NSObject` subclass: whether
  it threw, the error's domain and code, and whether a file exists afterwards.
- F4. `write(to:)` of a dictionary with an `NSNumber` key: whether it threw, the domain and code.
- F5. `write(to:atomically:)` with `true` and with `false`, and `write(toFile:atomically:)` with
  each, of a dictionary of property-list objects (the `Bool` answered, and whether
  `NSDictionary(contentsOf:)` reads back an equal dictionary) and of one holding the probe's own
  object (the `Bool` answered).
- F6. `NSDictionary(contentsOf:)` and `NSDictionary(contentsOfFile:)` of a path where no file is,
  of a file holding a property list whose root is an array, and of a file holding the ASCII bytes
  `"hello"`: `nil` or not for each. `NSMutableDictionary(contentsOf:)` and
  `NSMutableDictionary(contentsOfFile:)` of a path where no file is: `nil` or not
  (`f6_mutable_*`).
- F7. `NSDictionary(contentsOf:error:)` of the same three: whether it threw, and the domain and
  code.
- F8. `NSMutableDictionary(contentsOf:)` of the file F1 wrote: whether the result `isKind(of:
  NSMutableDictionary.self)`, and whether the nested dictionary inside it does.
  Answer from the golden of `f8_mutable_contentsOf`: the read succeeds, the result is an
  `NSMutableDictionary`, and so is the nested dictionary, against D40.
- F8a. `NSDictionary(contentsOf:)`, `NSDictionary(contentsOfFile:)` and
  `NSDictionary(contentsOf:error:)` of the file F1 writes: for each, whether the result
  `isKind(of: NSMutableDictionary.self)`, and whether the nested dictionary under `"dict"` and
  the array under `"array"` are mutable (`isKind(of: NSMutableDictionary.self)`,
  `isKind(of: NSMutableArray.self)`). The same checks apply to
  `NSMutableDictionary(contentsOfFile:)`. The goldens of `f8a_contentsOf`, `f8a_contentsOfFile`, `f8a_contentsOf_error` and
  `f8a_mutable_contentsOfFile` each record a successful read, a mutable root, a mutable
  nested dictionary and a mutable nested array for this XML file.
- F8b. After `NSMutableDictionary(contentsOf:)` of the same file, `setObject(_:forKey:)` of
  `"z"` under `"zk"` on the nested dictionary when F8 says it is mutable (reached through
  `as! NSMutableDictionary`): the nested count afterwards and whether the root `isEqual(_:)` a
  second read of the file. The golden of `f8b_mutate_nested` records a nested count of two,
  a successful second read and unequal dictionaries.
- F8c. After `NSMutableDictionary(contentsOfFile:)` of a file holding a dictionary of strings,
  `setObject(_:forKey:)` under a new key and `removeObject(forKey:)` of one of the file's keys:
  the count, the two lookups, and whether a second read of the file still equals what was written.
  The golden of `f8c_mutate_contentsOfFile` records a successful read, a count of two,
  `"z"` at the new key, `nil` at the removed key, and a second read equal to the original.
- F9. The file-attribute accessors on a dictionary built by hand under the raw values of the
  `FileAttributeKey` constants (`FileAttributeKey.size.rawValue` and the like, the dictionary
  made with those strings as keys): each of the sixteen accessors with its key holding an
  `NSNumber`, an `NSString` (`fileType()`, the two account names; the value of
  `FileAttributeType.typeRegular.rawValue` for the type), or a `Date` (the two dates): the
  answer of each. Every key holds a value no other key holds, so that an accessor that read
  another key would answer otherwise: the size `1201`, the permissions `420`, the owner and group
  IDs `501` and `20`, the file and system numbers `7777` and `3333`, the type and creator codes
  `0x41424344` and `0x45464748`, the dates `1000` and `2000` after the reference date, the names
  `"owner"` and `"group"`; for each of the three `Bool` accessors its own key holds `true` and the
  other two `false`. On an empty dictionary: the answer of each (D41 gives the expected ones).
- F10. `fileSize()` where the size key holds `NSNumber(value: -1)` and where it holds
  `NSNumber(value: 2.5)`: the answer of each. Where it holds the string `"12"`: the answer, or the
  call ends the process. May end the process.
- F11. `fileSize()` of the dictionary of `FileManager.default.attributesOfItem(atPath:)` for a file
  of 7 bytes the probe wrote, converted with `as NSDictionary`: the answer; `fileType()` of it
  (equal to `FileAttributeType.typeRegular.rawValue`, a `Bool`).

- F12. A third case for each file-attribute accessor other than `fileSize()` and `fileType()`
  (fourteen accessors, observed by the `f12_` probes): on an
  `NSMutableDictionary` made by `mutableCopy()` of the F9 dictionary, after
  `setObject(_:forKey:)` puts under the accessor's key a second value no other key holds (the
  permissions `384`, the owner and group IDs `502` and `21`, the file and system numbers `8888`
  and `4444`, the type and creator codes `0x494A4B4C` and `0x4D4E4F50`, the dates `3000` and
  `4000` after the reference date, the names `"owner2"` and `"group2"`; for each `Bool` accessor
  its own key set to `false` where F9 had `true`), and then after `removeObject(forKey:)` of
  that key: the two answers of each accessor, one probe per accessor. They tell an accessor that
  reads the current contents from one that kept an earlier value, and show the D41 default after
  the removal. The fourteen `f12_` goldens record the replacement values above and the
  D41 default for each accessor after removal.
- F13. `fileHFSTypeCode()` and `fileHFSCreatorCode()` where the key holds `NSNumber(value:)` of
  `UInt32.min` and of `UInt32.max`, the answer taken as `FourCharCode` or `OSType`: the answer.
  Both answers, for codes of four distinct bytes or with the highest bit set, passed to a
  function of a `FourCharCode` parameter: the four bytes it receives. The
  `f13_fileHFSTypeCode_min`, `f13_fileHFSTypeCode_max`, `f13_fileHFSCreatorCode_min` and
  `f13_fileHFSCreatorCode_max` goldens record 0 and 4294967295 for each accessor.
  `f13_fourcharcode_argument` records the bytes [65, 66, 67, 68] for the type code and
  [255, 254, 128, 1] for the creator code.

### R: archiving

- R1. `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding: true)` of
  `{"a": 1, "b": "x"}` and `NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSDictionary.self,
  NSString.self, NSNumber.self], from:)`: whether the round trip `isEqual(_:)` the original.
- R2. The same for an `NSMutableDictionary` source: whether the result `isKind(of:
  NSMutableDictionary.self)` (D35 says archiving keeps mutability).
- R3. Unarchiving R1's archive with `ofClasses: [NSDictionary.self, NSString.self]` (numbers not
  allowed): `nil` or not, and the error's domain and code when the error-returning form throws.
- R5. A secure keyed archive of an `NSMutableDictionary` holding, under `"inner"`, an
  `NSMutableDictionary` of `{"k": "v"}` and, under `"plain"`, an immutable `NSDictionary` of
  `{"k": "v"}`, unarchived with `ofClasses: [NSDictionary.self, NSString.self]`: whether the
  value under `"inner"` `isKind(of: NSMutableDictionary.self)` and whether the value under
  `"plain"` does (two `Bool`s). With R2 (the root kept mutable) and F8, it tells whether the
  archive keeps the mutability of each level, makes every level mutable, or only the root.
- R4. `NSDictionary(coder:)` reached through `unarchivedDictionary(ofKeyClass: NSString.self,
  objectClass: NSNumber.self, from:)` of the archive of `{"a": 1}`: the count and the value.

In `r1_round_trip` and `r2_mutable_kept` both reads yield equal dictionaries.
The latter result is mutable even though the reader names only the base dictionary
class. In `r3_disallowed_class` omitting the number class still gives a nonnil
result without throwing. In `r4_unarchivedDictionary` the count and the value
are both 1. The golden of `r5_nested_mutability` records a successful read with a mutable
value under `"inner"` and an immutable value under `"plain"`. For secure support, keys and
archived classes, see K5, Y10, Y10a and Y15 in [NSCoding](NSCoding.md).

### O: the option sets and the enumerator class

- O1. `rawValue` of `NSEnumerationOptions.concurrent`, `.reverse`, `NSSortOptions.concurrent`,
  `.stable` (four integers); `[.concurrent, .reverse]` `.rawValue`.
- O2. `NSEnumerator()` (if K5 builds): `nextObject()` of it: `nil`, or the call ends the process.
  May end the process. Answer from the oracle's first run: the call ends the process (see "Ended
  the process"); `k5_nsenumerator_init` stops one step short of it.

### X: together

- X1. `Thread.current.threadDictionary`: whether it `isKind(of: NSMutableDictionary.self)`; a value
  set by subscript under a string key the probe makes from its id is read back; after
  `removeObject(forKey:)` it is gone. The count of the dictionary is not recorded (the host may
  have entries of its own).
- X2. `NSDictionary(dictionary:)` of a dictionary made with `init(sharedKeySet:)`: the count and
  `isEqual(_:)` with the source.
- X3. A dictionary whose values are `NSMutableDictionary`s, compared with `isEqual(_:)` to one
  holding equal immutable dictionaries: a `Bool`.

## Boundaries and interactions of each symbol

Where the three kinds of case of §7.6 step 4 lie for each symbol; the item names are those above.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `NSDictionary` (the class, its 14 conformances) | C8 | M8 | B9 |
| `init()` (both classes) | C8 | A4 | Q5 |
| `init(objects:forKeys:)` | C1 | C2 | Y1 |
| `init(objects:forKeys:count:)` | C4 | C4 (count 0) | A1 |
| `init(object:forKey:)` | C10 | Y1 | C10 |
| `init(dictionary:)` (both) | C5 | B10 | X2 |
| `init(dictionary:copyItems:)` | C6 | C7 | Q4 |
| `init(dictionaryLiteral:)` | K3 | C3 | Y1 |
| `init(contentsOf:)`, `init(contentsOfFile:)` of `NSDictionary` | F5 | F6 | F8a |
| `init(contentsOfFile:)` of `NSMutableDictionary` | F8a | F6 | F8c |
| `init(contentsOf:)` of `NSMutableDictionary` | F8 | F6 | F8b |
| `init(contentsOf:error:)` | F1 | F7 | F8a |
| `init(contentsOfURL:)` (both classes), `init(contentsOfURL:error:)` | K2 (refused) | — | — |
| `init(coder:)` (both classes) | R1 | R3 | R2, R4, R5 |
| `sharedKeySet(forKeys:)`, `init(sharedKeySet:)` | C11 | C11 (empty, duplicates) | M9, X2 |
| `count` | M1 | A4 | X1 |
| `isEqual(to:)` | Q1 | Q1 (empty) | B9, X3 |
| `allKeys`, `allValues` | A1 | A4 | A2, A3 |
| `allKeys(for:)` | L6 | L6 (absent) | V2 |
| `value(forKey:)` | L4 | L4 (`@`) | M2 |
| `objects(forKeys:notFoundMarker:)` | L5 | L5 (empty) | L5 (marker) |
| `object(forKey:)`, the subscripts | L1 | L8, L7 | L2, B7 |
| `keyEnumerator()`, `objectEnumerator()`, `NSEnumerator` and its members | E5, E6 | E5 (exhausted) | E7, A1 |
| `enumerateKeysAndObjects` (both) | E1 | E4 | E2, E3 |
| `makeIterator()`, `NSDictionary.Iterator`, `next()`, `underestimatedCount` | E8 | E9 | E11, E12 |
| `NSFastEnumerationIterator`, `init(_:)`, `next()` | E10 | E10 (enumerator) | A1 |
| `keysSortedByValue` (three) | S1 | S2 | S3, S4, S5 |
| `keysOfEntries` (both) | S6 | S6 (stop) | S7 |
| `write(to:)`, `write(to:atomically:)`, `write(toFile:atomically:)` | F1, F5 | F3, F4 | F2 |
| the sixteen file-attribute accessors | F9 | F9 (empty), F10 | F11, F12 |
| `FourCharCode`, `OSType` | Compile probes, F9 | F13 (endpoints) | F13 (as an argument) |
| `description`, `description(withLocale:)`, `description(withLocale:indent:)` | T1 | T2, T4 | T3, T5, T10, T11 |
| `_HasCustomAnyHashableRepresentation`, `_toCustomAnyHashable()` | B11 | B11 (equal, made apart) | B11 (mutated in a set) |
| `descriptionInStringsFileFormat` | T6 | T6 (empty) | T6 (numbers) |
| `customMirror` | T8 | T8 (empty) | T7 |
| `NSMutableDictionary` (the class, its 15 conformances) | M1 | M8 | Q4 |
| `init(capacity:)` | C9 | C9 (0) | C9 (grows) |
| `setObject(_:forKey:)` | M1 | Y2 | Y1, Y3, V1 |
| `setValue(_:forKey:)` | M2 | M2 (`nil`) | M2 (`@x`) |
| `addEntries(from:)` | M3 | M3 (empty) | Y1 |
| `setDictionary(_:)` | M4 | M4 (empty) | M4 (self) |
| `removeObject(forKey:)`, `removeObjects(forKeys:)`, `removeAllObjects()` | M5 | M5, M6 | X1 |
| the subscript of `NSMutableDictionary` | M7 | M7 (`nil`) | X1 |
| `NSEnumerationOptions`, `NSSortOptions` and their members | O1 | E4 | E2, S2 |

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named
(`nashi-implementer.md` R62).

- N1. The exceptions the pages document: `init(objects:forKeys:)` with arrays of different
  lengths (D7), `init(objects:forKeys:count:)` with a `nil` element or a count larger than the
  arrays (D8), `init(sharedKeySet:)` with an object that is not a key set (D13), changing a
  dictionary during fast enumeration (D22), `init(dictionary:copyItems: true)` with a value that
  does not adopt `NSCopying` (D11). Each would end the process; the pages say what happens. A
  `nil` key or value cannot be passed from Swift where the parameter is not optional.
- N2. A key whose `hash` disagrees with its `isEqual(_:)`, or a key changed after insertion in a
  way that changes its hash other than Y3: the result depends on the table's layout. It would be
  settled by a key class of the probe whose hash is changed after insertion, looked up by equal
  and by unequal keys.
- N3. A dictionary that holds itself (directly or through an array): its description and
  `isEqual(_:)` would not end. It would be settled by a timeout, which a probe cannot record.
- N4. Several threads changing one `NSMutableDictionary` at once: no page says whether the class
  may be shared; [NM] lists `Sendable`. It would be settled by two threads setting distinct keys
  and the final count.
- N5. `description` of very large or deeply nested dictionaries, and any timing (the complexity
  notes of [NDm] and [SwD]).
- N6. A dictionary passed as a `CVarArg` (formatting with `%@`): the area that takes the format
  members.
- N7. The values of `fileOwnerAccountID()` and the other accessors for a real file beyond its size
  and type (F11): they depend on the host's users, file system and clock.
- N8. The class of an empty XML dictionary and the classes of the root and nested containers
  when these dictionary initializers read binary or OpenStep files. Read an empty XML
  dictionary, a binary dictionary with nested containers, and an OpenStep dictionary with
  nested containers, then check each container's class.

## Ended the process

Each case below ended the oracle host's process on the area's first run
(`nashi-probe-author.md` R64, `nashi-spec-author.md` R66). The probe was removed; the precondition
is stated as a property of the receiver and the inputs, and the probes named bound the case.

- C9. `NSMutableDictionary(capacity: -1)`, the class itself (probe `c9_capacity_negative`,
  removed). Precondition: the capacity is not negative; the parameter is an `Int` and no page
  gives a meaning to a negative one. Bounded by `c9_capacity_zero` (the nearest input, 0) and
  `c9_capacity_thousand`.
- L4. `value(forKey: "@")` on an immutable `NSDictionary` made with `init(objects:forKeys:)` from
  the keys `"a"`, `"b"`, `"count"` (probe `l4_value_forKey_at_alone`, removed). Precondition:
  when the key starts with `@`, the rest of it is a key that the key-value coding of the
  receiver answers (D16); `"@"` alone leaves an empty rest, which it does not answer. Bounded by
  `l4_value_forKey_at_count` and `l4_value_forKey_at_allKeys` (a rest the receiver answers) and
  `l4_value_forKey_empty` (the empty key without `@`, looked up as an ordinary key).
- O2. `nextObject()` on an `NSEnumerator` made with `NSEnumerator()` (probe
  `o2_empty_enumerator_next`, removed). Precondition: the receiver is not an instance of
  `NSEnumerator` itself made with `init()`; the enumerators that the dictionary hands out answer
  it. Bounded by `k5_nsenumerator_init` (the same enumerator made, one step short of the call)
  and `e5_keyenumerator_exhaust` (`nextObject()` on an exhausted enumerator of a dictionary).

## Probes

What the probe files of the area hold; nothing here is a statement about Apple's behavior.

- Public probes are in `conformance/probes/Foundation/NSDictionary/`: the 147 compile probes the
  `api-docs` entries name, and 345 probes of the items above. Each probe's name begins with the
  item it observes in lower case (`c1_`, `t2_`), and each case of an item that a section above
  lists has its own probe; every item of "Unspecified" has at least one public probe
  (`nashi-probe-author.md` R59), except the cases the oracle's first run answered without a golden:
  the spellings of K1, K2 and K6 that did not build ("What the oracle's build refused") and the
  calls of C9, L4 and O2 that ended the process ("Ended the process"), whose probes were removed; O2
  is bounded by `k5_nsenumerator_init`. The other calls marked "May end the process" are each alone
  in a public probe.
- The holdout, in `conformance/holdout/Foundation/NSDictionary/`, holds 129 probes (20.8% of
  621): 40 compile probes that reach a declaration in another form than its public compile probe, and
  89 probes of the groups K (2), C (6), L (6), Y (4), V (2), A (2), E (7), S (4), M (9), Q (6),
  B (7), T (12), F (18), R (2), O (1) and X (1). Each holdout probe has a public probe that
  observes the same case of the same item with other inputs (`nashi-probe-author.md` R60); no item
  and no case is observed by the holdout alone.

## Target implementation

The compile probe `compile_NSMutableDictionary_init_contentsOf` reaches the inherited
convenience initializer on the target.

- The HFS accessors return `OSType`, an alias of `FourCharCode` (D41).
- `NSNumber.compare(_:)` exposes `compare:` to Objective-C, so selector-based sorting uses
  the same comparison as a Swift call (S4).

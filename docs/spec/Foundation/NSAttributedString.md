<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSAttributedString

Spec memo for the classes `NSAttributedString` and `NSMutableAttributedString` (creation from a
string, from a string with one attribute dictionary, and from another attributed string; the
characters and the length; the attributes of one index with the effective and the longest
effective range; enumeration of attributes; setting, adding and removing attributes; replacing,
deleting, inserting and appending characters; `isEqual(to:)`), for the option set
`NSAttributedString.EnumerationOptions` that the enumeration members take, and for
`NSAttributedString.Key` as a type (its two initializers, its raw value, its conformances)
(PROMPT.md §7.6 step 2).

The documented behavior summarizes the cited sources. Each U item under "Unspecified"
gives the inputs that distinguish the possible answers. "Oracle answers" records the
results used by the target. Where documentation and the oracle disagree, the oracle decides.

The area is listed in `conformance/TARGET_AREAS.txt`. Its implementation is in
`Sources/Foundation/AttributedString/`. The four range out-parameters in A1, A4, L1
and L2 use [`NSRangePointer`](https://developer.apple.com/documentation/foundation/nsrangepointer)
as an optional pointer. `Sources/Foundation/IndexSets/NSIndexSet.swift` declares the Swift
typealias and `Foundation/NSRange.h` declares the C typedef. The public compile probes
for those four methods name the alias in their function types.

Archiving with `NSKeyedArchiver` and `NSKeyedUnarchiver` is specified in the section
"Archiving" (items W1 to W15), added by the item of 2026-12-14. Outside that section the area
names no archiver, no key-value coding, no key constant of `NSAttributedString.Key` (those belong
to the frameworks that give them a meaning) and no drawing or measuring.

## Sources

Fetched 2026-12-07, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the archived guide was read as the HTML
pages named; the OSS file was read from its repository. The exact URL of each symbol is in
`api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [AS] | https://developer.apple.com/documentation/foundation/nsattributedstring (overview: text plus key-value pairs applied to ranges of characters, immutable, created from a string and a dictionary of attributes; lists of members and conformances) |
| [ASc] | https://developer.apple.com/documentation/foundation/creation-methods (the list of initializers) and the pages `init(string:)`, `init(string:attributes:)`, `init(attributedstring:)`, `init(coder:)` under [AS] |
| [ASm] | the member pages under [AS]: `string`, `length`, `attributedsubstring(from:)`, `attributes(at:effectiverange:)`, `attributes(at:longesteffectiverange:in:)`, `attribute(_:at:effectiverange:)`, `attribute(_:at:longesteffectiverange:in:)`, `enumerateattribute(_:in:options:using:)`, `enumerateattributes(in:options:using:)`, `isequal(to:)` |
| [EO] | https://developer.apple.com/documentation/foundation/nsattributedstring/enumerationoptions and its pages `reverse`, `longesteffectiverangenotrequired`, `init(rawvalue:)` |
| [K] | https://developer.apple.com/documentation/foundation/nsattributedstring/key (the discussion and the lists of members and conformances) and its pages `init(_:)`, `init(rawvalue:)` |
| [MS] | https://developer.apple.com/documentation/foundation/nsmutableattributedstring (overview: the two primitive methods; lists of members and conformances) |
| [MSm] | the member pages under [MS]: `mutablestring`, `replacecharacters(in:with:)-6oq9r` (a `String`), `replacecharacters(in:with:)-1uaw7` (an `NSAttributedString`), `deletecharacters(in:)`, `setattributes(_:range:)`, `addattribute(_:value:range:)`, `addattributes(_:range:)`, `removeattribute(_:range:)`, `append(_:)`, `insert(_:at:)`, `setattributedstring(_:)`, `beginediting()`, `endediting()` |
| [G-C] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/AttributedStrings/Concepts/AttrStrings.html (archived "Attributed String Programming Guide", "Attributed Strings": not a subclass of `NSString`, copying protocols, values stored by name) |
| [G-A] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/AttributedStrings/Tasks/AccessingAttrs.html ("Accessing Attributes": effective and maximal ranges, walking a string by ranges) |
| [G-M] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/AttributedStrings/Tasks/ChangingAttrStrings.html ("Changing an Attributed String": the mutating methods, values must not change after they are set, `beginEditing` and `endEditing`) |
| [SCF] | https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/Foundation/NSAttributedString.swift (Apple's official OSS: the declarations of the same types for Linux; read for the declarations and the two raw values of the options, and on 2026-12-14 for its keyed coding of an attributed string, which "Archiving" uses only as a hypothesis) |
| [SC] | https://developer.apple.com/documentation/foundation/nssecurecoding (fetched 2026-12-14: what adopting secure coding asks of a class; decoding of enclosed objects by class) |
| [NSC] | `docs/spec/Foundation/NSCoding.md` and its sources (the keyed archiver and unarchiver, the archive's property-list form, the means of observation); this memo does not repeat them |

The guide [G-*] was last updated in 2014 and written for Objective-C; it names the methods by
their selectors (`attributesAtIndex:effectiveRange:` is `attributes(at:effectiveRange:)`,
`attribute:atIndex:longestEffectiveRange:inRange:` is
`attribute(_:at:longestEffectiveRange:in:)`, `replaceCharactersInRange:withString:` is
`replaceCharacters(in:with:)`, `setAttributes:range:` is `setAttributes(_:range:)`). [SCF] is the
source of the toolchain's Foundation, against which the Linux results of a baseline area are
taken; it is not evidence of what iOS answers, and no statement below rests on its bodies.

## Scope

### The declarations

72 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSAttributedString"`:

- `NSAttributedString`, kind `class` [AS]; 14 members: `init(string:)`,
  `init(string:attributes:)`, `init(attributedString:)`, `init(coder:)` [ASc]; `string`, `length`,
  `attributedSubstring(from:)`, `attributes(at:effectiveRange:)`,
  `attributes(at:longestEffectiveRange:in:)`, `attribute(_:at:effectiveRange:)`,
  `attribute(_:at:longestEffectiveRange:in:)`, `enumerateAttribute(_:in:options:using:)`,
  `enumerateAttributes(in:options:using:)`, `isEqual(to:)` [ASm]; and 10 conformances:
  `CVarArg`, `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`,
  `NSCoding`, `NSCopying`, `NSMutableCopying`, `NSObjectProtocol`, `NSSecureCoding`.
- `NSAttributedString.Key`, kind `struct` [K]; `init(_:)`, `init(rawValue:)`; `rawValue`,
  recorded as the requirement of `RawRepresentable` (it has no page of its own under [K]; the
  declaration `var rawValue: String { get }` follows from the parameter type of
  `init(rawValue:)`); and 5 conformances: `Equatable`, `Hashable`, `RawRepresentable`,
  `Sendable`, `SendableMetatype`.
- `NSAttributedString.EnumerationOptions`, kind `struct` [EO]; the constants `reverse` and
  `longestEffectiveRangeNotRequired`, `init(rawValue:)`; `rawValue`, recorded as the requirement
  of `RawRepresentable` (`var rawValue: UInt { get }`, from the parameter type of
  `init(rawValue:)`); and 8 conformances: `BitwiseCopyable`, `Equatable`,
  `ExpressibleByArrayLiteral`, `OptionSet`, `RawRepresentable`, `Sendable`, `SendableMetatype`,
  `SetAlgebra`.
- `NSMutableAttributedString`, kind `class` [MS]; 13 members: `mutableString`; two entries named
  `replaceCharacters(in:with:)` told apart by declaration (one takes a `String`, one an
  `NSAttributedString`); `deleteCharacters(in:)`, `setAttributes(_:range:)`,
  `addAttribute(_:value:range:)`, `addAttributes(_:range:)`, `removeAttribute(_:range:)`,
  `append(_:)`, `insert(_:at:)`, `setAttributedString(_:)`, `beginEditing()`, `endEditing()`
  [MSm]; and 11 conformances: the 10 of `NSAttributedString` and `SendableMetatype` (the
  `Sendable` that [MS] lists did not build, see "What the oracle's build refused").

Each entry names a compile probe under `compileProbe`; each such probe exists ("Probes").

### Decisions taken from the pages

- Availability is as each page gives it. The two class pages, `init(coder:)`, `string`,
  `attributes(at:effectiveRange:)`, `replaceCharacters(in:with:)` taking a `String` and
  `setAttributes(_:range:)` say iOS 3.2; both enumeration members say iOS 4.0; every other
  member, `Key` and `EnumerationOptions` with their members say iOS 2.0. The pages disagree with
  one another here (members older than their class); the entries copy each page and no
  behavior depends on it. Nothing in the area is marked deprecated.
- Declarations as the pages give them: `init(string:attributes:)` has a default of `nil` for its
  dictionary; `addAttributes(_:range:)` has a default of an empty dictionary for its first
  parameter, while `setAttributes(_:range:)` takes an optional dictionary with no default; both
  enumeration members default `options` to the empty set and take a non-escaping closure whose
  third parameter is `UnsafeMutablePointer<ObjCBool>`; the range out-parameters are
  `NSRangePointer?`; `mutableString` is read-only and of type `NSMutableString`.
- [MS] lists no initializer of its own: `NSMutableAttributedString` is created with the three
  initializers [ASc] gives, inherited. No entry is written for them under the subclass; a compile
  probe of the subclass must still create it with each of the three.
- [MS] lists `Sendable` and `SendableMetatype` among the conformances of the mutable class while
  [AS] lists neither for the immutable one. The entries copy the pages. `Foundation/NSDictionary`
  met the same on its mutable class and the oracle's build refused `Sendable` there; the compile
  probes of the two conformances decided here too. The oracle's build refused `Sendable` and
  accepted `SendableMetatype`; the entry of the refused one was removed from `api-docs` with its
  compile probe (PROMPT.md §7.5 step 2; see "What the oracle's build refused").
- [AS] also lists `Copyable` and `Escapable` (implicit for every class; no earlier area records
  them), `NSItemProviderReading`, `NSItemProviderWriting`, `NSPasteboardReading` and
  `NSPasteboardWriting` (UIKit's and AppKit's data transfer). None has an entry here.
- `isEqual(_:)`, `hash`, `copy()`, `mutableCopy()`, `description` and `debugDescription` are
  members of `NSObject` and `NSObjectProtocol` (`Foundation/Root`); they have no page under [AS]
  or [MS] and no entry here. What they answer for an attributed string is specified below,
  because the conformances that bring them are in this area.

### Out of scope

- Archiving was out of scope until 2026-12-14; it is now the section "Archiving". Still out of
  scope: unkeyed (sequential) coding of an attributed string, and archives an attributed string
  did not write (edited or hand-built archives).
- Key-value coding (`value(forKey:)` and its kin on an attributed string).
- Every constant of `NSAttributedString.Key` ([K] lists about a hundred: rendering, text,
  attachment, accessibility, Markdown, translation, formatting and writing-tools keys). Probes
  of this area use keys they create themselves with made-up raw values and never a constant.
- The other members [AS] and [MS] list: exporting and importing (RTF, RTFD, HTML, Word formats,
  Markdown, file wrappers, document attributes and their key types), conversion from
  `AttributedString`, `inflecting()`, font and ruler attributes, linguistic units, text lists,
  blocks and tables, attachments, drawing and metrics, the `fix...` members, alignment, writing
  direction, font traits and super- and subscript, `updateAttachments(fromPath:)`, the `read`
  members, and the types `TextHighlightStyle`, `TextHighlightColorScheme`, `TextEffectStyle`,
  `SpellingState`, `DocumentAttributeKey`, `DocumentReadingOptionKey`, `DocumentType`,
  `TextLayoutSectionKey`, `CompletionHandler`.
- The default font the overview of [AS] names for a string without font information: it is a
  statement about rendering. What this area needs of it is C1 (such a string holds no attribute).
- Toll-free bridging to `CFAttributedString` and `CFMutableAttributedString` ([AS], [MS], [G-C]).
- The type alias `NSAttributedStringKey` that [SCF] declares for `NSAttributedString.Key`: it has
  no documentation page (the address `foundation/nsattributedstringkey` answers "not found"), so
  it has no entry; `docs/known-gaps.md` records it.

## Documented behavior

Terms: an *attribute* is a pair of a name (`NSAttributedString.Key`) and a value (`Any`); the
*attributes of an index* are the dictionary of all attributes that apply to the character at
that index; `len` is the value of `length`.

### C. Creation

- C1. `init(string:)` gives an attributed string with the characters of the argument and no
  attribute at all [ASc].
- C2. `init(string:attributes:)` gives the characters of the argument with the dictionary applied
  to the whole string [ASc]. The dictionary is optional and defaults to `nil`.
- C3. `init(attributedString:)` gives the characters and the attributes of the argument [ASc].
- C4. An `NSAttributedString` cannot be changed after creation; text and attributes are fixed
  when it is made [AS]. `NSMutableAttributedString` is the subclass that can be [AS], [MS].
- C5. An attributed string is not a string: `NSAttributedString` is not a subclass of `NSString`
  and holds a string to which the attributes apply [G-C].
- C6. Any name may be paired with any object value on any range of characters; the system keys
  are not the only ones [G-C], [G-A], [MSm].

### S. Characters

- S1. `string` is the characters without the attributes [ASm]. Attachment characters stay in it
  [ASm] (attachments are out of scope; no probe makes one).
- S2. `length` is the length of the attributed string [ASm]. The page names no unit (U1).
- S3. `attributedSubstring(from:)` gives an attributed string with the characters and the
  attributes that lie inside the range. The range must lie inside the receiver; a range whose
  location is `len` and whose length is 0 is valid and gives an empty attributed string [ASm].
  The oracle returned mutable substrings for both immutable and mutable receivers
  (`n1_substring_immutable_class`, `u6_substring_class`). The range may select just
  the leading surrogate of U+1F600. The resulting substring has length 1
  (`u1_substring_splits_pair`) and its Swift `string` reads U+FFFD
  (`n1_substring_surrogate_split`).

### A. The attributes of one index, with the effective range

- A1. `attributes(at:effectiveRange:)` answers the attributes of the index [ASm]. The index must
  lie within the receiver [ASm].
- A2. When the range pointer is given, it receives a range that contains the index and over
  which the attributes and their values are the same as at the index. It need not be the
  largest such range; how far it reaches depends on the implementation [ASm], which reports
  what its storage has at hand, and that can depend on the history of changes [G-A].
- A3. The range pointer may be `nil` when the range is not wanted [ASm].
- A4. `attribute(_:at:effectiveRange:)` answers the value of the named attribute at the index,
  or `nil` when the character has no attribute of that name [ASm].
- A5. Its range, when asked for: if the attribute exists at the index, a range over which that
  value applies; if it does not, a range over which the attribute is absent. Again not
  necessarily the largest [ASm].
- A6. Walking a string by calling `attribute(_:at:effectiveRange:)` at the end of the last
  range visits every character once and can report the same value in consecutive calls [G-A].

### L. The longest effective range

- L1. `attributes(at:longestEffectiveRange:in:)` answers the attributes of the index and, when
  the range pointer is given, the largest range containing the index over which the attributes
  and values are the same as at the index, cut down to `rangeLimit` [ASm], [G-A]. "Containing
  the index" is contradicted by `u13_limit_outside_index` and `x2_limit_empty_at_end`: with a
  `rangeLimit` that does not contain the index, the answered range does not contain it either.
- L2. `attribute(_:at:longestEffectiveRange:in:)` answers the value of the named attribute, or
  `nil`; its range is the full range over which the named attribute has the same value as at the
  index, or, when the attribute is absent at the index, the full range over which it is absent;
  either is cut down to `rangeLimit` [ASm]. Other attributes do not bound this range: it is
  about the one name. With index 0 in a run covering (0, 2) and a disjoint limit
  of (4, 2), both L1 and L2 write (0, 0) (`u13_limit_beyond_short_run` and
  `u13_limit_beyond_short_run_attribute`).
- L3. Both index and `rangeLimit` must lie within the receiver [ASm].
- L4. The longest range is found by comparing past the stored range for as long as the values
  stay the same, which is why these members are slower and why `rangeLimit` should be small
  [G-A]. Walking by `rangeLimit` (start at the whole string, continue after the end of each
  answered range) visits each maximal stretch once [G-A].

### E. Enumeration

- E1. `enumerateAttributes(in:options:using:)` calls the closure for each stretch of the range
  with: the attributes of the stretch as a dictionary, the range of the stretch, and a pointer
  to a Boolean that the closure sets to true to end the enumeration [ASm].
- E2. `enumerateAttribute(_:in:options:using:)` does the same for one name: the closure receives
  the value (optional), the range of that value, and the stop pointer [ASm].
- E3. `options` defaults to the empty set [ASm]. `.reverse` makes the enumeration run backwards
  [EO]. With `.longestEffectiveRangeNotRequired` the longest effective range is not computed, and
  the closure may then be called for consecutive stretches that have the same value [EO]; so
  without it each call covers a longest effective range.
- E4. On a mutable receiver the closure may change the string, but only inside the range it was
  handed. The enumeration then goes on with the range that follows the handled one, shifted by
  the change in length: a closure that is handed a range starting at `N` and deletes all its
  characters is next handed a range that starts at `N` too [ASm].

### Q. Equality

- Q1. `isEqual(to:)` is true when both the text and the attributes of the two strings are the
  same, compared character by character: each character and its attributes must be the same in
  both [ASm]. For U+00E9 and U+0065 U+0301, attributed text compares unequal
  (`n3_equal_composed_decomposed`). The same spellings compare equal as Swift keys
  (`u38_normalization`), yet looking up the decomposed name on text marked with
  the composed name returns nil (`u38_normalization_as_attribute`).
- Q2. Equality between an attributed string and a plain string is not simply defined, which is
  given as the reason the class is not a string [G-C].

### P. Copying

- P1. Both classes adopt `NSCopying` and `NSMutableCopying`, which is how one kind is turned
  into the other [G-C].

### M. Changing a mutable attributed string

- M1. Two members are the primitives every other is built on: `replaceCharacters(in:with:)`
  taking a `String`, and `setAttributes(_:range:)` [MS].
- M2. `replaceCharacters(in:with:)` with a `String` replaces the characters of the range and
  leaves the attributes outside the range as they were [MS]. The new characters take the
  attributes of the first replaced character. When the range is empty they take the attributes
  of the character before the range if there is one, otherwise those of the character after it
  [MSm].
- M3. `setAttributes(_:range:)` sets the attributes of the characters in the range to the
  dictionary; whatever attributes those characters had are gone [MS], [MSm].
- M4. `addAttribute(_:value:range:)` adds one name and value to the characters of the range, and
  `addAttributes(_:range:)` adds every pair of a dictionary [MSm].
- M5. `removeAttribute(_:range:)` removes the named attribute from the characters of the range
  [MSm].
- M6. `deleteCharacters(in:)` removes the characters of the range together with their attributes
  [MSm].
- M7. `replaceCharacters(in:with:)` with an `NSAttributedString` replaces the characters and the
  attributes of the range with the characters and attributes of the argument [MSm].
- M8. `insert(_:at:)` puts the characters and attributes of the argument at the index; what was
  at the index and after moves up by the argument's length [MSm]. `append(_:)` adds them at the
  end [MSm]. `setAttributedString(_:)` replaces the whole content with the argument's characters
  and attributes [MSm]. Self-insertion can also change attributes after the inserted text. In
  `u29_insert_self`, only the first character of `"ab"` has `k` before insertion at
  index 1. All four characters of `"aabb"` have `k` afterward, including the final b.
  In `u29_insert_self_three_runs`, the inserted copy of `"abc"` at index 2 has
  keys `k, j, k` while the original final c retains `i`. The target reads each
  source run from the receiver as it stands after the preceding edits.
- M9. `mutableString` is the characters as an `NSMutableString`; the attributed string follows
  the changes made through it and keeps its attributes in step [MSm].
- M10. `beginEditing()` and `endEditing()` exist for subclasses to group changes; pairs may be
  nested [MSm]. The implementation of `endEditing()` in this class does nothing [MSm], and the
  guide says so of both [G-M].
- M11. A value that has been handed to an attributed string must not be changed afterwards: the
  string caches and shares attribute dictionaries on the assumption that `isEqual` and `hash` of
  a value stay as they were [G-M]. No probe changes a value after setting it.

### K. `NSAttributedString.Key`

- K1. `Key` is a structure that names an attribute [K]. It is created from a `String` by
  `init(_:)` or by `init(rawValue:)` [K]; the second, with `rawValue`, is the requirement of
  `RawRepresentable`, which also gives `==` and hashing by the raw value (Swift's rule for a
  `RawRepresentable` type that is `Equatable` and `Hashable`,
  https://developer.apple.com/documentation/swift/rawrepresentable).
- K2. `init(rawValue:)` is not failable [K]: every string is a key.
- K3. Keys may come from a framework or be made up by the caller [MSm], [K].

### O. `NSAttributedString.EnumerationOptions`

- O1. An option set with the raw type `UInt` and two constants, `reverse` and
  `longestEffectiveRangeNotRequired` [EO]. Set algebra, array literals and equality are those of
  `OptionSet`.
- O2. [SCF] declares `reverse` with the raw value 2 (bit 1) and
  `longestEffectiveRangeNotRequired` with 1048576 (bit 20). The pages give no raw value; see U30.

### X. What the pages say raises

The pages say an exception is raised (a range exception unless noted) when:

- X1. the index of `attributes(at:effectiveRange:)` or `attribute(_:at:effectiveRange:)` lies
  beyond the end of the characters [ASm]. At index 0 of an empty string the oracle
  contradicts this bound. Dictionary lookup returns an empty dictionary with or
  without a range pointer (`u14_empty_text_pointer_attributes`, `x1_attributes_empty_index0`).
  Named lookup with a range pointer returns nil (`u14_empty_text_pointer_attribute`).
  Both supplied pointers receive (0, 0).
- X2. the index, or any part of `rangeLimit`, of either `longestEffectiveRange` member lies
  beyond the end [ASm];
- X3. any part of the range of `attributedSubstring(from:)` lies beyond the end [ASm];
- X4. any part of the range of `replaceCharacters(in:with:)` (both), `deleteCharacters(in:)`,
  `setAttributes(_:range:)`, `addAttribute(_:value:range:)`, `addAttributes(_:range:)` or
  `removeAttribute(_:range:)` lies beyond the end [MSm]; contradicted for
  `addAttribute(_:value:range:)` by `x4_add_beyond_empty`. An empty range at location 7
  of a six-character string returned. So did one at −1 (`x4_add_negative_empty`).
- X5. the index of `insert(_:at:)` lies beyond the end [MSm];
- X6. (an invalid-argument exception) the name or the value of `addAttribute(_:value:range:)`,
  or the dictionary of `addAttributes(_:range:)`, is `nil` [MSm]. The Swift declarations take
  no optional there, so no Swift call can pass `nil`; no probe is owed.

The pages of the two enumeration members name no exception (U17). See "Ends the process" for
how a probe treats X1 to X5.

## Unspecified by the pages

The public probes below distinguish the alternatives in each item. In the inputs, `k` and `j`
are keys made with made-up raw values, and `"abcdef"` has length 6 under every candidate unit.

### Characters and creation

- U1. The unit of `length` and of every index and range. Input: the string of `a`, U+1F600 and
  `b`. `length` 4 means UTF-16 code units; 3 means characters or Unicode scalars; 6 means UTF-8
  bytes. A second input, `e` followed by U+0301, separates characters (1) from scalars and
  UTF-16 units (2). The same strings then show whether a range may split a surrogate pair:
  record `attributedSubstring(from:)` of location 1, length 1 of the first string (its `length`
  and the UTF-16 count of its `string`), or that the process ended.
- U2. C2 with `nil` against an empty dictionary against C1: record `isEqual(to:)` between each
  pair, and the count of `attributes(at: 0, effectiveRange:)` for each (0 in all three if they
  are the same thing).
- U3. C2 with an empty string and a non-empty dictionary: `length` is 0, so no index holds the
  attributes. Whether they are kept shows after a change: make it mutable (as created, and as
  `mutableCopy()` of the immutable one), call `replaceCharacters(in:with:)` with location 0,
  length 0 and `"x"`, and record whether index 0 has `k` (kept) or nothing (dropped).
- U4. C3 on a mutable argument: change the argument afterwards and record the copy's `string`
  and attributes (unchanged if it is a snapshot).
- U5. `string` of a mutable receiver read into a variable, then the receiver changed: record
  the variable (the page speaks of handing out the backing store; in Swift the result is a
  `String` value, and the open answers are "the old text" and "the new text").
- U6. S3: the class of the result for a mutable receiver (record `is NSMutableAttributedString`),
  whether its ranges are counted from 0 (record the longest effective range of `k` in the
  substring taken from location 2, length 3 of `"abcdef"` with `k` on location 3, length 2:
  location 1, length 2 if rebased), and whether a substring that covers the whole receiver
  `isEqual(to:)` it.
- U7. Values: what comes back for a value that went in. Record, for a value stored under `k`:
  an `NSObject` instance (`===` the stored one, or a different object); a Swift `Int` (does
  `as? Int` give it back; does `as? NSNumber`); a Swift `String` (`as? String`, `as? NSString`);
  a Swift structure of the probe's own (does `as?` to its type give it back).

### Effective ranges

- U8. A1 on a string with no attribute: the count of the answered dictionary (0 by C1) and the
  effective range at index 2 of `"abcdef"` (the whole string, or less).
- U9. A2 after two calls that give neighbouring stretches the same attribute:
  `addAttribute(k, value: 1, range:)` on location 0, length 2 and then on location 2, length 2 of
  `"abcd"`. Record the effective range of `attributes(at: 0, ...)` and of
  `attribute(k, at: 0, ...)`: location 0, length 2 (stored stretches are not joined) or location
  0, length 4 (joined). The longest effective range must be the second by L1.
- U10. A5 for an absent attribute when another attribute cuts the stretch: `"abcdef"` with `j`
  on location 0, length 1 and `k` on location 4, length 2; `attribute(k, at: 0, effectiveRange:)`
  answers `nil`, and its range is location 0, length 1 (the stored stretch), location 0, length 4
  (the whole absence), or something else. By L2 the longest range within the whole string is
  location 0, length 4.
- U11. The comparison that decides "the same value" in L1, L2, E3 and Q1. Give two neighbouring
  stretches of `k` values that are equal under `isEqual(_:)` but are different objects (two
  `NSMutableString` instances with the same text; an `NSNumber` of the integer 1 and one of the
  floating-point 1.0), and record the longest effective range at index 0: both stretches if
  `isEqual(_:)` decides, the first only if identity decides. A second input separates values
  that are equal only as Swift values: two instances of the probe's own `Equatable` structure
  with equal contents.
- U12. L1 against L2 on one string: `"abcd"` with `k` on the whole string and `j` on location 1,
  length 1. `attribute(k, at: 0, longestEffectiveRange:in:)` must give location 0, length 4 and
  `attributes(at: 0, longestEffectiveRange:in:)` location 0, length 1; the probe records both.
- U13. `rangeLimit` that does not contain the index (index 0, `rangeLimit` location 2, length 2
  in `"abcdef"` with `k` everywhere): the answered range is empty, is `rangeLimit`, is the
  unclipped range, or the process ends. Also try an empty limit at the index and a
  limit (4, 2) disjoint from the first run (0, 2) for both longest-range lookups.
- U14. Record the effective range for a missing name and at index `len - 1`.
  At index zero of empty text, pass a range pointer initialized to (99, 99) to
  each lookup to check whether the call writes through it.

### Enumeration

- U15. E2 for stretches where the name is absent: `"abcdef"` with `k` on location 2, length 2.
  The closure is called three times (`nil` for location 0, length 2; the value; `nil` for
  location 4, length 2) or once (the value only). The optional value parameter suggests the
  first; no page says so.
- U16. An empty enumeration range (location 3, length 0 of `"abcdef"`; location 0, length 0 of an
  empty string): the closure is not called, or is called once with an empty range.
- U17. An enumeration range that reaches beyond the end (location 0, length 7 of `"abcdef"`): the
  pages name no exception. Record the calls if it returns (clipped), or that the process ended.
- U18. E3 `.reverse`: the order of the calls for three stretches (last stretch first), and that
  each handed range still has its location at the low end. With E1's stop set in the first call:
  exactly one call, forwards and backwards.
- U19. E3 `.longestEffectiveRangeNotRequired` on the string of U9: one call of length 4 or two of
  length 2 for `enumerateAttribute`; the same for `enumerateAttributes`. And without the option,
  on the string of U12, the number of calls of `enumerateAttribute(k, ...)` (1 if stretches that
  differ only in `j` are joined, 3 if not) against `enumerateAttributes` (3).
- U20. The enumeration range cuts a stretch (`k` on location 0, length 6; enumerate location 2,
  length 2): the handed range is clipped to the enumeration range, or is the whole stretch.
- U21. E4: a closure that deletes its whole handed range in the first of three stretches; record
  the location of the second call (the same `N` by E4) and the total number of calls. A second
  probe replaces its handed range with a longer string and records the next location. Both are
  bounded: the closure stops the enumeration after four calls whatever happens.

### Equality, hashing, copying, description

- U22. Q1 across different histories: the same attributes reached by one `setAttributes` call
  and by two `addAttribute` calls on halves (true if history does not matter). Across different
  value classes that are `isEqual(_:)` (the pairs of U11). Across the classes: an immutable and
  a mutable string of the same content, both ways.
- U23. `isEqual(_:)` with something that is not an attributed string: an `NSString` and a Swift
  `String` of the same characters, `nil`, an `NSNumber` (false in each case if Q2 means what it
  seems to). And `==` between two equal attributed strings (true if it goes through
  `isEqual(_:)`).
- U24. Equal strings must hash alike. Compare hashes for the same text with
  and without an attribute, for different texts of the same length and for
  texts of different lengths. Record only equality, never the hash values.
- U25. P1: `copy()` of an immutable string is the same object or a new one (`===`); `copy()` of a
  mutable one is not `NSMutableAttributedString` and does not follow later changes;
  `mutableCopy()` of either is an `NSMutableAttributedString`, equal to the receiver and
  independent of it.
- U26. No page gives the text of `description`. Compare the full text for empty
  and plain strings, a single key, two stretches, and two or three keys in one
  stretch. Include a string with spaces and a semicolon and an array of strings
  to distinguish quoting and indentation rules. Compare `debugDescription` for
  plain and single-key strings.

### Changing

- U27. M2 at the edges: an empty range at location 0 of a string whose first character has `k`
  (the new characters have `k`, by "otherwise the character after"); an empty range between a
  stretch with `k` and one with `j` (they have `k`); an empty range at `len` (they take the
  last character's); a range that spans two stretches (they take the first's); an empty
  replacement string (the same as M6); a mutable string that is empty (no attribute to take).
- U28. M7 and M8 with an argument that has no attribute, placed inside a stretch that has `k`:
  the new characters have no attribute (they bring their own, which is none) or inherit `k`.
  And `insert(_:at:)` at `len` (the same as `append(_:)` if allowed), `append(_:)` of an empty
  attributed string, `setAttributedString(_:)` of an empty one (length 0).
- U29. Use the receiver as its own argument in M8. Append `"ab"` to itself or
  insert it into itself at index 1. Separately insert `"abc"` with three distinct runs at index 2.
  Compare the text and attributes at each index to check whether insertion
  preserves the original attributes.
- U30. O2: `rawValue` of the two constants (2 and 1048576 if iOS agrees with [SCF]); that
  `init(rawValue:)` keeps bits that are not constants (record `rawValue` after `init(rawValue: 5)`)
  and that the empty set has raw value 0.
- U31. M3 with `nil`: the characters of the range lose every attribute (the same as an empty
  dictionary), or nothing changes. Record the attributes afterwards for both arguments.
- U32. M3, M4, M5 on an empty range inside the string, and at `len`: nothing changes and the
  call returns, or the process ends.
- U33. M4 where the name is already present with another value on part of the range: `k` = 1 on
  `"abcd"`, then `k` = 2 on location 1, length 2. Record the value at each index (1, 2, 2, 1 if
  the new value replaces) and that an attribute `j` set before on the same characters is still
  there (M4 adds; it does not clear). `addAttributes` with an empty dictionary changes nothing.
- U34. M5 for a name no character of the range has: nothing changes. After removing the only
  attribute that made two stretches differ, the longest effective range spans both (L1); the
  effective range (A2) is recorded, not derived.
- U35. M9: whether two reads of `mutableString` give the same object; what `length` and the
  attributes are after `mutableString.insert("xy", at: 1)`, `mutableString.deleteCharacters(in:)`,
  `mutableString.replaceCharacters(in:with:)` and `mutableString.setString("")` on `"abcd"` with
  `k` on location 0, length 2 and `j` on location 2, length 2 (the open answers for the inserted
  characters are those of M2, or no attribute); and whether `string` of the attributed string
  shows the change at once.
- U36. M10: a change made between `beginEditing()` and `endEditing()` is visible to
  `attributes(at:effectiveRange:)` before `endEditing()` (yes, if both do nothing);
  `endEditing()` without a `beginEditing()` returns or ends the process; nested pairs.
- U37. A dictionary read with A1 from a mutable string and kept, then the string changed: the
  kept dictionary still shows the old attributes (a snapshot) or the new ones.

### `Key`

- U38. K1: a key from `init(_:)` and one from `init(rawValue:)` with the same string are `==`
  and hash alike (compare two hashes, record no hash value); keys with different strings are
  not `==`; comparison is exact (`"a"` against `"A"`; U+00E9 against `e` with U+0301, which are
  equal as Swift strings: record `==` of the keys); the empty string is a key; `rawValue` gives
  back the string.
- U39. The text of a key in string interpolation and from `String(describing:)` and
  `String(reflecting:)`: the raw value alone, or a rendering that names the type. Record the
  three texts for the key of raw value `"k"`.
- U40. A key as `AnyObject`: record whether `key as AnyObject` is an `NSString` equal to the raw
  value, and whether an `NSString` cast with `as? NSAttributedString.Key` gives the key. Only
  public casts are used; the pages say nothing of how keys cross to Objective-C.
- U41. A dictionary with two keys of the same raw value made by the two initializers has one
  entry (follows from K1).

## Oracle answers

Names identify the public goldens in `conformance/goldens/Foundation/NSAttributedString/`.
A trailing star denotes every public probe with that prefix.

| Item | Observed result | Public probes |
|---|---|---|
| U1 | UTF-16 lengths 4 and 2, attribute at unit 3. Splitting the pair yields length 1 and one UTF-16 unit. | `u1_*` |
| U2 | Nil, empty and omitted compare equal. Both explicit arguments yield zero entries. | `u2_nil_empty_*` |
| U3 | Insertion into initially empty text has no attributes, directly or after a mutable copy. | `u3_empty_with_attributes_mutable*` |
| U4 | The copy retains the original text and attributes. | `u4_copy_of_mutable_snapshot` |
| U5 | The saved string still reads abcd. | `u5_string_value_after_change` |
| U6 | The mutable receiver gives a mutable substring. The run moves to (1, 2) and the whole substring compares equal. | `u6_substring_*` |
| U7 | The object retains identity. Swift casts recover the integer, string and structure member. | `u7_object_identity`, `u7_swift_*` |
| U8 | The plain dictionary is empty and its range is (0, 6). | `u8_plain_*` |
| U9 | Both effective ranges and the longest cover (0, 4) after the two additions. | `u9_neighbours_*` |
| U10 | The missing name gives nil over (0, 1) for the effective range and (0, 4) for the longest. | `u10_absent_*` |
| U11 | Both halves join for equal mutable strings, equal Swift structures and numerically equal integer and floating-point objects. | `u11_equal_*`, `u11_number_int_double` |
| U12 | The name spans (0, 4) and the dictionary spans (0, 1). | `u12_attribute_vs_attributes` |
| U13 | The limit (2, 2) within the run yields (2, 2) even for index 0. Empty limits at the index and at the end yield (2, 0) and (0, 0) respectively. For limit (4, 2) beyond the first run (0, 2), both longest-range lookups write (0, 0). | `u13_limit_outside_index`, `u13_limit_empty_at_index`, `x2_limit_empty_at_end`, `u13_limit_beyond_short_run*` |
| U14 | The pointer receives (0, 3) for the missing value and (0, 6) at the last index. At index 0 of empty text, both lookups write (0, 0). The dictionary is empty and the named value is nil. | `u14_range_*`, `u14_empty_text_pointer_*` |
| U15 | Both absent stretches trigger calls with nil, as does the entire plain range. | `u15_enumerate_absent_*` |
| U16 | Empty ranges make no calls. | `u16_empty_*` |
| U17 | Whole range gives one call, empty ranges at and beyond the end none. Nonempty overrun ended the process as recorded below. | `u17_enumerate_*` |
| U18 | Reverse visits lower locations in descending order and honors stop after one call. | `u18_reverse_*`, `e3_reverse_*` |
| U19 | With the option both enumerations report a single (0, 4) range spanning the two equal halves. On U12's input the default gives one for the name and three for dictionaries. | `u19_*` |
| U20 | Both enumerations clip to (2, 2). | `u20_cut_*` |
| U21 | The next location after deletion is 0, after lengthening 4. Both walks make three calls. Deletion leaves cdef. | `u21_*` |
| U22 | Equality holds across edit histories, mutability, equal mutable string values and equal integer and floating-point numbers. | `u22_*` |
| U23 | Both equality operations accept equal attributed strings. Plain strings, a number and nil compare unequal. | `u23_*` |
| U24 | Hashes agree for equal strings and for the same text with and without an attribute. The hash of `abcd` differs from both `wxyz` and `abcde`. | `u24_hash_equal_strings`, `u24_hash_with_without_attribute`, `u24_hash_different_*` |
| U25 | The immutable copy of immutable text is identical. A mutable receiver gives an independent immutable copy. Mutable copies tested are mutable, equal at creation and independent. | `u25_copy_*`, `u25_mutable_copy_*` |
| U26 | Empty text prints nothing. Each stretch prints its text, an opening brace and newline, four spaces and `key = value;` plus newline per entry, then a closing brace. The next stretch follows immediately. Plain and single-key debug texts match descriptions. | `u26_description_*`, `u26_debug_description_*` |
| U26 | Keys print j then k, and a, m, z after adding z, a, m. The value `"a b;c"` keeps the quotes. The array prints parentheses indented four spaces, with `x,` and `"y z"` on separate lines indented eight spaces. | `u26_description_two_keys`, `u26_description_three_keys`, `u26_description_value_with_spaces`, `u26_description_nested_values` |
| U27 | At the start insertion takes the first attributes, between runs and at the end the preceding ones, into empty text none. Replacement across runs inherits the first. Empty replacement leaves the outside cells. | `u27_*` |
| U28 | A plain attributed argument carries no attributes. Insertion at length appends. Empty append preserves equality and setting empty gives length zero. | `u28_*` |
| U29 | Self-append gives abab with k on offsets 0 and 2. Self-insertion at 1 gives aabb with k on all four units. Inserting abc with names k, j, i into itself at 2 gives ababcc with names k, j, k, j, k, i. | `u29_append_self`, `u29_insert_self`, `u29_insert_self_three_runs` |
| U30 | Reverse is 2, the longest-range option is 1048576, empty is 0 and raw 5 survives unchanged. | `u30_raw_*` |
| U31 | Setting nil clears the range and compares equal to setting an empty dictionary. | `u31_set_nil*` |
| U32 | All four attribute edits leave cells unchanged on both empty ranges. | `u32_*` |
| U33 | Existing values change only inside the range. The other key survives. Adding an empty dictionary leaves cells unchanged. | `u33_*` |
| U34 | Removing an absent name preserves cells. Removing the distinguishing name gives (0, 4) for both ranges. | `u34_remove_*` |
| U35 | Views are distinct. Inserted and replacement units take k, deletion leaves k then j, clearing gives length zero and the appended character is immediately visible. | `u35_mutable_string_*`, `u35_string_follows_at_once` |
| U36 | Edits are visible before ending. Nested calls and an unmatched end return with the recorded attributes. | `u36_*` |
| U37 | The saved dictionary still has only k with value 1. | `u37_kept_dictionary` |
| U38 | Same raw values compare and hash alike across initializers. Case and different names distinguish keys. The empty key works. Both spellings of é compare equal as keys but lookup with the decomposed spelling misses the composed name. | `u38_*` |
| U39 | Describing and interpolating k give `NSAttributedStringKey(_rawValue: k)`. Reflection prefixes it with `__C.` | `u39_*` |
| U40 | The object is an equal NSString and the reverse cast recovers the raw value. | `u40_key_as_anyobject`, `u40_nsstring_as_key` |
| U41 | One dictionary entry remains and the attributes contain the later value. | `u41_dictionary_one_entry`, `u41_attributes_one_entry` |

### Further oracle answers

| Item | Observed result | Public probes |
|---|---|---|
| N1 (U6, U1) | The substring at (1, 3) of immutable `abcdef` is an `NSMutableAttributedString` with text `bcd`. Taking just the first unit of U+1F600 gives length 1 and U+FFFD in the Swift string. | `n1_substring_immutable_class`, `n1_substring_surrogate_split` |
| N2 (U7) | The stored Swift integer casts to `NSNumber` with integer value 5. The stored Swift string casts to `NSString` with text `hi`. | `n2_swift_int_as_nsnumber`, `n2_swift_string_as_nsstring` |
| N3 (U22, U24) | As text, U+00E9 and U+0065 U+0301 have lengths 1 and 2. Both `isEqual(to:)` and `==` return false and their hashes differ. | `n3_equal_composed_decomposed`, `n3_hash_composed_decomposed` |
| N4 (U26) | The key `"a b"` prints with quotes. A nested dictionary prints four spaces before each brace and eight before its entry `x = 1;`, consistent with [NSDictionary](NSDictionary.md) D36–D37. | `n4_description_key_with_spaces`, `n4_description_nested_dictionary` |
| N5 (U22) | For values of a Swift class without `Equatable`, the strings compare equal with the same instance and unequal with distinct instances. | `n5_identity_same_instance`, `n5_identity_different_instances` |
| N6 (U19, L2) | A subclass calls `super.init()` and supplies `string` and one-unit effective ranges. For one value across all four units, default named enumeration visits (0, 4) once and the longest named range at 0 is (0, 4). | `n6_subclass_effective_ranges` |
| X4 | On `abcdef`, adding one attribute at (−1, 0) or (7, 0) returns with text `abcdef`. Both probes record only the text. | `x4_add_negative_empty`, `x4_add_beyond_empty` |

## Not probed

- U7, U25 and N5 leave Swift structures without `Equatable` open. The target keeps
  one identity per stored value through copies and run splits (P1, Q1, L2).
  Apply such a structure to all of `abc`, check equality with a mutable copy,
  then add a second key to the middle character of the copy. Record the first
  key's longest range and enumeration ranges, and cast the value back to its type.
  Repeat with the middle character marked first, then add the structure in one
  call across the three runs. The target shares one identity across that addition.
- X4. The target checks the range even when empty for `setAttributes`,
  `addAttributes`, `removeAttribute` and replacement with an attributed string,
  following [MSm]. To test each call separately, use (7, 0) on `abcdef` with
  `k = 1`, setting or adding `k = 2`, removing `k` or inserting attributed
  `X`. Record the text and attributes if the call returns.
- N1 reads the split pair through Swift `string`. The target compares the UTF-16
  units of that string for Q1. To check whether equality distinguishes an isolated
  surrogate from U+FFFD, take the leading half of U+1F600 in plain attributed text
  and compare it with `NSAttributedString(string: "\u{FFFD}")` using `isEqual(to:)`.
- N6 exercises the inherited `NSObject.init()` through a subclass with its own storage.
  The target initializes empty base storage. Reading `length` and `string` in a subclass
  that calls `super.init()` without overriding either would test that choice.
- The target lets attribute equality read the previous runs during an edit. Record the
  effective range at 0 in an equality callback while changing the second unit of a two-unit run.
- During reverse enumeration, delete each handed range through a second `mutableString`
  view and record the ranges and final length. The target resumes in the untouched prefix.
- For a mutable subclass with separate backing storage, add an attribute and insert text
  through the view. The target routes those edits through the two M1 primitives. Record
  the backing text and attributes after each edit.

## What the oracle's build refused

- `NSMutableAttributedString:Sendable` (compile probe
  `compile_NSMutableAttributedString_conforms_sendable`, removed with its `api-docs` entry). The
  oracle's first run reported a build error at the use of `NSMutableAttributedString.self` as a
  `Sendable` type: the conformance of `NSAttributedString` to `Sendable` is marked unavailable on
  iOS, and the subclass inherits that. So neither class is `Sendable` on iOS, whatever [MS] lists;
  `SendableMetatype` of the mutable class built (its golden).

## Ends the process

The pages say X1 to X5 raise an Objective-C exception. A Swift probe cannot catch
one, so what a probe can record of such a call is that the process ended (the result `TRAP`),
never a message. For each precondition the probes come in pairs that bound it, the last input
that returns and the first that does not (`nashi-spec-author.md` R66); the first of each pair is an
ordinary value probe, the second a probe of one call. With `len` 6 (`"abcdef"`):

| Precondition | Returns (documented or expected) | Ends the process (documented) | Open, record which |
|---|---|---|---|
| X1 index within the string | index 5 | index 7 | index 6 (`len` itself; A1 says "within", X1 says "beyond the end"); index 0 of an empty string; index -1 |
| X2 index and `rangeLimit` | index 5, limit location 0, length 6 | limit location 0, length 7 | limit location 6, length 0 with index 5; index 6 |
| X3 substring range | location 6, length 0 (S3) | location 6, length 1; location 0, length 7 | location 7, length 0 |
| X4 range of a changing member | location 0, length 6 | location 0, length 7 for each of the seven members | location 6, length 0 for the four attribute members (U32); location 7, length 0 |
| X5 insertion index | index 6 (U28) | index 7 | index -1 |
| U17 enumeration range | location 0, length 6 | (none documented) | location 0, length 7; location 7, length 0 |

A range whose location is `NSNotFound`, and one whose location plus length overflows `Int`, are
further inputs of X3 and X4 with a small cost; each is one call on a six-character string.

The cells of the column "Open" that ended the oracle's process are listed under "Ended the
process"; the others returned, and their goldens hold what they returned.

## Ended the process

Each case below ended the oracle host's process on the area's first run, with an uncaught
Objective-C exception (`NSRangeException` for all but one, `NSInvalidArgumentException` for the
deletion) (`nashi-probe-author.md` R64, `nashi-spec-author.md` R66). The probe was removed; the
precondition is stated as a property of the receiver and the inputs, and the probes named bound the
case. In X1, X2 and U17 the receiver is `NSAttributedString(string: "abcdef", attributes: [k: 1])`,
an immutable string of length 6 with one attribute over the whole of it; in X3 to X5 it is the plain
string `"abcdef"` (immutable for X3, `NSMutableAttributedString` for X4 and X5). Each bounding probe
builds the same receiver and stops one step short of the removed call by changing only the index or
range. The six bounding probes added after the first run (`x1_attributes_index5`,
`x1_attribute_index5`, `x1_attributes_index0`, `x2_index5_limit_whole`, `x4_replace_at_end_empty`,
`x5_insert_index0`) have their goldens in `conformance/goldens/Foundation/NSAttributedString/`.

- X1. `attributes(at: 6, effectiveRange: nil)` (probe `x1_attributes_at_length`, removed) and
  `attribute(k, at: 6, effectiveRange: nil)` (probe `x1_attribute_at_length`, removed).
  For a non-empty receiver the index must be less than the length.
  Bounded by `x1_attributes_index5` and `x1_attribute_index5` (index 5).
  `x1_attributes_empty_index0` returned a dictionary with zero entries at index 0 of
  an empty string with a nil range pointer. Both lookups also returned with a
  non-nil pointer (`u14_empty_text_pointer_*`).
- X1. `attributes(at: -1, effectiveRange: nil)` (probe `x1_attributes_index_minus1`, removed).
  Precondition: the index is not negative. Bounded by `x1_attributes_index0` (index 0).
- X2. `attributes(at: 6, longestEffectiveRange:in: (0, 6))` (probe `x2_index_at_length`,
  removed). Precondition: the index is less than the length of the receiver. Bounded by
  `x2_index5_limit_whole` (index 5, the same limit); `x2_limit_empty_at_end` (index 5 with the
  limit (6, 0)) returned.
- X3. `attributedSubstring(from: (7, 0))` (probe `x3_substring_beyond_empty`, removed).
  Precondition: the location of the range is not beyond the length, even when the range is
  empty. Bounded by `s3_substring_empty_at_end` (the range (6, 0)).
- X4. `deleteCharacters(in: (7, 0))` (probe `x4_delete_beyond_empty`, removed) and
  `replaceCharacters(in: (7, 0), with: "X")` (probe `x4_replace_beyond_empty`, removed).
  For deletion and replacement with a Swift `String`, the range must start at or
  before the end even when empty. At (6, 0), deletion left `abcdef`
  (`x4_delete_at_end_empty`) and replacement gave `abcdefX` (`x4_replace_at_end_empty`).
  The X4 oracle answers above cover `addAttribute`. See "Not probed" for the other
  four edits, including replacement with an attributed string.
- X5. `insert("X", at: -1)` (probe `x5_insert_minus1`, removed). Precondition: the index is not
  negative. Bounded by `x5_insert_index0` (index 0) and `u28_insert_at_length` (index equal to the
  length).
- U17. `enumerateAttributes(in: (0, 7))` (probe `u17_enumerate_beyond_end`, removed).
  Precondition: the range ends at or before the length when it is not empty. Bounded by
  `u17_enumerate_whole` (the range (0, 6)); the empty ranges (6, 0) and (7, 0)
  (`u17_enumerate_at_end_empty`, `u17_enumerate_beyond_empty`) returned.

## Linux results

On 2026-12-08, `make conform FILTER=Foundation/NSAttributedString` against the
toolchain's Foundation [SCF] reported 306 of 321 public probes passing. The first
target build lacked `NSRangePointer` for the four compile probes above. The alias
now has an entry under `Foundation/NSIndexSet` in `api-docs/Foundation.json`,
covered by `Foundation/NSIndexSet/compile_typealias_NSRangePointer`. The target
also freezes `EnumerationOptions` so that clients can use its single `UInt`
across the module boundary.

With the area listed in `conformance/TARGET_AREAS.txt`, the Nashi target passed
the original 321 probes, including the four compile probes that name `NSRangePointer`.
After the oracle recorded ten more probes for U13, U14, U24, U26 and U29,
`make conform FILTER=Foundation/NSAttributedString` reported
`Foundation/NSAttributedString: public 331/331 PASS` against the Nashi target.
With the eleven N1–N6 probes and `x4_add_negative_empty`, the same command
reported `Foundation/NSAttributedString: public 343/343 PASS` against the Nashi
target. This run includes the mutable substring of an immutable receiver (N1)
and the subclass that supplies one-unit effective ranges (N6).

## A domain to be recorded whole

No member of this area answers with one datum per point of a domain that no rule generates
(`nashi-probe-author.md` R68): there is no table of codes or names here. The nearest thing is
`description` (U26), whose format is one rule to be found from a handful of inputs, not a table.

## Archiving

Added 2026-12-14 for the item whose goal is that both classes archive and unarchive with
`NSKeyedArchiver` as iOS does. No oracle run has recorded any W item yet: everything below is
documented behavior, a hypothesis to be confirmed, or an open question, and nothing here is an
oracle answer.

### What the pages say

- WD1. Both classes conform to `NSCoding` and `NSSecureCoding` ([AS], [MS], "Conforms To"). The
  page of `init(coder:)` ([ASc], fetched again 2026-12-14) gives only the declaration
  `init?(coder: NSCoder)`, with no abstract and no discussion. Neither class has a page of its own
  for `encode(with:)` or `supportsSecureCoding`; both members come from the protocol pages
  ([NSC], [SC]).
- WD2. By [SC], a class that adopts secure coding answers `true` from `supportsSecureCoding`, and
  a class whose `init(coder:)` decodes contained objects does so naming the classes it expects.
  A subclass that keeps its superclass's `init(coder:)` adopts secure coding without more work.
- WD3. No page states the keys, the value types or the order of the values that an attributed
  string writes, nor which attribute value classes a secure decode accepts without being named.
  The archive's outer form (`$archiver`, `$version`, `$top`, `$objects`, class dictionaries with
  `$classname` and `$classes`) is that of every keyed archive and is in [NSC] ("A", "Y").

### A hypothesis from Apple's official OSS

[SCF] is the corelibs source of Foundation for Linux. It is not evidence of what iOS writes; the
probes below are built so that each of its choices can be confirmed or refuted. In its keyed
`encode(with:)`:

- H1. The text is written first, as a string object under the key `NSString`.
- H2. An empty attributed string writes nothing more.
- H3. A non-empty one whose first run covers the whole text writes that run's attribute
  dictionary under `NSAttributes` (a dictionary, possibly with no entries) and nothing else.
- H4. Otherwise it walks the runs from index 0 by the plain effective range (A1). It writes under
  `NSAttributes` an array of the distinct dictionaries in order of first appearance, and under
  `NSAttributeInfo` a data object. For each run in order the data holds two unsigned integers:
  the run's length, then the position in the array of its dictionary. Each integer is a base-128
  number, least significant group of seven bits first, with the high bit set on every byte but
  the last (so 130 is the bytes 130, 1).
- H5. `supportsSecureCoding` is `true`. Its decoder reads `NSString` as a string, and in secure
  mode allows for `NSAttributes` the classes `NSNumber`, `NSArray`, `NSDictionary`, `NSURL`
  and `NSString`, plus the classes the unarchiver was asked for. If the info data is absent,
  `NSAttributes` must be a dictionary applied to the whole text; if present, an array.
  Decoding of a mutable attributed string goes through the same reader.

Because H4 uses the plain effective range, whether two adjacent runs with equal dictionaries are
written as one depends on A2's history; the W probes therefore build every multi-run string with
`setAttributes(_:range:)` over disjoint ranges of a fresh mutable string, or say otherwise.

### Unspecified: confirm with a probe

Common inputs: `k` is `NSAttributedString.Key("w.k")`, `j` is `NSAttributedString.Key("w.j")`.
"Archive" means `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding:)` with the
flag stated (`false` where none is stated); "record the archive" means, by the means of
observation of [NSC]: the `$top` keys, the number of `$objects`, and for each element of
`$objects` in order its kind (string, number with its value, data with its bytes, dictionary with
its keys sorted and for each key whether the value is a reference, a string, or a number with its
value, array with its count), and for each class dictionary `$classname` and `$classes`. The
root object dictionary (the one `$top`'s `root` refers to) is recorded with its keys sorted and,
for each key, the kind of the object its reference reaches. The data under `NSAttributeInfo`, if
present, is recorded whole as a list of bytes (its size is bounded by the run count).

- W1. The empty string, archived as `NSAttributedString(string: "")` and as
  `NSMutableAttributedString(string: "")`, insecure and secure. Record the archive. Open: whether
  the root dictionary has only `NSString` (H2), also `NSAttributes` (an empty dictionary or an
  empty array), or other keys; whether the text is stored as a reference to a string leaf `""`,
  or as an `NSMutableString` or `NSString` object with a class dictionary.
- W2. `"abc"` with no attributes (both classes). Open: whether `NSAttributes` is present with an
  empty dictionary (H3), absent, or an array; whether `NSAttributeInfo` is present.
- W3. One run: `NSAttributedString(string: "abc", attributes: [k: 1])` and the same with the
  mutable class. Open: whether `NSAttributes` refers to a dictionary object (H3) whose keys are
  the raw value `"w.k"` as a string leaf and whose value is the number 1, or to an array of one
  dictionary with an info data `[3, 0]`; the order of the root's referenced objects in
  `$objects` (text first or attributes first).
- W4. Several runs with distinct dictionaries: `"abcdef"` with `[k: 1]` on (0, 2), `[k: 2]` on
  (2, 3) and `[k: 3, j: "v"]` on (5, 1). Open: whether `NSAttributes` is an array of three
  dictionaries in run order and the info bytes are `[2, 0, 3, 1, 1, 2]` (H4), or some other
  layout (one entry per character, run starts in place of lengths, other key names).
- W5. A dictionary that repeats: `"abcdef"` with `[k: 1]` on (0, 2), `[k: 2]` on (2, 2) and
  `[k: 1]` on (4, 2). Open: whether the array holds two dictionaries and the bytes are
  `[2, 0, 2, 1, 2, 0]` (H4), or three dictionaries with `[2, 0, 2, 1, 2, 2]`; and whether the
  two `[k: 1]` values are one object or two in `$objects`.
- W6. Runs without attributes: `"abcdef"` with `[k: 1]` on (2, 2) only, and with `[k: 1]` on
  (0, 3) only. Open: whether the attribute-free runs are written as an empty dictionary in the
  array (H4) and so take a slot, or are left out with other info bytes.
- W7. Long runs: a text of 200 `"a"` with `[k: 1]` on (0, 130) and `[k: 2]` on (130, 70), and a
  text of 20000 `"a"` with `[k: 1]` on (0, 16500) and `[k: 2]` on the rest. Open: whether the
  lengths are written as in H4 (`[130, 1, 0, 70, 1]`; 16500 as `[244, 128, 1]`) or in another
  integer form (fixed width, most significant group first).
- W8. Class names. For the archives of W3 of both classes: the `$classname` and `$classes` of the
  root (expected `NSAttributedString`, `NSObject` and `NSMutableAttributedString`,
  `NSAttributedString`, `NSObject`, not documented), and the class dictionaries of the text, the
  attribute dictionary or array, and the data (`NSString` or `NSMutableString`, `NSDictionary`
  or `NSMutableDictionary`, `NSArray` or `NSMutableArray`, `NSData` or `NSMutableData`). Open:
  which of each pair, and whether the two classes differ in anything but the root class.
- W9. Kinds of text and value: the text `"é😀a"` (four UTF-16 units) with `[k: 1]` on the first
  unit and the surrogate pair as a second run of `[k: 2]`; values of the kinds `String` `"v"`,
  `Int` 7, `Double` 1.5, `[Int]` `[1, 2]`, `[String: Int]` `["x": 1]`, `URL`
  `https://example.com/a` and `Date(timeIntervalSinceReferenceDate: 0)`, each alone as `[k: value]`
  over `"ab"`. Open: whether run lengths count UTF-16 units (the pair as 2) or characters, and how
  each value appears in `$objects` (leaf, or object with a class).
- W10. Calls made by `encode(with:)` on a recording coder (the `RecordingCoder` of [NSC] Y10a,
  keyed, not requiring secure coding) for the inputs of W1, W2, W3, W4 and the mutable W3. Record
  each call in order: the method, the key, and for an object which of `NSString`, `NSArray`,
  `NSDictionary`, `NSData`, other, `nil`. Open: the order (H1 then H3 or H4, `NSAttributes`
  before `NSAttributeInfo`), whether the text goes through `encode(_:forKey:)` as an object or
  through bytes, and whether the mutable class makes the same calls.
- W11. Secure coding: `NSAttributedString.supportsSecureCoding` and
  `NSMutableAttributedString.supportsSecureCoding` (WD2 says `true`); whether the archives of W1
  to W4 made with `requiringSecureCoding: true` are equal bytes to those made with `false`.
- W12. Round trip. For each input of W1 to W7 and W9, archive securely and read with
  `NSKeyedUnarchiver.unarchivedObject(ofClass: NSAttributedString.self, from:)`. Record: whether
  it threw (domain and code), whether the result is `nil`, `string`, `length`, the runs by the
  longest effective range with their attributes sorted by raw value (values recorded by kind and
  value), `isEqual(to:)` with the original, and `isKind(of: NSMutableAttributedString.self)` of
  the result. The same for the mutable archives, read with `ofClass:
  NSMutableAttributedString.self` and with `ofClass: NSAttributedString.self` (by [NSC] a subclass
  passes); and an immutable archive read with `ofClass: NSMutableAttributedString.self`. Open:
  whether the class of the result follows the archive's class name, and whether a value of the
  `Int` 7 comes back with the `objCType` it had.
- W13. Classes a secure decode accepts without being named. Each value of W9, and a value of the
  probe's own class adopting `NSSecureCoding`, alone as `[k: value]` over `"ab"`, archived
  securely and read with `unarchivedObject(ofClass: NSAttributedString.self, from:)`, then with
  `unarchivedObject(ofClasses: [NSAttributedString.self, <the value's class>], from:)`. Open, for
  each value: whether the first read decodes it, returns `nil`, or throws (domain and code); H5
  says the date and the probe's class fail and the others pass. Also: whether a value class
  failing makes the whole result fail or only drops that attribute.
- W14. Values that are not secure: a value of the probe's own class that adopts only `NSCoding`.
  Record: whether the archive with `requiringSecureCoding: true` throws (domain and code), and
  whether it succeeds with `false`; then whether that archive reads with a secure
  `unarchivedObject(ofClasses: [NSAttributedString.self, <the class>], from:)` and with an
  unarchiver made by `init(forReadingFrom:)` with `requiresSecureCoding` set to `false` and
  `decodeObject(forKey: NSKeyedArchiveRootObjectKey)`, recording the value's decoded state.
- W15. Graphs. An `NSArray` of the same attributed string twice and of an equal second one, read
  with `ofClasses: [NSArray.self, NSAttributedString.self]`: whether the first two come back as
  one object (`===`) and the third as another; an attributed string as the value of an attribute
  of another one, read with the same two classes named and with `NSAttributedString` alone.

### Not probed

- Unkeyed coding: iOS gives no public sequential archiver for a probe to pass, so a call of
  `encode(with:)` on a coder that does not allow keyed coding has no input. [SCF] ends the process
  there; nothing is known of iOS.
- Archives the class did not write: an `NSAttributeInfo` whose lengths add up to less or more than
  the text, a slot past the end of the array, an `NSAttributes` of the wrong kind, a missing
  `NSString`. The inputs that would settle each are an archive of W4 with one byte of the data or
  one value of the root dictionary replaced, read securely; recording whether it threw, the
  domain and code, or the result's runs.
- Attribute dictionaries whose keys are not strings: `NSAttributedString.Key` is a string type, so
  no Swift call makes one.

### Notes for the probe author (archiving)

- Name the probes `w1_` to `w15_` after the item. Each W item has at least one public probe and
  a holdout twin that observes the same case with other inputs (another text, other values, other
  run lengths), per `nashi-probe-author.md` R60. W7's twin uses other lengths on each side of 128
  and of 16384.
- Follow the means of observation of [NSC]: never record the archive's bytes whole, record class
  of decoded objects only through `isKind(of:)` or `is` of a public class, and record a number as
  its value and `objCType`. A dictionary is recorded with its keys sorted.
- The probe's own coding classes inherit from `NSObject`; set a fixed class name on the archiver
  with the instance method `setClassName(_:for:)` where a name of the probe's class would appear
  in a recorded archive, as [NSC] does.

### Probe coverage

- W3's ordered object tables also cover W8 for both concrete inputs. The tables record the
  class dictionaries alongside the objects that reference them.
- W12 records ordinary and secure reconstruction separately from archive layout. W13 separates the
  implicit and explicit allowlists so an unsuccessful read in one case cannot hide the other.
  W14 likewise separates the secure write and both read modes.
- The archiving probes in the holdout set cover the same W behaviors as the public set,
  varying text, run lengths, attribute keys, or payloads where the behavior allows it.
  The empty string and the secure-coding class properties have fixed inputs.

### Linux results

None yet for the W items.

## Boundaries and interactions of each symbol

Where the three kinds of case of PROMPT.md §7.6 step 4 lie for each symbol; the names are probe
names of `conformance/probes/Foundation/NSAttributedString/` without the `.swift`, and a bare
item (`u27`) means every probe whose name begins with it.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `NSAttributedString` (the class), `:NSObjectProtocol` | `c4_immutable_class`, `c5_not_nsstring` | `c1_init_string_empty` | `u23`, `u25_copy_immutable_identity` |
| `:CustomStringConvertible`, `:CustomDebugStringConvertible` | `u26_description_plain`, `u26_debug_description_plain` | `u26_description_empty` | `u26_description_two_stretches`, `u26_description_two_keys`, `u26_description_mutable`, `n4` |
| `init(string:)` | `c1_init_string_cells`, `c1_init_string_text` | `c1_init_string_empty`, `u1_length_surrogate_pair` | `u2_nil_empty_plain` |
| `init(string:attributes:)` | `c2_init_attributes_cells`, `c2_init_attributes_longest` | `c2_init_attributes_one_char`, `u3` | `u2` |
| `init(attributedString:)` | `c3_init_attributed_cells` | `c3_init_attributed_empty` | `c3_init_attributed_isequal`, `u4` |
| `init(coder:)`, `:NSCoding`, `:NSSecureCoding` (both classes) | `w1`, `w2`, `w3`, `w4`, `w8`, `w10` | `w1` (the empty string), `w6`, `w7`, `w11` | `w5`, `w9`, `w12` to `w15` |
| `:CVarArg` (both classes) | compile probe only: no page gives `CVarArg` a behavior for this class | | |
| `string` | `s1_string_ignores_attributes` | `c1_init_string_empty` | `s1_string_after_change`, `u5`, `u35_string_follows_at_once` |
| `length` | `s2_length_ascii` | `c1_init_string_empty`, `u1_length_combining` | `s2_length_after_append`, `u1_index_unit` |
| `attributedSubstring(from:)` | `s3_substring_middle` | `s3_substring_empty_at_end`, `s3_substring_empty_inside`, `u1_substring_splits_pair`, `n1_substring_surrogate_split` | `u6`, `n1_substring_immutable_class` |
| `attributes(at:effectiveRange:)` | `a1_attributes_two_names`, `a2_range_one_add` | `a1_attributes_last_index`, `a1_attributes_index0`, `x1_attributes_index5`, `x1_attributes_index0`, `x1_attributes_empty_index0` | `u9`, `u14`, `u37`, `u34_remove_effective_range` |
| `attribute(_:at:effectiveRange:)` | `a4_attribute_present`, `a5_range_present` | `a4_attribute_absent_index`, `x1_attribute_index5` | `a6_walk_effective`, `u10_absent_effective_range`, `n2` |
| `attributes(at:longestEffectiveRange:in:)` | `l1_longest_clipped`, `l1_longest_dictionary` | `l1_longest_last_index`, `u13`, `x2` | `l4_walk_longest`, `u12`, `u34_remove_joins_longest` |
| `attribute(_:at:longestEffectiveRange:in:)` | `l2_attribute_longest_present` | `l2_attribute_longest_clipped`, `l2_attribute_longest_absent_start` | `u12`, `u10_absent_longest_range`, `u11`, `n6_subclass_effective_ranges` |
| `enumerateAttribute(_:in:options:using:)` | `e2_attribute_values` | `u16_empty_string`, `u17_enumerate_beyond_empty` | `u15`, `u19_attribute_ignores_other_names`, `u20_cut_attribute`, `e3_reverse_attribute`, `n6_subclass_effective_ranges` |
| `enumerateAttributes(in:options:using:)` | `e1_attributes_three_stretches` | `u16_empty_range_inside`, `u17_enumerate_whole`, `u17_enumerate_at_end_empty` | `e4_change_attributes_inside`, `u21`, `u18_reverse_stop_first` |
| `isEqual(to:)`, `:Equatable`, `:Hashable` (both classes) | `q1_equal_same_content`, `u24_hash_equal_strings` | `q1_both_empty`, `n3` | `u22`, `u23_double_equals`, `u24_hash_with_without_attribute`, `n5` |
| `:NSCopying`, `:NSMutableCopying` (both classes) | `u25_mutable_copy_class`, `u25_copy_mutable_class` | `u3_empty_with_attributes_mutable_copy` | `u25_copy_mutable_independent`, `u25_mutable_copy_independent` |
| `Key`, `init(_:)`, `init(rawValue:)`, `rawValue`, `:Equatable`, `:Hashable`, `:RawRepresentable` | `k1` | `k2_raw_value_unicode`, `u38_empty_key`, `u38_normalization`, `u38_case` | `u38_init_vs_rawvalue_equal`, `u41`, `u40`, `u39` |
| `Key:Sendable`, `Key:SendableMetatype`, the same two of `EnumerationOptions`, `EnumerationOptions:BitwiseCopyable`, `NSMutableAttributedString:SendableMetatype` | compile probe only: no behavior beyond the conformance | | |
| `EnumerationOptions`, `reverse`, `longestEffectiveRangeNotRequired`, `init(rawValue:)`, `rawValue`, `:OptionSet`, `:SetAlgebra`, `:ExpressibleByArrayLiteral`, `:Equatable`, `:RawRepresentable` | `o1_contains`, `o1_union` | `o1_empty`, `u30` | `e3_reverse_attributes`, `u19_not_required_attribute` |
| `NSMutableAttributedString` (the class) | `c1_mutable_init_string_cells`, `c2_mutable_init_attributes`, `c3_mutable_init_attributed` | `u27_into_empty` | `u22_immutable_vs_mutable`, `u6_substring_class` |
| `mutableString` | `m9_mutable_string_text` | `u35_mutable_string_set_empty` | `m9_mutable_string_append`, `m9_mutable_string_keeps_attributes`, `u35` |
| `replaceCharacters(in:with:)` (a `String`) | `m2_replace_takes_first`, `m2_replace_outside_kept` | `u27`, `x4_replace_at_end_empty` | `u21_replace_longer`, `u3` |
| `replaceCharacters(in:with:)` (an `NSAttributedString`) | `m7_replace_attributed` | `m7_replace_attributed_empty_range` | `u28_replace_plain_inside` |
| `deleteCharacters(in:)` | `m6_delete_middle`, `m6_delete_first` | `m6_delete_all`, `x4_delete_at_end_empty` | `u21_delete_handed_range`, `u21_delete_handed_string` |
| `setAttributes(_:range:)` | `m3_set_replaces`, `m3_set_whole` | `m3_set_empty_dictionary`, `u31`, `u32_set_empty_range_inside`, `u32_set_empty_range_at_end` | `u22_history_set_vs_add`, `u41_attributes_one_entry`, `x4_whole_range_returns` |
| `addAttribute(_:value:range:)` | `m4_add_one`, `m4_add_whole` | `u32_add_empty_range_inside`, `u32_add_empty_range_at_end`, `x4_add_beyond_empty`, `x4_add_negative_empty` | `u33_add_overwrites`, `u33_add_keeps_other`, `u7`, `u11`, `n2` |
| `addAttributes(_:range:)` | `m4_add_dictionary` | `u33_add_empty_dictionary`, `u32_add_dictionary_empty_range`, `u32_add_dictionary_empty_range_at_end` | `e4_change_attributes_inside` (through `addAttribute`), `u33` |
| `removeAttribute(_:range:)` | `m5_remove_middle`, `m5_remove_keeps_others` | `u32_remove_empty_range_inside`, `u32_remove_empty_range_at_end`, `u34_remove_absent_name` | `u34_remove_joins_longest`, `u25_mutable_copy_independent` |
| `append(_:)` | `m8_append` | `u28_append_empty` | `u29_append_self`, `m8_append_longest_join`, `u28_append_plain` |
| `insert(_:at:)` | `m8_insert_middle` | `m8_insert_at_start`, `u28_insert_at_length`, `x5_insert_index0` | `u29_insert_self`, `u28_insert_plain_inside` |
| `setAttributedString(_:)` | `m8_set_attributed_string` | `u28_set_empty` | `m8_set_attributed_string` (the receiver's own attributes are gone) |
| `beginEditing()`, `endEditing()` | `m10_begin_end` | `m10_begin_end_empty`, `u36_end_without_begin` | `u36_visible_before_end`, `u36_nested` |

## Probes

What the probe files of the area hold; nothing here is a statement about Apple's behavior.

- Public probes are in `conformance/probes/Foundation/NSAttributedString/`: the 72 compile probes
  the `api-docs` entries name, and 271 probes of the items above. Each probe's name begins with
  the item it observes in lower case (`c1_`, `u27_`); the enumeration probes `e3_reverse_*` also
  observe U18 and `e3_default_joins_*` U19. By group: C (16), S (8), A (13), L (10), E (13),
  Q (6), M (26), K (7), O (4), U (145), N (11) and X (12). Every item of "Unspecified" has at least one
  public probe whose inputs make the answers it leaves open differ (`nashi-probe-author.md` R59).
  The compile probe of `NSMutableAttributedString:Sendable` and nine probes of single calls were
  removed after the oracle's first run ("What the oracle's build refused", "Ended the process").
  Items without a probe of their own: L3 (bounded by `l1_longest_last_index` and the `x2_` probes),
  M1 (the primitives are observed through M2 and M3), M11 (no probe changes a value after setting
  it), P1 (observed through U25), Q2 (through U23), O2 (through U30) and X6 (no Swift call can pass
  `nil`).
- "Ends the process": each cell of the column "Open, record which" that returned on the
  oracle's first run has a probe that holds that one call: `x1_attributes_empty_index0`,
  `x2_limit_empty_at_end`, `x4_add_beyond_empty`, `x4_delete_at_end_empty`, the four
  `u32_*_at_end` probes, `u17_enumerate_at_end_empty` and `u17_enumerate_beyond_empty`; so do
  the other calls that may end the process, `u13_limit_*`, `u14_empty_text_pointer_*`, `u36_end_without_begin` and
  `u1_substring_splits_pair`. The cells that ended the process have no probe now; "Ended the
  process" names the removed probes and the probes that bound each case (`x1_attributes_index5`,
  `x1_attribute_index5`, `x1_attributes_index0`, `x2_index5_limit_whole`,
  `x4_replace_at_end_empty`, `x5_insert_index0` were added for that). The column "Returns" is
  held by `a1_attributes_last_index`, `l1_longest_last_index`, `s3_substring_empty_at_end`,
  `x4_whole_range_returns`, `u28_insert_at_length` and `u17_enumerate_whole`. The cells of the
  column "Ends the process (documented)" have no probe: the pages say each raises, and a probe
  of one would only end the host's process; the inputs `NSNotFound` and an overflowing range
  have none either.
- Before the archiving additions, the holdout in `conformance/holdout/Foundation/NSAttributedString/`
  held 82 probes (20.3% of 403): 14 compile probes that reach a declaration in another form than its public compile
  probe (a direct call in place of a function reference), and 68 probes of the groups C (4),
  S (2), A (4), L (3), E (5), Q (2), M (13), K (1), O (1) and U (33). Each holdout probe has a
  public probe that observes the same case of the same item with other inputs
  (`nashi-probe-author.md` R60); no item and no case is observed by the holdout alone, and
  no call that may end the process is in the holdout. The holdout has no probe of A3, A5, C4,
  C5, E4, K2, K3, S1, U2, U5, U7, U13, U14, U16, U17, U29, U39, U40 or of X1 to X5: those have
  public probes only.

## Notes for the probe author

- Use only keys made by `NSAttributedString.Key("...")` with made-up raw values and only values
  of Foundation and Swift types (the W items also use the probe's own coding classes); name no
  archiver outside the W probes, no key-value coding, no key constant, no UIKit type.
- A2 and A5 make the plain effective range depend on history. A probe that records one fixes
  the exact sequence of calls that built the string, and a probe that needs a range that does
  not depend on history asks for the longest effective range.
- Record a hash only as a comparison of two hashes, and a dictionary of attributes as its
  entries sorted by raw value, never in iteration order.
- The inherited initializers on `NSMutableAttributedString` (three calls) belong in its compile
  probe (see "Decisions taken from the pages").
- [SCF] declares `addAttributes(_:range:)` without the default value the page gives, so a
  compile probe that omits the first argument is expected to be the kind of probe a baseline
  area lists as failing on Linux; write it as the page declares it all the same.

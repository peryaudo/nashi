<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSString

Spec memo for the classes `NSString` and `NSMutableString` (creation, length and UTF-16 code
units, comparing and searching with options, substrings, case, dividing and trimming, replacing,
composed character sequences, numeric values, encodings and `data(using:)`, paths and
extensions, mutation), for the option constants of `NSString.CompareOptions` and eleven encoding
constants, for `NSRange` with its six functions and `NSNotFound`, and for the bridging between
`String` and `NSString` (PROMPT.md §7.6 step 2). Every statement under "Documented behavior" is
an own-words summary of the cited source; nothing is quoted. "Unspecified" marks what the sources
do not say; each such item states the inputs that make the open answers differ and the value
that tells them apart. An earlier run of this area reached the oracle in cycle 47 and was then
reverted, probes and goldens with it. What that run observed is cited as [Or47] and only where
it decides something the pages cannot: the build of K8, the two calls under "Ended the process",
and the documented statements the simulator contradicted, each marked "Contradicted" in place
(D24, D28, D33, D41 to D44, D52; RULEBOOK R2, R63). Every contradicted statement is still an
item to observe again: the goldens of the next run decide, not this memo.

This is a baseline area (PROMPT_AMENDMENTS item 24, RULEBOOK R61): its line of `BACKLOG.md`
carries the flag `baseline`, so the unit is this memo, the `api-docs` entries, the probes,
and their goldens, and nothing under `Sources/`.

The reference pages are uneven. The path members come with tables of examples; the searching and
comparing members name their options and say which shorter member forwards to which longer one;
the numeric members give the overflow value and the value for text that is not a number. What
the pages leave open is mostly at the edges: which order `compare(_:)` gives when no locale is
passed, whether a search treats canonically equivalent sequences as equal (the reference page
and the archived guide disagree), what the raw values of the encoding constants are, what
`data(using:)` writes for the UTF-16 and UTF-32 encodings, what the path members do with empty
strings, doubled separators and a leading dot, what the numeric members accept beyond plain
decimal digits, and nearly everything about the bridge. These are listed below.

## Sources

Fetched 2026-12-01, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the three archived guide articles were read
as the HTML pages named; the three files of Apple's open-source repository were read at the URLs
named. The exact URL of each symbol is in `api-docs/Foundation.json` under `url`. `NS/` stands
for `https://developer.apple.com/documentation/foundation/nsstring/`, `MS/` for
`https://developer.apple.com/documentation/foundation/nsmutablestring/`, `F/` for
`https://developer.apple.com/documentation/foundation/`.

| Tag | Source |
|---|---|
| [S] | https://developer.apple.com/documentation/foundation/nsstring (overview: UTF-16 code units, byte order of UTF-16 input, class cluster, the two primitive members, the lists of members and conformances) |
| [Sinit] | NS/init(), NS/init(string:)-210xa, NS/init(string:)-7xgq7, NS/init(characters:length:), NS/init(utf8string:)-vg2b, NS/init(bytes:length:encoding:), NS/init(data:encoding:), NS/init(cstring:encoding:)-20f9h |
| [Slit] | NS/init(stringliteral:) and the collection page NS/expressiblebystringliteral-implementations |
| [Slen] | NS/length, NS/character(at:), NS/getcharacters(_:range:) |
| [Sbytes] | NS/lengthofbytes(using:), NS/maximumlengthofbytes(using:) |
| [Scmp] | NS/compare(_:), NS/compare(_:options:), NS/compare(_:options:range:), NS/caseinsensitivecompare(_:); NS/compare(_:options:range:locale:) was read only for what a `nil` locale means |
| [Spre] | NS/hasprefix(_:), NS/hassuffix(_:) |
| [Seq] | NS/isequal(to:) |
| [Shash] | NS/hash |
| [Sdesc] | NS/description (a declaration and no text) |
| [Sapp] | NS/appending(_:) |
| [Scase] | NS/lowercased, NS/uppercased, NS/capitalized |
| [Sdiv] | NS/components(separatedby:)-238fy (a string), NS/components(separatedby:)-27x9g (a character set), NS/trimmingcharacters(in:) |
| [Ssub] | NS/substring(from:), NS/substring(to:), NS/substring(with:) |
| [Sfind] | NS/contains(_:), NS/range(of:), NS/range(of:options:), NS/range(of:options:range:); NS/range(of:options:range:locale:) was read only for what it says of an invalid range |
| [Sset] | NS/rangeofcharacter(from:), NS/rangeofcharacter(from:options:), NS/rangeofcharacter(from:options:range:) |
| [Srep] | NS/replacingoccurrences(of:with:), NS/replacingoccurrences(of:with:options:range:), NS/replacingcharacters(in:with:) |
| [Sseq] | NS/rangeofcomposedcharactersequence(at:), NS/rangeofcomposedcharactersequences(for:) |
| [Snum] | NS/doublevalue, NS/floatvalue, NS/intvalue, NS/integervalue, NS/longlongvalue, NS/boolvalue |
| [Senc] | NS/canbeconverted(to:), NS/data(using:), NS/data(using:allowlossyconversion:), NS/fastestencoding, NS/smallestencoding, NS/cstring(using:), NS/utf8string |
| [Spath] | NS/path(withcomponents:), NS/pathcomponents, NS/isabsolutepath, NS/lastpathcomponent, NS/pathextension, NS/appendingpathcomponent(_:), NS/appendingpathextension(_:), NS/deletinglastpathcomponent, NS/deletingpathextension |
| [M] | https://developer.apple.com/documentation/foundation/nsmutablestring (overview, the one added primitive member, the lists of members and conformances) |
| [Mmem] | MS/init(capacity:), MS/append(_:), MS/insert(_:at:), MS/deletecharacters(in:), MS/replacecharacters(in:with:), MS/replaceoccurrences(of:with:options:range:), MS/setstring(_:) |
| [CO] | NS/compareoptions and its pages `caseinsensitive`, `literal`, `backwards`, `anchored`, `numeric`, `diacriticinsensitive`, `widthinsensitive`, `forcedordering`, `regularexpression`, `init(rawvalue:)` |
| [Enc] | F/nsstringencoding (the list of constants) and the pages F/nsasciistringencoding, F/nsutf8stringencoding, F/nsisolatin1stringencoding, F/nsmacosromanstringencoding, F/nsunicodestringencoding, F/nsutf16stringencoding, F/nsutf16bigendianstringencoding, F/nsutf16littleendianstringencoding, F/nsutf32stringencoding, F/nsutf32bigendianstringencoding, F/nsutf32littleendianstringencoding |
| [R] | F/nsrange-swift.typealias and its pages `init()`, `init(location:length:)`, `location`, `length` |
| [Rf] | F/nsmakerange(_:_:), F/nsmaxrange(_:), F/nslocationinrange(_:_:), F/nsequalranges(_:_:), F/nsunionrange(_:_:), F/nsintersectionrange(_:_:) |
| [NF] | F/nsnotfound-4qp9h |
| [U] | F/unichar |
| [CR] | F/comparisonresult |
| [Copy] | F/nscopying, F/nscopying/copy(with:), https://developer.apple.com/documentation/objectivec/nsobject-swift.class/copy() |
| [MCopy] | F/nsmutablecopying, F/nsmutablecopying/mutablecopy(with:), https://developer.apple.com/documentation/objectivec/nsobject-swift.class/mutablecopy() |
| [OEq] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isequal(_:) |
| [OHash] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/hash |
| [ODesc] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/description |
| [Str] | https://developer.apple.com/documentation/swift/string (the section on bridging between `String` and `NSString`) |
| [StrInit] | https://developer.apple.com/documentation/swift/string/init(_:)-5a5lw (a declaration and no text) |
| [WFT] | https://developer.apple.com/documentation/swift/working-with-foundation-types |
| [GSearch] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Strings/Articles/SearchingStrings.html (archived guide, "Searching, Comparing, and Sorting Strings") |
| [GPath] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Strings/Articles/ManipulatingPaths.html (archived guide, "String Representations of File Paths") |
| [GClus] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Strings/Articles/stringsClusters.html (archived guide, "Characters and Grapheme Clusters") |
| [OvlS] | https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/NSString.swift (the Foundation overlay for `NSString` as Apple published it in the Swift repository) |
| [OvlR] | https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/NSRange.swift (the overlay for `NSRange`) |
| [OvlB] | https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/String.swift (the overlay that bridges `String` and `Substring` to `NSString`) |
| [Or47] | Oracle observation: the run of this area in cycle 47, whose public goldens the commits `be7c39f8` and `8d51a40a` recorded and whose rejected probes the commit `2531faa5` names; all were reverted with the unit and are read from the history only |

[OvlS], [OvlR] and [OvlB] are Apple's official open-source repository (PROMPT.md §2.1 item 4).
They are the last published state of an overlay that has since left that repository: they say
how these members were written then, and the simulator's Foundation may have changed since.
Every statement taken from them is therefore repeated under "Unspecified" as an item for the
oracle, and where the simulator disagrees the simulator decides (RULEBOOK R2). The archived
guides date from 2014 and are treated the same way wherever a reference page says otherwise.

## Scope

### The declarations

148 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSString"`:

- 63 members of `NSString`: eight initializers ([Sinit] without `init()`, and `init(stringLiteral:)`
  [Slit]); `lengthOfBytes(using:)`, `maximumLengthOfBytes(using:)`; `compare(_:)`,
  `compare(_:options:)`, `compare(_:options:range:)`, `caseInsensitiveCompare(_:)`,
  `hasPrefix(_:)`, `hasSuffix(_:)`, `isEqual(to:)`, `hash`, `description`; `appending(_:)`;
  `lowercased`, `uppercased`, `capitalized`; the two `components(separatedBy:)`,
  `trimmingCharacters(in:)`; `substring(from:)`, `substring(to:)`, `substring(with:)`;
  `contains(_:)`, the three `range(of:...)`, the three `rangeOfCharacter(from:...)`; the two
  `replacingOccurrences(of:with:...)`, `replacingCharacters(in:with:)`;
  `rangeOfComposedCharacterSequence(at:)`, `rangeOfComposedCharacterSequences(for:)`; the six
  numeric properties [Snum]; `canBeConverted(to:)`, the two `data(using:...)`,
  `fastestEncoding`, `smallestEncoding`, `utf8String`, `cString(using:)`; the nine path members
  [Spath].
- 12 conformances of `NSString` that [S] lists: `CVarArg`, `CustomDebugStringConvertible`,
  `CustomStringConvertible`, `Equatable`, `ExpressibleByExtendedGraphemeClusterLiteral`,
  `ExpressibleByStringLiteral`, `ExpressibleByUnicodeScalarLiteral`, `Hashable`, `NSCoding`,
  `NSMutableCopying`, `NSObjectProtocol`, `NSSecureCoding`.
- `NSMutableString`, kind `class` [M]; its 7 members [Mmem]; and the 15 conformances [M]
  lists: the twelve above, `NSCopying`, `Sendable`, `SendableMetatype`. The entry
  `NSMutableString:Sendable` carries `null` for every platform: the page lists the conformance
  and the compiler does not have it (K8).
- 8 option constants of `NSString.CompareOptions` and its `init(rawValue:)` [CO], and the 8
  conformances [CO] lists: `BitwiseCopyable`, `Equatable`, `ExpressibleByArrayLiteral`,
  `OptionSet`, `RawRepresentable`, `Sendable`, `SendableMetatype`, `SetAlgebra`.
- 11 encoding constants, each a global read-only variable of type `UInt` [Enc].
- `NSRange`: `init()`, `init(location:length:)`, `location`, `length` [R]; the 10 conformances
  [R] lists: `BitwiseCopyable`, `CustomDebugStringConvertible`, `CustomReflectable`,
  `CustomStringConvertible`, `Decodable`, `Encodable`, `Equatable`, `Hashable`, `Sendable`,
  `SendableMetatype`; the six functions [Rf], kind `function`; and `NSNotFound` [NF].
- `String.init(_:)` taking an `NSString` [StrInit].

Eleven entries that this memo also describes were added earlier with
`"area": "Foundation/Bridge"` and no compile probe, and this unit leaves them as they are: the
class `NSString`, `NSString.length`, `NSString.character(at:)`, `NSString.init()`,
`NSString.getCharacters(_:range:)`, the conformance `NSString:NSCopying`, the aliases `NSRange`
and `unichar`, and `_NSRange` with its two fields in their C spelling. Their behavior is stated
here (D1 to D6, D60) and is probed in this area like that of the 148. The types
`NSString.CompareOptions` and `String.CompareOptions` are entries of `Foundation/String`
(by type only); the option constants above are their members.

### Decisions taken from the pages

- [S] gives `NSObject` as the superclass of `NSString` and `NSMutableString` as its subclass.
  Both classes are available from iOS 2.0; `contains(_:)`, `init(stringLiteral:)`, the
  `init(string:)` that takes an `NSString`, and `String.init(_:)` are listed from iOS 8.0.
- Every member that takes or returns text is declared with `String`, not `NSString`: the
  argument of `compare(_:)`, `range(of:)`, `appending(_:)`, `append(_:)`, the result of
  `substring(from:)`, `lowercased`, `components(separatedBy:)` (an array of `String`), and so
  on. Only the second `init(string:)` takes an `NSString`, and [OvlS] writes it as a call of the
  first after `as String`.
- An encoding is a `UInt` everywhere in this area (`encoding: UInt`, `using: UInt`, the result of
  `fastestEncoding`). The page of the alias `NSStringEncoding` has no Swift declaration and gets
  no entry. The type `String.Encoding` belongs to `Foundation/String`; its `rawValue` is used
  here only as a second spelling of a constant (E1).
- The pages of `compare(_:options:)`, `compare(_:options:range:)`, `range(of:options:)`,
  `range(of:options:range:)`, `rangeOfCharacter(from:options:)`,
  `rangeOfCharacter(from:options:range:)`, `replacingOccurrences(of:with:options:range:)` and
  `replaceOccurrences(of:with:options:range:)` declare the options parameter with the default
  value `[]`. The entries keep the default (K2).
- [M] lists `Sendable` and `SendableMetatype` for `NSMutableString`; [S] does not list them for
  `NSString`. The oracle's build rejected `NSMutableString` where `Sendable` is required
  [Or47] (K8). PROMPT.md §7.5 item 2 has `api-docs` follow the diagnostic: the entry stays,
  because the page lists it, and says through a `null` availability that no platform has it,
  which is how `tools/api-coverage` reads an entry that is not current. It gets no compile
  probe, since what it would reference does not build.
- The availability of every entry is the one its page states, unchanged. Most pages give Mac
  Catalyst 13.0; eleven members whose pages give macOS 10.5 give Mac Catalyst 13.1, as does
  `contains(_:)`; and the pages of `init(stringLiteral:)`, of the `init(string:)` that takes an
  `NSString`, and of `String.init(_:)` give Mac Catalyst 8.0 beside iOS 8.0. None of this is
  corrected here: no other source states an availability.
- Two pairs of entries share a `name` and differ in `declaration` and `url`: the two
  `NSString.init(string:)` and the two `NSString.components(separatedBy:)`. `api-docs` tells
  overloads apart that way in every module (`tools/api-docs-merge`).
- `init(utf8String:)`, `init(bytes:length:encoding:)`, `init(data:encoding:)` and
  `init(cString:encoding:)` are failable; `init(characters:length:)`, both `init(string:)` and
  `init(stringLiteral:)` are not. `appendingPathExtension(_:)` returns an optional `String`;
  no other path member does.
- `location` and `length` of `NSRange` are declared `Int` and settable [R], although the pages
  describe indexes that start at zero.
- `NSNotFound` is declared as a read-only `Int` and described as the largest value of the
  platform's signed integer type [NF].

### Not in this area

- The members that take a locale or are named "localized" (`compare(_:options:range:locale:)`,
  `range(of:options:range:locale:)`, `localizedCompare(_:)`, `localizedStandardCompare(_:)`,
  `localizedCaseInsensitiveCompare(_:)`, `lowercased(with:)`, `localizedLowercase`, and the
  rest): a later area of M4. Nothing in this area reads the user's locale.
- Formatting (`init(format:...)`, `appendingFormat(_:_:)`, `appendFormat(_:_:)`,
  `localizedStringWithFormat(_:_:)`), and with it what an `NSString` does as a `CVarArg`:
  a later area of M4. Here `CVarArg` is a conformance entry only.
- `padding(toLength:withPad:startingAt:)`, `commonPrefix(with:options:)`,
  `folding(options:locale:)`, the four normalization properties, `applyingTransform(_:reverse:)`,
  `enumerateLines(_:)`, `enumerateSubstrings(in:options:using:)`, `lineRange(for:)`,
  `paragraphRange(for:)` and the two `get...Start` members, and the percent-encoding members:
  `Foundation/String` describes their behavior through the `String` members that forward to
  them; their `NSString` declarations are left for a later run of this area.
- The option `regularExpression` of [CO]: the area of regular expressions.
- Files and URLs (`init(contentsOfFile:...)`, `init(contentsOf:...)`, `write(...)`), the
  path members that read the file system or the user's home directory (`expandingTildeInPath`,
  `abbreviatingWithTildeInPath`, `standardizingPath`, `resolvingSymlinksInPath`,
  `completePath(...)`, `fileSystemRepresentation`, `getFileSystemRepresentation(_:maxLength:)`),
  and `strings(byAppendingPaths:)`.
- The remaining byte and C-string members (`getBytes(...)`, `getCString(_:maxLength:encoding:)`,
  the `...NoCopy` initializers), the class members about encodings (`availableStringEncodings`,
  `defaultCStringEncoding`, `localizedName(of:)`, `stringEncoding(for:...)`), the other encoding
  constants of [Enc], and every member the pages mark deprecated.
- `init(coder:)` and the members of `NSCoding` and `NSSecureCoding`: `Foundation/NSCoding`. Here
  the two conformances are entries and nothing is archived.
- Property lists, drawing and sizing, linguistic tags, and the conformances [S] lists that belong
  to other frameworks (`CKRecordValue`, `CKRecordValueProtocol`, `CNKeyDescriptor`,
  `NSItemProviderReading`, `NSItemProviderWriting`, `NSPasteboardReading`,
  `NSPasteboardWriting`); and `Copyable` and `Escapable`, which every class type has.
- `ComparisonResult` [CR]: no area has transcribed it. Probes use its three cases only, as the
  probes of `Foundation/NSNumber` do.
- `NSRangeFromString(_:)`, `NSStringFromRange(_:)`, `NSRangePointer` [R], and `NSValue` holding a
  range (`Foundation/NSNumber`).
- The members [OvlR] gives `NSRange` that have no documentation page (`lowerBound`, `upperBound`,
  `contains(_:)`, `union(_:)`, `intersection(_:)`, `init(_:)` from a range expression,
  `init(_:in:)`, and the `Range` initializers that take an `NSRange`): no entry (RULEBOOK R6),
  and probes do not call them (R29). The functions of [Rf] cover the same ground.
- The toll-free bridging to `CFString` [S], [M]: CoreFoundation.
- Subclassing `NSString` or `NSMutableString` ([S], subclassing notes).
- Bridging of collections that hold strings (`[String] as NSArray`): `Foundation/NSArray` and
  `Foundation/NSDictionary`. X3 below asks only what a single string does inside `AnyHashable`.
- The protocol `_ObjectiveCBridgeable`, through which [OvlB] makes `as` work for `String` and
  `Substring`: its four members are entries of `Foundation/Bridge`; probes reach it only through
  `as`, `as?`, `as!` and `is`.

## Documented behavior

### Characters, length, creation

- D1. An `NSString` is a sequence of UTF-16 code units. Every length, index and range of this
  class counts code units, with the first at index 0 [S], [GClus].
- D2. `length` is the number of code units. A composed character sequence counts once per code
  unit it is made of, so `length` is not the number of characters a reader sees [Slen].
- D3. `character(at:)` returns the code unit at the index, as a `unichar`, which is `UInt16`
  [Slen], [U]. An index at or beyond the end raises a range exception [Slen].
- D4. `getCharacters(_:range:)` copies the code units of the range into the buffer and adds no
  terminator; a range that reaches beyond the end raises a range exception [Slen].
- D5. `init()` gives a string with no characters [Sinit].
- D6. Both `init(string:)` copy the characters of the argument [Sinit]. `init(characters:length:)`
  takes that many code units from a C array; code units given this way are in the machine's own
  byte order [Sinit], [S].
- D7. `init(utf8String:)` copies a NUL-terminated array of UTF-8 bytes, and
  `init(cString:encoding:)` a NUL-terminated array in the encoding named, which may hold no NUL
  before its end [Sinit].
- D8. `init(bytes:length:encoding:)` reads exactly `length` bytes in the encoding named; the
  bytes need no terminator [Sinit].
- D9. `init(data:encoding:)` converts the bytes of the data, read in the encoding named, to
  UTF-16, and returns `nil` when they are not valid in that encoding [Sinit].
- D10. Bytes read as UTF-16 with no byte order named are taken as big-endian unless they start
  with a byte-order mark, which then decides [S].
- D11. `init(stringLiteral:)` creates a string with the value of the literal [Slit]. [OvlS]
  writes it as: the literal's UTF-8 bytes read as ASCII or UTF-8, or one Unicode scalar read as
  UTF-32, then `init(string:)` of that.
- D12. String objects are instances of private subclasses of the two public classes (a class
  cluster) [S].

### Comparing

- D13. `compare(_:)` is `compare(_:options:range:)` with no options over the whole receiver;
  `compare(_:options:)` is the same with the given options; `compare(_:options:range:)` is the
  comparison with a `nil` locale, which [Scmp] calls the system locale as opposed to the user's.
  The result is `orderedAscending` when the receiver (or its range) comes first in lexical
  order, `orderedSame` when the two are equivalent, `orderedDescending` otherwise [Scmp].
- D14. With a range, the code units of that range of the receiver are compared with the whole
  argument; a range that exceeds the receiver raises a range exception [Scmp].
- D15. The options the pages name for comparison are `caseInsensitive`, `literal` and `numeric`
  [Scmp]; [GSearch] adds `widthInsensitive` and `forcedOrdering` in an example.
- D16. `caseInsensitiveCompare(_:)` is `compare(_:options:)` with `caseInsensitive` alone
  [Scmp].
- D17. Examples of [GSearch]: `"string1"` against `"string2"` is ascending; `"string10"` against
  `"string2"` is ascending without options and descending with `numeric`; `"Aardvark"` against
  `"AARDVARK"` is descending without options and same with `caseInsensitive`.
- D18. `numeric` compares runs of digits by their numeric value (`Name2.txt`, `Name7.txt`,
  `Name25.txt` in that order). Only the digits count: a sign, a comma or a decimal point is an
  ordinary character. It applies to comparing, not to searching [CO].
- D19. `forcedOrdering` makes a comparison of two strings that are equivalent but not identical
  return ascending or descending; with `caseInsensitive`, `"aaa"` is greater than `"AAA"` [CO].
- D20. `diacriticInsensitive` ignores diacritical marks (`ö` equals `o`); `widthInsensitive`
  ignores the difference between full-width and half-width forms (U+FF41 equals `a`) [CO].
- D21. `literal` asks for exact equivalence, code unit by code unit: sequences that differ but
  would otherwise count as equivalent (composed character sequences) do not match [CO],
  [GSearch].
- D22. `isEqual(to:)` is true when the argument is the same object or compares as the same in a
  literal comparison: equal lengths and equal code units. A precomposed letter (U+00D6) and its
  decomposed spelling (U+004F U+0308) are not equal [Seq].
- D23. Two strings that `isEqual(to:)` calls equal have the same `hash`; the value is not stable
  across system releases [Shash]. [OEq] and [OHash] state the same rule for `isEqual(_:)`, which
  answers false for `nil`.
- D24. `hasPrefix(_:)` and `hasSuffix(_:)` say whether the argument matches the beginning or the
  end of the receiver, as an anchored search (anchored and backwards for the suffix), and are
  false for an empty argument [Spre]. Contradicted in part [Or47]: the two members matched
  code unit by code unit where a search does not (C13).

### Searching

- D25. `range(of:)` is `range(of:options:)` with no options, which is
  `range(of:options:range:)` over the whole receiver. The result is the range of the first
  occurrence, in indexes of the whole receiver even when a search range was given, and
  `{NSNotFound, 0}` when there is no occurrence or the argument is empty [Sfind].
- D26. A match counts only when it lies completely inside the search range [GSearch]. An
  invalid search range raises a range exception [Sfind].
- D27. `backwards` searches from the end of the range toward its start. `anchored` looks only at
  the start of the range, or only at its end when `backwards` is also set; a match elsewhere
  is not found. `caseInsensitive` ignores case [CO], [GSearch]. Example of [GSearch]: `"age"`
  in `"Agencies"` with anchored and case-insensitive is `{0, 3}`; in `"BRICOLAGE"` with
  anchored, case-insensitive and backwards it is `{6, 3}`.
- D28. [Sfind] says strings are compared by canonical equivalence of their code points, so the
  returned range may be longer or shorter than the argument. [GSearch] says search and
  comparison currently behave as if `literal` were set. The two disagree (F1, C3).
  Contradicted [Or47]: the simulator did what [Sfind] says and not what [GSearch] says.
  Without options, `range(of:)` found a precomposed `é` with a decomposed argument and the
  reverse, the range having the length of what is in the receiver, and `compare(_:)` called
  the two spellings the same; with `literal` neither matched.
- D29. `contains(_:)` is true when `range(of:options:)` with no options finds the argument; the
  search is case-sensitive and uses no locale [Sfind].
- D30. `rangeOfCharacter(from:)` forwards to the form with options and no options, and that to
  the form with a range over the whole receiver. The result is the range of the first character
  of the receiver that is in the set, or `{NSNotFound, 0}`. The options named are `anchored` and
  `backwards`. The receiver is not normalized: a decomposed `u` with U+0308 is not found by a
  set that holds only the precomposed U+00FC. An invalid range raises a range exception [Sset].

### Making new strings

- D31. `appending(_:)` returns the receiver followed by the argument [Sapp].
- D32. `lowercased` and `uppercased` map case without regard to any locale. The result may
  differ in length from the receiver and the two mappings are not inverses: `"Straße"` becomes
  `"STRASSE"` and then `"strasse"` [Scase].
- D33. `capitalized` makes the first character of each word uppercase and every other character
  lowercase, without regard to any locale. A word is a run of characters bounded by spaces,
  tabs, or line terminators; punctuation does not end a word [Scase]. Contradicted [Or47]: a
  hyphen ended a word and so did a digit, an apostrophe did not (T3).
- D34. `components(separatedBy:)` with a string returns the pieces between occurrences of the
  separator, in order. Two adjacent separators give an empty piece, a separator at the start or
  the end gives an empty first or last piece, and a receiver without the separator gives one
  piece, the receiver. Example: `", Norman, Stanley, Fletcher"` by `", "` gives `""`,
  `"Norman"`, `"Stanley"`, `"Fletcher"` [Sdiv].
- D35. `components(separatedBy:)` with a character set does the same with every character of
  the set as a separator [Sdiv].
- D36. `trimmingCharacters(in:)` removes characters of the set from both ends and nothing from
  the inside; a receiver made only of such characters gives the empty string [Sdiv].
- D37. `substring(from:)` returns the code units from the index to the end, and the empty
  string when the index equals the length. `substring(to:)` returns those before the index, and
  the whole string when the index equals the length. `substring(with:)` returns those of the
  range. An index or range beyond the end raises a range exception [Ssub].
- D38. `replacingOccurrences(of:with:)` replaces every occurrence of the target, as
  `replacingOccurrences(of:with:options:range:)` with no options over the whole receiver; the
  longer form matches with the options given and only inside the range [Srep].
- D39. `replacingCharacters(in:with:)` returns the receiver with the code units of the range
  replaced by the replacement [Srep].
- D40. `rangeOfComposedCharacterSequence(at:)` returns the range of the composed character
  sequence that holds the index: it starts at the base character at or before the index and
  runs through every combining character after it. `rangeOfComposedCharacterSequences(for:)`
  widens a range until it holds every composed character sequence it touches [Sseq]. [GClus]
  names what such a sequence can be: a surrogate pair, a base character with combining marks,
  the jamo of one Hangul syllable, an Indic consonant cluster. The page of the first member
  requires the index to lie within the receiver's bounds and names no consequence when it does
  not; the oracle ended the process there ("Ended the process").

### Numeric values

- D41. `doubleValue` and `floatValue` skip whitespace at the start and read a floating-point
  number in a format that depends on no locale. Text that does not start with a number gives
  0.0; overflow gives the positive or negative huge value of C; underflow gives 0.0 [Snum].
  Contradicted in part [Or47]: a line feed at the start was not skipped (V2).
- D42. `intValue` (`Int32`), `integerValue` (`Int`) and `longLongValue` (`Int64`) skip
  whitespace at the start and read a decimal integer; text that does not start with one gives
  0. On overflow `intValue` gives the largest or smallest `Int32` and `longLongValue` the
  largest or smallest `Int64`; the page of `integerValue` says nothing of overflow [Snum].
  Contradicted in part [Or47]: a line feed at the start was not skipped (V2).
- D43. `boolValue` skips whitespace at the start, then an optional `+` or `-`, then zeros, and
  is true when the next character is `Y`, `y`, `T`, `t`, or a digit from 1 to 9, whatever
  follows; otherwise false [Snum]. Contradicted in part [Or47]: after a sign, a letter gave
  false, and a line feed at the start was not skipped (V7).

### Encodings

- D44. `canBeConverted(to:)` is true when the receiver can be written in the encoding without
  changing or dropping a character [Senc]. Contradicted in one case [Or47]: a string that
  ends in a lone high surrogate answered true for UTF-8 although its lossless data was `nil`
  (E7).
- D45. `data(using:)` is `data(using:allowLossyConversion:)` with `false`. The result holds the
  receiver in the encoding as an external representation: with a byte-order mark where the
  encoding needs one to state its byte order. Without leave to lose information the result is
  `nil` when the receiver cannot be converted; with it, characters may be removed or changed,
  as `Á` becomes `A` in ASCII [Senc].
- D46. `lengthOfBytes(using:)` is the exact number of bytes the receiver takes in the encoding,
  without a terminator and not as an external representation, and 0 when the receiver cannot be
  converted. `maximumLengthOfBytes(using:)` is an upper estimate found without reading the
  string, and may be much larger than the exact number [Sbytes].
- D47. `fastestEncoding` is the encoding in which the characters can be read fastest, and
  `smallestEncoding` the one that takes least space, both among those that lose nothing [Senc].
- D48. `cString(using:)` returns the receiver as a NUL-terminated C string in the encoding, and
  `nil` when the conversion would lose information. UTF-16 and UTF-32 are not C-string
  encodings and give undefined results here. `utf8String` is a NUL-terminated UTF-8 C string.
  Both pointers stay valid no longer than the receiver [Senc].
- D49. Of the constants: ASCII is 7-bit, values 0 to 127; UTF-8 is the 8-bit form of Unicode;
  ISO Latin 1 is 8-bit; `NSUTF16StringEncoding` is another name for `NSUnicodeStringEncoding`;
  the big-endian and little-endian constants are UTF-16 and UTF-32 with the byte order stated
  [Enc]. No page gives a numeric value.

### Paths

- D50. A path uses `/` between components and `.` before the extension; these members work on
  the text only and never look at the file system [GPath], [Spath].
- D51. `pathComponents` lists the components in order. A leading separator gives a first
  component `"/"`; a trailing separator likewise gives a last component that holds the
  separator; empty components from doubled separators are dropped. `"tmp/scratch"` gives
  `"tmp"`, `"scratch"`; `"/tmp/scratch"` gives `"/"`, `"tmp"`, `"scratch"`; `"scratch"` gives
  itself [Spath].
- D52. `path(withComponents:)` joins the components with a separator between each pair, without
  cleaning the result. A first component `"/"` makes the path absolute and an empty last
  component gives a trailing separator [Spath]. Contradicted in the last part [Or47]:
  `["tmp", "scratch", ""]` gave `"tmp/scratch"` and `["a", ""]` gave `"a"`, without a trailing
  separator (P1, P10).
- D53. `isAbsolutePath` says whether the text is an absolute path [Spath]; by [GPath] an
  absolute path starts with a separator or with a tilde expression (`~/...`, `~user/...`).
- D54. `lastPathComponent`, with trailing separators stripped: `"/tmp/scratch.tiff"` gives
  `"scratch.tiff"`, `"/tmp/scratch"` gives `"scratch"`, `"/tmp/"` gives `"tmp"`,
  `"scratch///"` gives `"scratch"`, `"/"` gives `"/"` [Spath].
- D55. `pathExtension` is what follows the last period of the last component, without the
  period: `"/tmp/scratch.tiff"` gives `"tiff"`, `".scratch.tiff"` gives `"tiff"`,
  `"/tmp/scratch"` and `"/tmp/"` give `""`, `"/tmp/scratch..tiff"` gives `"tiff"` [Spath].
- D56. `appendingPathComponent(_:)` appends the component, with a separator before it when one
  is needed. With `"scratch.tiff"`: `"/tmp"` and `"/tmp/"` give `"/tmp/scratch.tiff"`, `"/"`
  gives `"/scratch.tiff"`, `""` gives `"scratch.tiff"` [Spath].
- D57. `appendingPathExtension(_:)` appends a period and the extension to the last non-empty
  component. With `"tiff"`: `"/tmp/scratch.old"` gives `"/tmp/scratch.old.tiff"`,
  `"/tmp/scratch."` gives `"/tmp/scratch..tiff"`, `"/tmp/"` gives `"/tmp.tiff"`, `"scratch"`
  gives `"scratch.tiff"` [Spath].
- D58. `deletingLastPathComponent` removes the last component and the separator before it; the
  root is returned unchanged. `"/tmp/scratch.tiff"` and `"/tmp/lock/"` give `"/tmp"`; `"/tmp/"`,
  `"/tmp"` and `"/"` give `"/"`; `"scratch.tiff"` gives `""` [Spath].
- D59. `deletingPathExtension` strips a trailing separator and then removes the last extension
  only; the root is returned unchanged, and a name that is nothing but a leading period and
  letters has no extension. `"/tmp/scratch.tiff"` gives `"/tmp/scratch"`, `"/tmp/"` gives
  `"/tmp"`, `"scratch.bundle/"` gives `"scratch"`, `"scratch..tiff"` gives `"scratch."`,
  `".tiff"` gives `".tiff"`, `"/"` gives `"/"` [Spath].

### Copies and NSMutableString

- D60. `NSString` adopts `NSCopying` and `NSMutableCopying` [S]. `copy()` returns what
  `copy(with:)` returns: an object with the same value that later changes to the original do
  not reach, immutable where the class distinguishes; a class whose instances cannot change may
  return the receiver itself [Copy]. `mutableCopy()` returns a new mutable object whether or
  not the receiver is mutable [MCopy].
- D61. An `NSMutableString` is a string whose contents can be edited, with reference semantics
  [M]. `init(capacity:)` gives an empty string; the capacity is a hint and no limit [Mmem].
- D62. `replaceCharacters(in:with:)` replaces the code units of the range and is the one
  primitive the other mutating members are built on: `insert(_:at:)` replaces an empty range
  and shifts what follows, `deleteCharacters(in:)` replaces a range with nothing, `append(_:)`
  adds at the end, `setString(_:)` replaces everything [M], [Mmem].
- D63. For the mutating members the length of the string is a valid location: an index or an
  empty range at the end is accepted. A location or a range beyond the end raises a range
  exception [Mmem].
- D64. `replaceOccurrences(of:with:options:range:)` replaces every occurrence of the target
  inside the range and returns how many it replaced. With `backwards` it works from the end of
  the range; with `anchored` it replaces only anchored occurrences, of which there may be
  several; `literal` and `caseInsensitive` apply as in a search [Mmem].

### NSRange

- D65. An `NSRange` is a location and a length. `init()` makes an empty range;
  `init(location:length:)` and `NSMakeRange(_:_:)` make a range from the two values [R], [Rf].
- D66. `NSMaxRange(_:)` is the location plus the length. `NSLocationInRange(_:_:)` is true when
  the location is at least the range's location and less than its location plus its length.
  `NSEqualRanges(_:_:)` is true when both locations and both lengths are equal [Rf].
- D67. `NSUnionRange(_:_:)` is the range that covers both ranges and everything between them;
  when one range lies inside the other it is the larger. `NSIntersectionRange(_:_:)` is the
  range of the indexes in both; when its length is 0 the ranges do not intersect and its
  location is undefined [Rf].
- D68. `NSNotFound` is the largest `Int`, and is what searches return as a location when they
  find nothing [NF].
- D69. By [OvlR]: two ranges are `==` when locations and lengths are equal, and the hash feeds
  both; `description` is `{location, length}`; `debugDescription` is the same except that a
  location equal to `NSNotFound` is written as the word `NSNotFound`; the mirror has the two
  children `location` and `length`; a range is encoded as an unkeyed container of the two
  integers, location first.

### Bridging

- D70. Any `String` can be converted to an `NSString` with `as`, and the corresponding reference
  and value types of Foundation are cast into each other with `as` [Str], [WFT]. A `String`
  that came from an `NSString` may keep that object as its storage; because the object does not
  change, the string behaves as if it had copied it [Str].
- D71. `String.init(_:)` makes a `String` from an `NSString` [StrInit]; [OvlB] writes the cast
  from `NSString` to `String` as that initializer, in the forced, the conditional and the
  unconditional form alike, and gives `Substring` the same bridge by way of `String`.
- D72. By [OvlS] an `NSString` put into an `AnyHashable` is represented by the `String` of the
  same value.
- D73. The page of `description` for a string object has a declaration and no text [Sdesc];
  [ODesc] says only that the property is a textual representation of the receiver.

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- Record Swift values only: `Bool`, `Int`, `String`, arrays and string-keyed dictionaries of
  them. Never hand an `NSString`, an `NSMutableString`, an `NSRange`, a `Data`, or a
  `ComparisonResult` to the recorder (RULEBOOK R58).
- The content of a string object is recorded as its code units: an array of `Int` built with
  `length` and `character(at:)`. This is the only form that shows a lone surrogate, an embedded
  NUL, and the difference between a precomposed and a decomposed spelling; a `String` made from
  the object may already have changed them (B4). Where an item is about plain ASCII text the
  `String` (`ns as String`) may be recorded instead. A result the API returns as a Swift
  `String` is recorded as the array of its `utf16` code units when the item involves anything
  beyond ASCII, and as the string otherwise.
- An `NSRange` is recorded as three values: `location == NSNotFound` as a `Bool`, the location
  as an `Int` when that is false and as the string `"NSNotFound"` when it is true, and the
  length as an `Int`. `NSNotFound` and every other integer outside ±2^53 is recorded with
  `String(x)`.
- A `ComparisonResult` is recorded as one of three strings chosen with a `switch` over its
  cases.
- A `Data` is recorded as the array of its bytes; an optional result first as a `Bool` for
  `nil`.
- A C string (`utf8String`, `cString(using:)`) is read while the receiver is alive
  (`withExtendedLifetime`), as a `Bool` for `nil` and the bytes up to the NUL as an array of
  `Int`.
- The recorder rounds floating-point numbers to 6 decimal places. Record `doubleValue` and
  `floatValue` with `String(x)` where the digits beyond that, an infinity, a NaN, or the sign of
  zero decide the item.
- An encoding is passed as one of the constants of [Enc], and recorded as an `Int`.
- Hash values are recorded as equalities between two hashes, never as the value (D23).
- Identity is observed with `===` on two objects that are both alive at that point (RULEBOOK
  R67); the items that use it say so.
- A character set is built in the probe from the characters the item names
  (`CharacterSet(charactersIn:)`) or is one of `.whitespaces`, `.whitespacesAndNewlines`,
  `.decimalDigits`, `.letters`; an item never depends on the full membership of a predefined
  set.
- Text outside ASCII is written in the probe with `\u{...}` escapes, so that the source file
  itself fixes the spelling (precomposed or decomposed).
- Nothing in this area reads the user's locale, the time zone, the file system, or the home
  directory. The path members get only literal text.
- Some statements may not build on Linux against the toolchain's Foundation, which is what a
  baseline probe sees there: the coercion `x as NSString` of a `String`, a member this area
  lists that the toolchain's module lacks or declares with other types (an encoding as `UInt`,
  an option set under another name), a conformance. Whether each builds is found with
  `harness/build-request`, not from this memo; the forms `x as Any as? NSString` and
  `x as AnyObject as? NSString` reach the bridge through a dynamic cast and are separate items
  (B7) for that reason.
- Items marked "may end the process" can raise an Objective-C exception or trap on iOS: such a
  call is observed alone, after every other value of its case has been recorded, and is
  handled by RULEBOOK R64 if it does end the process. The calls under "Ended the process" are
  not made at all.
- An item is a group for reference, not one behavior. Each case an item lists (one input, one
  option, one member on one kind of receiver) is a behavior of its own with an answer of its
  own, and the cases of one item often have open answers that do not depend on each other;
  PROMPT.md §7.1 and RULEBOOK R19 apply to the case, not to the item. The inputs an item
  names are the classes of input the area has: nothing is to be observed with a class of input
  that no item names (an encoding, a notation, a kind of malformed byte sequence, a kind of
  space), and a class one item names is named for every member the item covers.

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. The types the declarations give: `length` is `Int`; `character(at:)` returns `UInt16`
  (the alias `unichar`, bound to a `UInt16` constant without a conversion); `substring(from:)`,
  `lowercased`, `appending(_:)`, `lastPathComponent` return `String`, and
  `components(separatedBy:)` and `pathComponents` return `[String]`, not `NSString` and
  `[NSString]`; `range(of:)` returns `NSRange`; `hash` is `Int`; `intValue` is `Int32`,
  `integerValue` `Int`, `longLongValue` `Int64`, `floatValue` `Float`; `fastestEncoding` is
  `UInt`; `utf8String` and `cString(using:)` are optional pointers to `CChar`;
  `appendingPathExtension(_:)` returns `String?`; `replaceOccurrences(...)` returns `Int`.
  Each is bound to a constant of that type.
- K2. The default value of the options parameter (the eight members named under "Decisions"):
  `ns.compare("a", range: r)`, `ns.range(of: "a", range: r)`,
  `ns.rangeOfCharacter(from: set, range: r)`,
  `ns.replacingOccurrences(of: "a", with: "b", range: r)` and
  `m.replaceOccurrences(of: "a", with: "b", range: r)` build without `options:`, and give what
  the call with `options: []` gives. `ns.compare("a")` and `ns.range(of: "a")` build although a
  member with fewer parameters and one with a defaulted parameter both fit.
- K3. `NSString.CompareOptions` and `String.CompareOptions` are one type: a value of one is
  bound to a constant of the other. The raw value of each of the eight constants, recorded as
  an `Int` (no page gives a number), and that `[.caseInsensitive, .backwards]` has the raw value
  of the two combined and `[]` the raw value 0. `init(rawValue:)` with `1 << 20`, a bit no
  constant names: open, whether the raw value is kept (recorded: the raw value).
- K4. The encoding constants are `UInt` and are passed where `encoding: UInt` is expected. Their
  values are item E1.
- K5. The three literal forms: `let a: NSString = "abc"`, a constant of type `NSString` from a
  literal of one Unicode scalar and from one of one extended grapheme cluster (a base letter
  with U+0301). Recorded: the code units of each. Because a typed literal may go through
  `init(stringLiteral:)` alone, the cluster initializer is also called through a generic
  function constrained to `ExpressibleByExtendedGraphemeClusterLiteral`. The same through
  `ExpressibleByUnicodeScalarLiteral` crashed the oracle host for U+00E9 and for `"e"`, so no
  probe observes it.
- K6. A literal for the subclass: whether `let m: NSMutableString = "abc"` builds ([M] lists the
  literal conformances and D11 marks the initializer `required`), and if it does, whether the
  object can be changed with `append(_:)` (recorded: the content afterwards).
- K7. The inherited initializers on the subclass: `NSMutableString()`,
  `NSMutableString(string: "abc")`, `NSMutableString(utf8String: "abc")` build and give an
  object that `append(_:)` changes.
- K8. `Sendable`: settled by the oracle's build [Or47], not by a recorded value. A generic
  function that requires `Sendable`, given `NSMutableString.self` or an `NSMutableString`
  value, did not build: the compiler reported the conformance of `NSString` to `Sendable` as
  unavailable, and the subclass has it from there. Source that does not build records nothing,
  so K8 has no observation that can be repeated within a run; the entry
  `NSMutableString:Sendable` says so with its `null` availability ("Decisions"), and the same
  source is not to be written again.
- K9. The fields of `NSRange`: `var r = NSRange(); r.location = 3; r.length = 2` builds, and
  `NSRange(location: 3, length: 2)` is equal to it.
- K10. `NSNotFound == Int.max` (D68), recorded as a `Bool`.
- K11. A `Substring` through the bridge: whether `sub as NSString` builds for a `Substring`
  ([OvlB] gives it the bridge), and the code units of the result for the middle of
  `"hello world"`.
- K12. `ns.hashValue` (from `Hashable`) against `ns.hash`, recorded as an equality, and
  `ns == other` between two constants of type `NSString` builds (`Equatable`).

### L: length, code units, creation

- L1. `length` of: the empty string; `"abc"`; a precomposed `é` (U+00E9); `e` with U+0301; one
  scalar outside the basic plane (U+1F600); a flag of two regional indicators; a family emoji
  joined with U+200D; `"a\u{0}b"`. D2 gives the count of code units in each case; the item
  confirms it for the same texts created three ways: by literal, by `init(string:)`, by `as`.
- L2. `character(at:)` of each index of U+1F600 (open by D3 only in which half comes first: the
  high surrogate 0xD83D at index 0) and of `"a\u{0}b"`.
- L3. `getCharacters(_:range:)` with a range in the middle of a string, with the whole string,
  and with an empty range (`{1, 0}`) into a buffer the probe filled with a marker value: which
  elements of the buffer change.
- L4. `init(characters:length:)` from an array of code units that holds a lone high surrogate
  (`[0x61, 0xD83D, 0x62]`), a lone low surrogate, and a reversed pair. Open: the object keeps
  the code units as given (length 3, the same values back), or repairs them. With length 0:
  the empty string.
- L5. `init(utf8String:)` with bytes that are not valid UTF-8 (`[0x61, 0xFF, 0x62, 0]`, a
  truncated three-byte sequence, an overlong two-byte form of an ASCII letter, and the
  three-byte form of a surrogate). Open: `nil`, or a string with a replacement character (for
  the overlong form and the surrogate also: the decoded letter or surrogate).
- L6. `init(bytes:length:encoding:)`: valid UTF-8 `61 C3 A9` with its full length (the code
  units of `"aé"` by D8); valid UTF-8 with a length that stops in the middle of a
  multi-byte sequence (open: `nil` or a shorter or repaired string); length 0 (open: the empty
  string or `nil`); bytes that hold a NUL in the middle, with the full length (D8: no
  terminator is needed; open: whether the NUL is a character of the result); ASCII encoding
  with a byte 0xE9 (open: `nil` or a character).
- L7. `init(data:encoding:)`: empty data with UTF-8 (open: empty string or `nil`); invalid
  UTF-8 (`nil` by D9); UTF-8 data that starts with the bytes EF BB BF (open: the result starts
  with U+FEFF or not); Latin 1 data with every byte value 0x80 to 0xFF (the code units that
  come back); ASCII data with a byte above 0x7F.
- L8. `init(data:encoding:)` with UTF-16 (D10), for the two code units of `"hi"`: big-endian
  bytes without a mark; with the mark FE FF; little-endian bytes with the mark FF FE;
  little-endian bytes without a mark (open: read as big-endian, giving 0x6800 0x6900); an odd
  number of bytes (open: `nil` or the last byte dropped); the same four byte strings with the
  big-endian and the little-endian constant (open: whether a mark is kept as U+FEFF when the
  constant already names the order). The same for UTF-32 with one scalar.
- L9. `init(cString:encoding:)` with ASCII and a byte above 0x7F, and with UTF-8 and valid
  bytes. Open for the first: `nil` or a character.
- L10. `init(string:)` from a `String` that holds a decomposed sequence: the code units are
  those of the argument, not a normalized form.

### C: comparing, equality, hash

- C1. The order `compare(_:)` gives without options (D13 says lexical, D17 gives one example in
  which a lowercase letter comes after the same letter in uppercase). Pairs whose answers
  differ between an order by code unit value and an alphabetical order: `"a"` against `"B"`;
  `"Z"` against `"a"`; `"é"` (U+00E9) against `"f"`; `"a"` against `"_"`; `"abc"` against
  `"abd"`; `"abc"` against `"abcd"`; `""` against `"a"`; `""` against `""`; and each pair in the
  other direction.
- C2. Outside the basic plane: U+FFFF against U+10000 (by code unit the second is smaller,
  since its first unit is 0xD800; by code point it is larger), and U+E000 against U+1F600.
- C3. Canonical equivalence in `compare(_:)` (D28): precomposed `é` against `e` with U+0301,
  with no options and with `literal`. Open for no options: same, or ordered. Also U+212B
  (angstrom sign) against U+00C5, and Hangul U+AC00 against its two jamo.
- C4. `caseInsensitive`: `"abc"` against `"ABC"`; `"straße"` against `"STRASSE"` (open: same,
  or ordered, since the lengths differ); U+0130 against `"i"`; Greek final sigma against sigma;
  `"a"` against `"B"` (ascending under both orders of C1).
- C5. `numeric` (D18): `"a2"` against `"a10"`; `"a007"` against `"a7"` (open: same, or ordered
  by the zeros or the length); `"a1.5"` against `"a1.10"` (ascending by D18); `"-5"` against
  `"-3"` (descending by D18, the sign being a plain character); a run of 30 digits against the
  same run with a larger last digit (beyond 64 bits); full-width digits against ASCII digits;
  `"a"` against `"1"`.
- C6. `forcedOrdering` (D19): `"aaa"` against `"AAA"` with `[.caseInsensitive,
  .forcedOrdering]` (descending by D19) and the reverse; `"a007"` against `"a7"` with
  `[.numeric, .forcedOrdering]`; `forcedOrdering` alone on equal strings (same).
- C7. `diacriticInsensitive` and `widthInsensitive` (D20): `"résumé"` against `"resume"`, with
  the option and without; full-width `ａｂｃ` against `"abc"`, with and without; both options
  with `caseInsensitive`.
- C8. `compare(_:options:range:)` (D14): the range `{2, 3}` of `"xxabcxx"` against `"abc"`
  (same); an empty range against `""` and against `"a"`; the full range, equal to
  `compare(_:options:)`; the range of one composed character (`{1, 2}` of `"ae\u{301}z"`)
  against the precomposed `"\u{E9}"` (as C3).
- C9. `caseInsensitiveCompare(_:)` against `compare(_:options:)` with `caseInsensitive` on the
  pairs of C4: equal results (D16).
- C10. `isEqual(to:)`: equal content; different case; the two spellings of `é` (false by D22);
  an `NSMutableString` with the same content as an `NSString` (true by D22, in both
  directions); the empty string against the empty string.
- C11. `isEqual(_:)` with an argument that is not a string (`NSNumber(value: 1)` against
  `"1"`, `nil`): false by [OEq] for `nil`; open for the number. `==` on two `NSString`
  constants for the cases of C10. Open: `==` follows `isEqual(_:)` (literal, so the two
  spellings of `é` are unequal) or the comparison of `String` (canonical, so they are equal).
- C12. `hash`: equal for two objects with equal content made in different ways (literal,
  `init(characters:length:)`, a mutable string, a copy) (D23); recorded as equalities. Whether
  the two spellings of `é` have different hashes is recorded but decides nothing. A string of
  200 characters against the same with one character changed in the middle, and with one
  changed at index 50 (away from the start, the middle and the end): open, whether the hash
  reads the whole string or samples some places of it (recorded as equalities).
- C13. `hasPrefix(_:)` and `hasSuffix(_:)`: a true and a false case each; the empty argument
  (false by D24) on a non-empty and on the empty receiver; the argument equal to the receiver;
  the argument longer than the receiver; case differs (false, no option can be passed).
  Canonical equivalence: `"e\u{301}x".hasPrefix("e")` (open: true if literal, false if the
  prefix must end on a composed character boundary) and `"e\u{301}x".hasPrefix("\u{E9}")`
  (open: true under canonical equivalence, false if literal); `"x\u{E9}".hasSuffix("e\u{301}")`
  and `"xe\u{301}".hasSuffix("\u{301}")` likewise. [Or47] gave true, false, false, true: the
  literal answer each time, where D24 with D28 would give the other (an anchored search for
  `"e"` does not match a decomposed `é`, F1).

### F: searching

- F1. Canonical equivalence in `range(of:)` (D28): the receiver `"caf\u{E9}!"` searched for
  `"e\u{301}"`, and the receiver `"cafe\u{301}!"` searched for `"\u{E9}"`, each with no options
  and with `literal`. Open for no options: `{3, 1}` and `{3, 2}` (found, with a length that
  differs from the argument's), or not found. And `"cafe\u{301}!"` searched for `"e"`: open,
  `{3, 1}` or not found because the match would split a composed character.
- F2. The first and the last occurrence: `"abcabc"` searched for `"bc"` with no options
  (`{1, 2}`) and with `backwards` (`{4, 2}`); overlapping candidates, `"aaaa"` searched for
  `"aa"` forwards and backwards (open for backwards: `{2, 2}`).
- F3. `anchored` (D27): `"abcabc"` searched for `"abc"` (`{0, 3}`), for `"bc"` (not found),
  for `"abc"` with `[.anchored, .backwards]` (`{3, 3}`), for `"ab"` with both (not found).
- F4. The search range (D25, D26): `"abcabc"` searched for `"bc"` in `{2, 4}` gives `{4, 2}`;
  in `{0, 2}` not found (the match would end outside); in `{1, 2}` exactly the match; in an
  empty range `{3, 0}`; in the range `{6, 0}` at the end; `anchored` with the range `{3, 3}`
  searched for `"abc"` (`{3, 3}`: the anchor is the start of the range); `[.anchored,
  .backwards]` with the range `{0, 3}`.
- F5. The empty argument (D25): `range(of: "")` on a non-empty and on the empty receiver, with
  no options, with `backwards`, with `anchored`: not found each time by D25. `contains("")`
  on both receivers (false by D29 and D25).
- F6. Options in a search: `caseInsensitive` (`"Hello"` for `"LL"`); `"straße"` for `"SS"` with
  `caseInsensitive` (open: `{4, 1}` or not found); `diacriticInsensitive` (`"résumé"` for
  `"sume"`); `widthInsensitive`; `numeric` (D18 says it does not apply: `"a007"` for `"7"` is
  `{3, 1}` with and without it).
- F7. `contains(_:)`: a true and a false case, the receiver itself, a longer argument, different
  case (false by D29), and the two spellings of `é` as in F1 (the same answer as F1 without
  options).
- F8. `rangeOfCharacter(from:)`: the first of several characters of the set (`"hello world"`
  with the set `"ol"` gives `{2, 1}`); `backwards` (`{9, 1}`); `anchored` when the first
  character is in the set and when it is not; `[.anchored, .backwards]`; a range that excludes
  the first match; an empty range; the empty receiver; an empty set.
- F9. `rangeOfCharacter(from:)` and characters outside the basic plane: the receiver
  `"a\u{1F600}b"` with a set that holds U+1F600. Open: `{1, 2}`, `{1, 1}`, or not found. With
  `backwards`. And the decomposed `u` with U+0308 against a set that holds U+00FC (not found
  by D30) and against a set that holds U+0308 (`{1, 1}`: the mark alone is found).
- F10. Options the pages do not name for a character search: `caseInsensitive` with the set
  `"L"` on `"hello"`. Open: found or not found.

### T: making new strings

- T1. `appending(_:)`: two plain strings; the empty argument; the empty receiver; a receiver
  that ends with a lone high surrogate (L4) and the argument `"x"`, recorded as the `utf16`
  code units of the returned `String` (open: the half is kept, replaced by U+FFFD, or dropped);
  a receiver that ends with `e` and the argument `"\u{301}"` (three code units for `"te"`).
- T2. `uppercased` and `lowercased`: ASCII; `"Straße"` (D32); the ligature U+FB01 (open:
  uppercased to two letters); U+0130 lowercased (open: one or two code units, and which);
  Greek `"ΟΔΟΣ"` lowercased (open: the last letter as final sigma or not); U+01C6 uppercased
  (recorded as code units); a string with digits and punctuation (unchanged); the empty
  string; U+10428 (Deseret, outside the basic plane) uppercased.
- T3. `capitalized` (D33): `"hello world"`; `"HELLO WORLD"`; words separated by a tab, by
  `"\n"`, by several spaces (the spaces are kept); `"hello-world"` and `"o'neil"` (by D33 only
  the first letter is uppercase; [Or47] contradicts D33 for the hyphen and agrees for the
  apostrophe: `"Hello-World"` and `"O'neil"`); `"3d view"` and `"a1b"` (open: whether the letter
  after a digit is lowercase or starts a word; [Or47] gave `"3D View"` and `"A1B"`: a letter
  after a digit starts a word); `"ǆungla"` (open: the first character becomes the
  titlecase U+01C5 or the uppercase U+01C4); `"ßa"`; a no-break space U+00A0 between words
  (open: whether it ends a word); the empty string.
- T4. `components(separatedBy:)` with a string (D34): the examples of D34; a separator longer
  than one character; the separator equal to the receiver (two empty pieces); the empty
  receiver (open: one empty piece or none); the empty separator (open: one piece, the receiver;
  or one piece per character; "may end the process"); overlapping candidates (`"aaa"` by
  `"aa"`: `""` and `"a"`); the two spellings of `é` as separator and receiver (as F1).
- T5. `components(separatedBy:)` with a set (D35): `"a b,c"` by the set `" ,"`; two adjacent
  separators; separators at both ends; the empty set (one piece); the empty receiver; a set
  that holds U+1F600 on `"a\u{1F600}b"` (as F9).
- T6. `trimmingCharacters(in:)` (D36): spaces at both ends with `.whitespaces`; a newline at
  the end with `.whitespaces` (kept) and with `.whitespacesAndNewlines` (removed); characters
  of the set inside (kept); a receiver made only of them (empty); the empty receiver; the empty
  set; nothing to trim (the same content).
- T7. `substring(from:)`, `substring(to:)`, `substring(with:)` (D37): an index in the middle
  (for `substring(with:)` the range `{2, 3}` of `"abcdef"`, and `{0, 2}` of `"ae\u{301}b"`,
  which cuts between a base letter and its mark); 0;
  the length; the range `{0, length}`; an empty range in the middle; the empty range at the end
  (`{length, 0}`: D37 says only that the range must not exceed the bounds; "may end the
  process"); a cut between the two halves of a surrogate pair, recorded as the `utf16` code
  units and the Unicode scalars of the returned `String` (open: the lone half is kept, replaced
  by U+FFFD, or dropped); a cut between a base letter and its combining mark.
- T8. `replacingOccurrences(of:with:)` (D38): every occurrence; none (the same content); a
  replacement that contains the target (`"aa"` with `"a"` replaced by `"aa"`: open only in
  whether the result is scanned again, which D38 does not suggest); overlapping candidates
  (`"aaa"` with `"aa"` replaced by `"b"`: open, `"ba"` or `"ab"`); the empty replacement; the
  empty target (open: unchanged, or the replacement inserted somewhere; "may end the process").
- T9. `replacingOccurrences(of:with:options:range:)`: `caseInsensitive`; `backwards` on the
  overlapping case of T8 (open: `"ab"`); `anchored` on `"aaab"` with `"a"` replaced by `"x"`
  (open by D64's remark on several anchored occurrences: `"xaab"` or `"xxxb"`); `[.anchored,
  .backwards]`; a range that holds some occurrences and not others; an occurrence that crosses
  the end of the range (not replaced, D26); an empty range; `literal` with the two spellings of
  `é`.
- T10. `replacingCharacters(in:with:)` (D39): a range in the middle; `{0, 0}` (inserted at the
  start); `{length, 0}` (appended); the whole range with the empty string; a longer and a
  shorter replacement.

### Q: composed character sequences

- Q1. `rangeOfComposedCharacterSequence(at:)` (D40) on `"ae\u{301}\u{1F600}z"` at every index:
  `{0, 1}`, `{1, 2}` for both indexes of the accented letter, `{3, 2}` for both halves of the
  pair, `{5, 1}`.
- Q2. Longer sequences: a letter with two combining marks; a flag of two regional indicators
  (open: one sequence of four units or two of two); four regional indicators in a row; an emoji
  with a skin-tone modifier; a family joined with U+200D (open: one sequence or several);
  `"\r\n"` (open: one sequence or two); Hangul written as three jamo.
- Q3. At the ends: index 0 of a string of one code unit; index 0 of a string that starts with
  a combining mark; and the last index (one less than the length) of a string that ends with a
  base letter, with a combining mark, and with the low half of a surrogate pair. The index equal to the length, and with it every
  index of the empty string, ended the process on the oracle and is not observed again ("Ended
  the process").
- Q4. `rangeOfComposedCharacterSequences(for:)` on the string of Q1: `{2, 1}` (the mark alone)
  gives `{1, 2}`; `{2, 2}` gives `{1, 4}`; `{0, 1}` stays; an empty range between the base and
  its mark (`{2, 0}`: open, stays empty or grows to `{1, 2}`); an empty range at 0 and at the
  length; the whole string.

### V: numeric values

- V1. Plain cases of all six members on `"42"`, `"-17"`, `"3.75"`, `"0"`, `""`, `"abc"` (D41,
  D42, D43).
- V2. What may precede the number (D41, D42 say whitespace): spaces; a tab; a newline; U+00A0,
  U+3000, U+2002 and U+2007 (open: skipped or not); a `+` sign; `"- 5"` (a space after the
  sign); `"--5"`; `"+-5"`. Each for all six members. [Or47] contradicts D41 and D42 for the
  line feed: `"\n5"` gave 0 from every member, while spaces, the tab and the four other
  spaces were skipped. A carriage return, `"\r5"`, and `"\r\n5"` are open in the same way.
- V3. What stops the number: `"12abc"` (12); `"12 34"` (12); `"1,234"` (1 by D41's
  non-localized format); `"3.9"` and `"-3.9"` for the three integer members (3 and -3: the
  integer ends at the period; open only if rounding were applied); `"1e3"` for the integer
  members (1) and for `doubleValue` (open: 1000 or 1); `"1e"`, `"1e+"`, `".5"`, `"5."`, `"-.5"`,
  `"."` for `doubleValue`.
- V4. Other notations: `"0x1A"` (open for the integer members, `intValue`, `integerValue` and
  `longLongValue`: 0 or 26; for `doubleValue`: 0 or 26); `"0b11"`; `"0o17"`; `"010"` (10,
  decimal by D42); `"inf"`, `"-inf"`, `"+Inf"`, `"infinity"`, `"nan"`, `"NaN"`, `"-NaN"`,
  `"+nan"` for `doubleValue` (open: 0, or the special value); full-width digits `"１２"` and
  Arabic-Indic digits (open: 0 or 12); a number of 400 digits for `doubleValue` (infinity by
  D41); `"1e-400"` (0 by D41); `"-0"` and `"-0.0"` for `doubleValue` (the sign of zero, recorded
  with `String(x)`).
- V5. Overflow (D42): `"2147483648"` and `"-2147483649"` for `intValue` (the extremes of
  `Int32`); `"9223372036854775808"` and a 30-digit number, positive and negative, for
  `longLongValue` (the extremes of `Int64`) and for `integerValue` (open: the extremes, or a
  wrapped value); `"99999999999"` for `intValue` (the largest `Int32`, not the low 32 bits).
- V6. `floatValue`: `"3.4e39"` and `"-3.4e39"` (open: infinity of that sign, the huge value of
  D41 not fitting a `Float`, or the largest finite `Float` of that sign); `"0.1"` recorded with `String(x)`; `"16777217"` (the nearest
  `Float`).
- V7. `boolValue` (D43): `"Y"`, `"y"`, `"T"`, `"t"`, `"1"`, `"9"`, `"yes"`, `"true"`, `"YES"`
  (true); `"N"`, `"n"`, `"F"`, `"f"`, `"no"`, `"false"`, `"0"`, `""`, `"x"` (false); `"  y"`,
  `"-1"`, `"+t"`, `"0001"`, `"-000y"` (true by D43; [Or47] gave true for `"  y"`, `"-1"`,
  `"0001"` and false for `"+t"` and `"-000y"`, which contradicts D43: a sign followed by a
  letter, with or without zeros between, is false); `"+1"`, `"-y"`, `"+0t"`, `"+01"` (to tell
  whether the sign or the zeros decide); `"000"` (false); `"0.5"` (false by D43: after the
  zeros comes a period); `"10"` (true); `"01"` (true); `"\ty"` (true by D43); `"\n1"` (true by
  D43; [Or47] gave false, as in V2); `"- 1"` (open); `"on"` (false); a full-width `Ｙ` (open).

### E: encodings

- E1. The values of the eleven constants, each recorded as an `Int`; that
  `NSUTF16StringEncoding == NSUnicodeStringEncoding` (D49); and that
  `String.Encoding.utf8.rawValue == NSUTF8StringEncoding`, likewise for `.ascii`, `.isoLatin1`,
  `.macOSRoman`, `.utf16`, `.utf16BigEndian`, `.utf16LittleEndian`, `.utf32`,
  `.utf32BigEndian`, `.utf32LittleEndian`, `.unicode` (open: no page relates the two families).
- E2. `data(using:)` with UTF-8: ASCII text; `é`; U+1F600 (four bytes); the empty string (open:
  empty data or `nil`); no byte-order mark at the start (D45: UTF-8 needs none; open).
- E3. `data(using:)` with the UTF-16 family for `"hi"` (D45): `NSUTF16StringEncoding` (open:
  which mark and which byte order: FF FE with little-endian units, or FE FF with big-endian);
  the big-endian and the little-endian constant (open: with or without a mark); U+1F600 (the
  surrogate pair in the chosen order); the empty string (open: empty data, or the mark alone).
  The same for the UTF-32 family.
- E4. A round trip: for each of the eleven constants, the data of the texts of E2 and E3
  (`"abc"`, `"é"`, U+1F600, `""`, `"hi"`) given back to `init(data:encoding:)` with the same
  constant gives the same code units, without a U+FEFF at the start (where the data is not
  `nil`: E5).
- E5. Lossless failure (D45): `"é"` with ASCII is `nil`; `"日本"` with Latin 1 is `nil`; `"é"`
  with Latin 1 and with Mac OS Roman is one byte each (recorded); a lone surrogate (L4) with
  UTF-8 (open: `nil` or bytes).
- E6. Lossy conversion (D45): `"Á"` with ASCII (the byte of `A` by D45); `"é"`; `"ß"` (open:
  one byte, two bytes `ss`, or `?`); `"日"` (open: `?`, or nothing); `"a\u{301}"` (open: the
  mark dropped or replaced); U+1F600 (open: one `?` or two); a lone surrogate with UTF-8; and
  that a text that converts without loss gives the same bytes with and without the leave.
- E7. `canBeConverted(to:)` (D44) for the receivers of E5 and each of ASCII, Latin 1, UTF-8,
  UTF-16: the answer equals "the lossless `data(using:)` is not `nil`". The empty string with
  ASCII. The receivers include a string that ends in a lone high surrogate (L4): [Or47] gave
  true for it with UTF-8 while the lossless data was `nil` (E5), against D44; the answer and
  the equality are recorded for each receiver and encoding separately.
- E8. `lengthOfBytes(using:)` (D46): `"abc"`, `"é"`, U+1F600 with UTF-8 (3, 2, 4); with
  `NSUTF16StringEncoding` (open: twice the length, since D46 excludes the external
  representation, or two more for a mark); with UTF-32; `"é"` with ASCII (0 by D46); the empty
  string.
- E9. `maximumLengthOfBytes(using:)` (D46) for `"abc"` and for the empty string with ASCII,
  UTF-8, UTF-16, UTF-32: the numbers are open (an estimate); recorded together with the fact
  that each is at least the exact number of E8.
- E10. `fastestEncoding` and `smallestEncoding` (D47) of `"abc"`, of `"é"`, of `"日本"`, of
  U+1F600, of the empty string, each as an `Int` and as a `Bool` "is one of the eleven
  constants". Open throughout.
- E11. `utf8String` (D48): `"abc"`; `"é"`; the empty string (open: a pointer to a NUL, or
  `nil`); `"a\u{0}b"` (the bytes up to the first NUL can only be `a`); a lone surrogate (open:
  `nil` or bytes).
- E12. `cString(using:)` (D48): ASCII text with ASCII; `"é"` with ASCII (`nil`), with Latin 1,
  with UTF-8; the empty string.

### P: paths

- P1. Every example of D51 to D59, each as written, each member by itself. [Or47] agreed
  with all of them but the trailing separator of D52.
- P2. The empty string through every member: `pathComponents` (open: empty array or one empty
  string), `lastPathComponent`, `pathExtension`, `deletingLastPathComponent`,
  `deletingPathExtension`, `isAbsolutePath`, `appendingPathComponent("a")` (`"a"` by D56),
  `appendingPathExtension("txt")` (open: `".txt"`, `"txt"`, or `nil`).
- P3. Separators: `"//"`, `"/tmp//scratch"`, `"a//b/"`, `"/tmp/"`, `"a/"` through
  `pathComponents` (D51 says a trailing separator gives a last component with the separator:
  open, whether that component is `"/"`), `lastPathComponent`, `deletingLastPathComponent`
  (open: whether the doubled separators inside the remaining part are kept).
- P4. `"."` and `".."`: `"/a/./b"`, `"/a/../b"`, `"."`, `".."` through `pathComponents`,
  `lastPathComponent`, `pathExtension` (open for `".."` and `"."`), `deletingLastPathComponent`
  (D52: nothing is cleaned up).
- P5. `pathExtension` and `deletingPathExtension` at the edges: `".tiff"` (D59 says it has no
  extension; open for `pathExtension`: `""` or `"tiff"`); `"a."`; `"a.b.c"`; `"a.tar.gz"`;
  `"/a.b/c"` (the period is not in the last component); `"/a.b/"`; `"a .txt"`; `"a.t xt"`
  (open: whether an extension may hold a space); `"a.txt/"`; `"..a"`; `"a.b/.c"`; an extension
  of 300 characters.
- P6. `isAbsolutePath` (D53): `"/"`, `"/a"`, `"a"`, `"a/b"`, `""`, `"~"`, `"~/a"`, `"~user/a"`
  (true by [GPath]; open, since the reference page does not mention the tilde), `"./a"`,
  `"//a"`, `" /a"`.
- P7. `appendingPathComponent(_:)` (D56): the component `"/x"` on `"/tmp"` (open: one separator
  or two); `"x/"` (open: the trailing separator kept or dropped); `""` on `"/tmp"` (open:
  `"/tmp"` or `"/tmp/"`); `"a/b"`; the receivers `"/tmp//"` and `"a/"`; `".."`.
- P8. `appendingPathExtension(_:)` (D57) and when it is `nil`: the extensions `""`, `".txt"`
  (a leading period), `"t/x"` (a separator), `"t x"`, on the receiver `"a"`; the receivers
  `"/"`, `""`, `"a/"`, `"a//"`, `"~"`, `"~a"`. Each recorded as a `Bool` for `nil` and the
  string.
- P9. `deletingLastPathComponent` (D58): `"a/b/c"`, `"a"`, `"/a/b/"`, `"//a"`, `"a/b//"`,
  `"~/a"`, `"~"` (open: `""` or `"~"`).
- P10. `path(withComponents:)` (D52): `["/", "tmp", "a"]`; `["tmp", "a"]`; `["a", ""]`; `[]`
  (open: `""`); `[""]`; `["", "a"]` (open: `"a"` or `"/a"`); `["a", "/", "b"]` (open: how many
  separators); `["/"]`; `["/", "/"]`; `["a/", "b"]`. And that `pathComponents` of each result
  gives back the array for the first two.
- P11. Text beyond ASCII in a path: `"/tmp/re\u{301}sume\u{301}.txt"` through
  `lastPathComponent` and `pathExtension`, recorded as code units (open: whether the result is
  the spelling given or a normalized one).

### M: NSMutableString

- M1. `init(capacity:)` with 0, with 4, with 4 followed by an append of 100 characters (D61):
  the length after each.
- M2. `append(_:)`: to an empty string; twice; the empty argument; the string's own content
  (`m.append(m as String)`: the content doubled).
- M3. `insert(_:at:)`: at 0, in the middle, at the length (D63: accepted, the same as an
  append); the empty argument; an insertion between the two halves of a surrogate pair, recorded
  as code units.
- M4. `deleteCharacters(in:)`: a range in the middle; the whole string; an empty range in the
  middle and at the length (D63: nothing changes); one half of a surrogate pair (the other half
  stays as a lone surrogate: recorded as code units).
- M5. `replaceCharacters(in:with:)`: as T10, on the object itself.
- M6. `replaceOccurrences(of:with:options:range:)` (D64): the count and the content for three
  occurrences; for none (0, unchanged); for a range that holds two of three; for
  `caseInsensitive`; for `backwards` on the overlapping case of T8; for `anchored` on `"aaab"`
  (the count decides T9: 1 or 3); a replacement longer than the target with a range given (the
  range is that of the string before the call); the empty target (open: 0; "may end the
  process").
- M7. `setString(_:)`: to another text, to the empty string, to the string's own content.
- M8. Reference semantics (D61): two constants that hold the same object both show an append;
  a mutable string passed to a function that appends shows it after the call.
- M9. `copy()` and `mutableCopy()` (D60): `m.copy()` cast to `NSString` keeps the content it had
  when it was made after `m` is changed; `ns.mutableCopy()` cast to `NSMutableString` can be
  changed and the original keeps its content; a mutable copy of a mutable string is a different
  object (`!==`) with equal content. Open: whether `copy()` of an immutable string made with
  `init(string:)` from 40 characters of text is the same object (`===`; D60 allows either).
- M10. The class of an object (D12): `x is NSMutableString` and `x as? NSMutableString != nil`
  for an `NSString` made by a literal, by `init(string:)` from 40 characters, by `as` from a
  `String`, by `copy()` of a mutable string, and for an `NSMutableString`; the literal, the
  `init(string:)` and the `copy()` each with both 3 to 7 and 40 characters, so that the goldens
  tell whether the way the object is made or its length decides the answer. Open for every
  immutable one: D12 says only that the concrete classes are private. `x is NSString` for each
  (true).
- M11. The inherited members on a mutable string after changes: `length`, `range(of:)`,
  `uppercased`, `hash` against an immutable string with the same content (equal by C10 and
  D23), `isEqual(to:)`.

### G: NSRange

- G1. `NSRange()` (D65: empty; open: location 0); `NSRange(location: 3, length: 4)` and
  `NSMakeRange(3, 4)` have the same fields and are `NSEqualRanges` and `==`.
- G2. `NSMaxRange(_:)` (D66): `{3, 4}` is 7; `{0, 0}` is 0; `{5, 0}` is 5. With
  `{NSNotFound, 0}` it is `NSNotFound`. With `{NSNotFound, 1}` the sum does not fit: open,
  a wrapped value or a trap ("may end the process").
- G3. `NSLocationInRange(_:_:)` (D66): the first index (true), the last (true), the one after
  (false), the one before (false); any location in an empty range (false); `NSNotFound` in
  `{NSNotFound, 0}` (false).
- G4. `NSEqualRanges(_:_:)` and `==` (D66, D69): equal; a different location; a different
  length; two empty ranges at different locations (unequal by D66).
- G5. `NSUnionRange(_:_:)` (D67): overlapping; one inside the other; apart (`{0, 2}` and
  `{5, 2}` give `{0, 7}`); adjacent; in both argument orders; with an empty range apart from
  the other (`{0, 0}` and `{5, 2}`: open, `{0, 7}` or `{5, 2}`); two empty ranges.
- G6. `NSIntersectionRange(_:_:)` (D67): overlapping (`{0, 5}` and `{3, 5}` give `{3, 2}`); one
  inside the other; equal; apart and adjacent (length 0 by D67; the location is recorded too
  and is open, D67 calling it undefined: 0, or the location of one argument); an empty range
  inside the other (`{2, 0}` and `{0, 5}`: length 0; location open).
- G7. `description` and `debugDescription` (D69): of `{3, 4}`, of `{0, 0}`, of
  `{NSNotFound, 0}`; `String(describing:)` and string interpolation give the description.
- G8. `Hashable` (D69): equal ranges have equal `hashValue`; a `Set` of `{1, 2}`, `{1, 2}`,
  `{2, 1}` has two members; a range is a dictionary key.
- G9. The mirror (D69): the labels of the children of `Mirror(reflecting:)` and their values.
- G10. `Codable` (D69): `JSONEncoder` on an array that holds `{3, 4}` gives, as text, open:
  `[[3,4]]` (an unkeyed container) or an object with keys; decoding that text gives the range
  back; decoding `[[3]]` throws (recorded as a `Bool`).
- G11. Negative fields (the fields are `Int`, "Decisions"): `NSRange(location: -1, length: -2)`
  reads back the same two numbers; `NSMakeRange(-1, 0).location` likewise. No string member is
  called with such a range.

### B: bridging

- B1. `s as NSString` for a `String` (D70): the code units equal `Array(s.utf16)` for ASCII,
  the precomposed and the decomposed `é` (no normalization: 1 and 2 units), U+1F600,
  `"a\u{0}b"`, and the empty string.
- B2. `ns as String` and `String(ns)` (D71) for the same texts made as string objects with
  `init(characters:length:)`: equal to each other and to the text.
- B3. A round trip keeps the value: `((s as NSString) as String) == s`, and the code units of
  `((ns as String) as NSString)` equal those of `ns`.
- B4. A lone surrogate through the bridge (L4): `ns as String` recorded as its `utf16` code
  units and its Unicode scalars. Open: the half is replaced by U+FFFD, kept, or dropped; and
  whether `(ns as String) as NSString` still has the original code units.
- B5. Identity (D70): for an `NSString` made with `init(string:)` from 40 characters,
  `((ns as String) as NSString) === ns`. Open: the same object (the `String` kept it as
  storage) or another. The same for a `String` built at run time, `(s as NSString) ===
  (s as NSString)` (two conversions of one value; open).
- B6. A mutable string through the bridge (D70): `let s = m as String`, then `m.append("x")`:
  `s` is recorded. Open: `s` shows the append (it shares the storage) or does not (the bridge
  copied).
- B7. Dynamic casts: `(s as Any) as? NSString`, `(s as AnyObject) as? NSString`,
  `(s as AnyObject) is NSString`, `(ns as Any) as? String`, `(ns as AnyObject) as? String`,
  `(m as Any) as? String` for a mutable string, `(ns as Any) is String`; and the same for a
  `Substring` to `NSString`. Each recorded as a `Bool` and, where it succeeds, the code units.
  Open throughout: the pages state the static cast only.
- B8. Equality across the bridge: `(a as NSString) == (b as NSString)` and
  `(a as NSString).isEqual(b)` with `b` a `String` passed as `Any?`, for equal text and for the
  two spellings of `é` (C11); `a == b` for the two `String` values is true for the two
  spellings under the standard library's rule and is recorded beside them.
- B9. `String.init(_:)` (D71) for an `NSMutableString`: the value at the time of the call, and
  unchanged after a later append (as B6).
- B10. `description` (D73): `ns.description`,
  `String(describing: ns)`, `"\(ns)"` for `"abc"`, for the empty string, and for a text with a
  quote and a newline; open: the content itself. `ns.debugDescription` and
  `String(reflecting: ns)`: open, the content or the content in quotes with escapes.

### X: together

- X1. A search result used as an argument: `substring(with: ns.range(of: "bc"))`,
  `replacingCharacters(in: ns.range(of: "bc"), with: "X")`, and
  `NSMaxRange(ns.range(of: "bc"))` as the argument of `substring(from:)`.
- X2. Ranges across the bridge: for a `String` with a character outside the basic plane before
  the match, `(s as NSString).range(of: "b").location` counts code units (it is larger by one
  than the number of characters before the match).
- X3. `AnyHashable` (D72): `AnyHashable(ns) == AnyHashable("abc")` for an `NSString` `"abc"`;
  the same for an `NSMutableString`; a `Set<AnyHashable>` of the three has one member; a
  `[AnyHashable: Int]` filled with the `String` key is read with the `NSString` key; the
  `hashValue` of the two `AnyHashable` values are equal. The two spellings of `é`, one as
  `NSString` and one as `String`: open (C11 against the rule of `String`).
- X4. `components(separatedBy:)` then `path(withComponents:)`, and `pathComponents` then
  `path(withComponents:)`, on `"/usr/local/bin"`.
- X5. Encoding and numeric value together: the data of `"42"` in UTF-16, read back with
  `init(data:encoding:)`, has `integerValue` 42.
- X6. A mutable string as an argument: `ns.compare(m as String)`, `ns.appending(m as String)`
  after `m` was changed, and an `NSMutableString` as a key of a `[NSString: Int]` dictionary
  read with an immutable string of the same content (found, by C10 and D23), the key not being
  changed afterwards.
- X7. `uppercased` then `compare(_:options:)` with `caseInsensitive` against the original
  (same), for `"Straße"` (open by C4).
- X8. `rangeOfComposedCharacterSequences(for:)` applied to a range before `substring(with:)`:
  the result of T7's cut inside a surrogate pair then holds the whole pair.
- X9. `trimmingCharacters(in: .whitespacesAndNewlines)` and then `integerValue`, on
  `"\n 42 \n"`; the same text without trimming (V2).
- X10. `capitalized` of the `uppercased` form of `"hello world"` equals `capitalized` of the
  text itself.
- X11. `appendingPathExtension("txt")`, then `pathExtension` (`"txt"`) and
  `deletingPathExtension` (the receiver again), for `"a"` and `"/tmp/a.b"`.
- X12. `deletingLastPathComponent`, then `appendingPathComponent(_:)` with the receiver's
  `lastPathComponent`, gives the receiver again for `"/a/b"` and `"a/b"`; recorded also for
  `"/a/b/"` (open by P3).
- X13. `NSEqualRanges` of `NSUnionRange(a, b)` and `NSUnionRange(b, a)`, and of the two
  intersections, for the overlapping pair of G6.
- X14. The bytes of `utf8String`, given to `init(utf8String:)`, give a string that `isEqual(to:)`
  calls equal to the receiver, for `"h\u{E9}llo"` and U+1F600.
- X15. `isAbsolutePath` of `path(withComponents: ["/", "a"])` (true) and of
  `path(withComponents: ["a", "b"])` (false).
- X16. `canBeConverted(to:)` with the receiver's own `smallestEncoding` and with its
  `fastestEncoding` (true by D47), for the receivers of E10.


## Boundaries and interactions of each symbol

Where the three kinds of case of §7.6 step 4 lie for each symbol; the item names are those
above. A conformance without behavior of its own is covered when it builds.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `NSString` (the class), `init()` | D5, L1 | L1 (empty) | M10, B1 |
| `length`, `character(at:)` | D2, D3, L1, L2 | L1 (empty, NUL), L4 | B1, X2, M11 |
| `getCharacters(_:range:)` | D4, L3 | L3 (empty range, whole string) | L4, B4 |
| `init(string:)` (both) | D6, L1 | L10, the empty string | K7, M9, B5 |
| `init(characters:length:)` | D6, B2 | L4 (lone surrogates, length 0) | B4, E5, C12 |
| `init(utf8String:)`, `init(cString:encoding:)` | D7, L9 | L5, L9 (bytes above 0x7F) | K7, E11 |
| `init(bytes:length:encoding:)` | D8 | L6 | E4 |
| `init(data:encoding:)` | D9, L7 | L7 (empty, invalid, mark), L8 | E4, X5 |
| `init(stringLiteral:)`, the three literal conformances | D11, K5 | K5 (one scalar, one cluster) | K6, L1 |
| `lengthOfBytes(using:)`, `maximumLengthOfBytes(using:)` | D46, E8 | E8 (unconvertible, empty), E9 | E9 against E8 |
| `compare(_:)` | D13, D17, C1 | C1 (empty, prefix), C2, C3 | X6, M11 |
| `compare(_:options:)` | D15, C4, C5 | C5 (zeros, 30 digits), C6, C7 | C9, X7 |
| `compare(_:options:range:)` | D14, C8 | C8 (empty range, full range) | K2 |
| `caseInsensitiveCompare(_:)` | D16, C4 | C4 (lengths differ) | C9 |
| `hasPrefix(_:)`, `hasSuffix(_:)` | D24, C13 | C13 (empty, equal, longer) | C13 (equivalence), F3 |
| `isEqual(to:)`, `Equatable` | D22, C10 | C10 (empty, two spellings) | C11, B8, M11 |
| `hash`, `Hashable` | D23, C12 | C12 (long strings) | K12, X3, X6 |
| `description`, the two description conformances | D73, B10 | B10 (empty, quote and newline) | B10 (interpolation) |
| `appending(_:)` | D31, T1 | T1 (empty on either side, lone surrogate) | X6 |
| `lowercased`, `uppercased` | D32, T2 | T2 (length changes, empty) | X7, M11 |
| `capitalized` | D33, T3 | T3 (punctuation, digits, empty) | X10 |
| `components(separatedBy:)` with a string | D34, T4 | T4 (empty receiver, empty separator, overlap) | X4 |
| `components(separatedBy:)` with a set | D35, T5 | T5 (empty set, empty receiver) | T5 against F9 |
| `trimmingCharacters(in:)` | D36, T6 | T6 (all trimmed, empty) | X9 |
| `substring(from:)`, `substring(to:)`, `substring(with:)` | D37, T7 | T7 (0, length, empty range, split pair) | X1, X8 |
| `contains(_:)` | D29, F7 | F5 (empty argument) | F7 against F1 |
| `range(of:)` | D25, F2 | F5, F1 | X1, X2, M11 |
| `range(of:options:)` | D27, F2, F3 | F3, F6 | K3 |
| `range(of:options:range:)` | D25, D26, F4 | F4 (empty range, range at the end) | K2, X1 |
| `rangeOfCharacter(from:)` and its two longer forms | D30, F8 | F8 (empty set, empty range), F9 | F10, K2 |
| `replacingOccurrences(of:with:)` | D38, T8 | T8 (overlap, empty target, empty replacement) | M6 |
| `replacingOccurrences(of:with:options:range:)` | D38, T9 | T9 (empty range, crossing the range) | K2, M6 |
| `replacingCharacters(in:with:)` | D39, T10 | T10 (`{0, 0}`, `{length, 0}`) | X1, M5 |
| `rangeOfComposedCharacterSequence(at:)` | D40, Q1 | Q2, Q3 | X8 |
| `rangeOfComposedCharacterSequences(for:)` | D40, Q4 | Q4 (empty ranges) | X8 |
| `doubleValue`, `floatValue` | D41, V1 | V3, V4, V6 | V2, X5 |
| `intValue`, `integerValue`, `longLongValue` | D42, V1 | V3, V4, V5 | V2, X5 |
| `boolValue` | D43, V1, V7 | V7 (sign, zeros, empty) | V1 (all six members on one text) |
| `canBeConverted(to:)` | D44, E7 | E7 (empty) | E7 against E5 |
| `data(using:)`, `data(using:allowLossyConversion:)` | D45, E2, E3 | E2 (empty), E5, E6 | E4, X5 |
| `fastestEncoding`, `smallestEncoding` | D47, E10 | E10 (empty) | X16 |
| `utf8String`, `cString(using:)` | D48, E11, E12 | E11 (empty, NUL, lone surrogate) | X14 |
| the eleven encoding constants | D49, E1 | E1 (the two names of one value) | K4, E4 |
| `path(withComponents:)` | D52, P10 | P10 (empty array, empty strings) | X4 |
| `pathComponents` | D51, P1 | P2, P3, P4 | X4, P10 |
| `isAbsolutePath` | D53, P6 | P6 (empty, tilde) | X15 |
| `lastPathComponent`, `pathExtension` | D54, D55, P1 | P2, P3, P5 | P11, P4 |
| `appendingPathComponent(_:)`, `appendingPathExtension(_:)` | D56, D57, P1 | P2, P7, P8 | X11, X12 |
| `deletingLastPathComponent`, `deletingPathExtension` | D58, D59, P1 | P2, P5, P9 | X11, X12 |
| `NSString:NSCopying`, `NSMutableCopying` | D60, M9 | M9 (identity of a copy) | M9 (copy, then change) |
| `NSString:CVarArg`, `NSCoding`, `NSSecureCoding`, `NSObjectProtocol` | the conformance builds | none | none (N6, N7) |
| `NSMutableString` (the class), `init(capacity:)` | D61, M1 | M1 (0, less than the content) | K6, K7, M10 |
| `append(_:)`, `insert(_:at:)` | D62, M2, M3 | M3 (0, length, empty) | M8, B6 |
| `deleteCharacters(in:)`, `replaceCharacters(in:with:)` | D62, M4, M5 | D63, M4 (empty ranges) | M11 |
| `replaceOccurrences(of:with:options:range:)` | D64, M6 | M6 (none, empty target) | T9, K2 |
| `setString(_:)` | D62, M7 | M7 (empty, itself) | M8, M11 |
| the conformances of `NSMutableString` | K6, M11 | K8 (`Sendable`: unavailable, nothing to observe) | X3, X6 |
| the eight option constants, `init(rawValue:)`, the conformances of the option set | K3 | K3 (raw value 0, a combination) | C4 to C7, F2 to F6 |
| `NSRange.init()`, `init(location:length:)`, `location`, `length` | D65, G1 | G1 (empty), G11 | K9, X1 |
| `NSMakeRange`, `NSMaxRange` | D65, D66, G1, G2 | G2 (`NSNotFound`) | X1 |
| `NSLocationInRange`, `NSEqualRanges` | D66, G3, G4 | G3 (empty range), G4 | G4 (against `==`), X13 |
| `NSUnionRange`, `NSIntersectionRange` | D67, G5, G6 | G5, G6 (empty, apart, adjacent) | X13 |
| `NSNotFound` | D68, K10 | G2, G3 | F5 (what a failed search returns) |
| the conformances of `NSRange` | D69, G4, G7 to G10 | G7 (`NSNotFound`), G10 (bad input) | G8 (set and dictionary) |
| `String.init(_:)` and the casts | D70, D71, B1, B2 | B4, B1 (empty, NUL) | B3, B5 to B9, X2, X3 |

## Ended the process

Source: [Or47]. Recorded as RULEBOOK R64 and R66 require: the call, its receiver, the inputs,
the precondition, and the cases that bound it. Nothing of what the host printed is kept.

- The call: `rangeOfComposedCharacterSequence(at:)`.
- The receiver: an immutable `NSString` made with `init(string:)` from a `String`.
- The inputs that ended the process: the index 3 for the receiver `"abc"`, and the index 0 for
  the empty receiver.
- Precondition, as a property of the receiver and the input: the index is less than the
  receiver's length. The page of the member states it (D40: the index must lie within the
  receiver's bounds), both recorded cases break it, and no recorded value contradicts it. An
  empty receiver has no index that meets it.
- The cases that bound it, to be observed in place of the two calls: every index from 0 to one
  less than the length (Q1, where the last index is one step short of the call that ended the
  process); the last index of receivers that end in a base letter, in a combining mark, and in
  the low half of a surrogate pair (Q3); index 0 of a receiver of one code unit, the shortest
  that has an index, and index 0 of a receiver whose first unit is a combining mark (Q3), the
  nearest states to the empty receiver. `rangeOfComposedCharacterSequences(for:)` with the
  empty range at the length is another call and did not end the process (Q4).
- Reached only by analogy and therefore "Not probed" (N14): an index greater than the length,
  a negative index, and the same indexes on an `NSMutableString` or on a string made another
  way.

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named (RULEBOOK
R62).

- N1. The calls the pages say raise an exception (D3, D4, D14, D26, D30, D37, D63): an index at
  or beyond the length for `character(at:)`, a range that reaches beyond the length for
  `getCharacters(_:range:)`, `compare(_:options:range:)`, `range(of:options:range:)`,
  `rangeOfCharacter(from:options:range:)`, `substring(with:)`,
  `replacingOccurrences(of:with:options:range:)`, `replacingCharacters(in:with:)`, an index
  beyond the length for `substring(from:)`, `substring(to:)`, `insert(_:at:)`, a range beyond
  the length for the mutating members. The exception cannot be caught in Swift, so nothing can
  be recorded after it. The inputs that would settle each: the string `"abc"` with the index 4,
  or the range `{2, 5}`.
- N2. Negative indexes and ranges with a negative field given to any member of the two classes
  (the C types are unsigned, the Swift fields are `Int`), and a range whose location plus
  length overflows. Inputs: `"abc"` with the index -1; `NSRange(location: 1, length: -1)`;
  `NSRange(location: 2, length: Int.max)`.
- N3. `init(capacity:)` with a negative capacity or one near `Int.max`.
- N4. `NSUnionRange` and `NSIntersectionRange` with a range whose location is `NSNotFound` or
  whose maximum overflows. Inputs: `{NSNotFound, 0}` with `{0, 5}`.
- N5. `cString(using:)` with a UTF-16 or UTF-32 constant, which D48 calls undefined, and with an
  encoding value that is none of the constants (for every member that takes an encoding). Input:
  `"abc"` with `NSUTF16StringEncoding`, and with the value 12345.
- N6. An `NSString` as a `CVarArg` (formatting with `%@`): the area that takes the format
  members, with `String(format: "%@", ns)` compared with `ns as String`.
- N7. `init(coder:)`, `encode(with:)`, `supportsSecureCoding`: `Foundation/NSCoding`, with a
  round trip of a string that holds a lone surrogate and of a mutable string.
- N8. Strings of very great length (performance, and `lengthOfBytes(using:)` or
  `maximumLengthOfBytes(using:)` answering 0 because the count would not fit, D46): not
  reachable within a probe's second.
- N9. Changing a mutable string while one of its own results is in use (a pointer from
  `utf8String` read after an append; mutating inside a comparison): D48 limits the pointer's
  life and says nothing more. Input: `m.utf8String`, then `m.append("x")`, then the bytes.
- N10. The identity of string objects made from short literals (`===` between two literals
  with the same text, between a literal and its `copy()`): it depends on how the system
  stores small strings and decides nothing an application can rely on. M9 and B5 ask for
  identity only with 40 characters of text made at run time.
- N11. `fastestEncoding` and `smallestEncoding` of strings longer than a few characters or made
  in other ways than a literal (from data in a given encoding, a mutable string after edits):
  D47 allows the answer to depend on how the object stores its text. Input: the string of E10
  made with `init(data:encoding:)` from UTF-16 data.
- N12. Whether `NSString` is `Sendable` (K8): not listed by [S]. The oracle's build of K8
  reported the conformance of `NSString` to `Sendable` as unavailable [Or47]; source that does
  not build records nothing.
- N13. Texts in scripts whose casing, composed sequences or equivalence need tailoring beyond
  the cases named (Lithuanian dot above, Dutch `ij`, Indic consonant clusters, emoji sequences
  added to Unicode after the runtime's version): T2, T3 and Q2 take one case per rule. Inputs
  that would extend them: U+0915 U+094D U+0937 for Q2; `"ǉ"` for T3.
- N14. `rangeOfComposedCharacterSequence(at:)` outside the precondition of "Ended the process"
  in the ways that section did not record: an index greater than the length (`"abc"` at 4), a
  negative index (N2), the index equal to the length on an `NSMutableString` (`"abc"` at 3)
  and on a string made by a literal or by `as`. R64 allows a trap on the stated precondition
  and no observation says the other receivers behave alike.

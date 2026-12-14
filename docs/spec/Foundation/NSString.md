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
(D24, D28, D33, D41 to D44, D52; PROMPT.md §3, `nashi-implementer.md` R63). The second run of the
area recorded the public goldens that are on main; it is cited as [Or]. It gave every statement
marked "Contradicted [Or47]" the same answer again, and "Observed" below states by item what it
recorded. Where [Or] and a page disagree, [Or] decides (PROMPT.md §3).

The area was a baseline unit (PROMPT.md §7.6) until this run. It is now implemented
under `Sources/Foundation/`: "What Nashi declares" lists the declarations, "Observed" the
answers of [Or], and "A: asked after the run" the items that those answers leave open or that
`nashi-probe-author.md` R68 asks to be recorded whole before the implementation can hold them. A30
to A33 were added after the third run for four points that "Not probed" had held (N26 to N28); the
fourth run answered them (O-U), the fifth answered A34, every scalar Unicode 17.0 added (O-V),
and the sixth A35 and A36 (O-W), the seventh A37 (O-X).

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
| [LSF] | NS/localizedstringwithformat(_:_:) (the Swift page: a declaration and no text) and its Objective-C twin NS/localizedstringwithformat: (fetched 2026-12-13) |
| [Std] | https://github.com/swiftlang/swift/blob/swift-6.4.3-RELEASE/stdlib/public/core/StringBridge.swift (the `StringProtocol` helpers that turn indexes into UTF-16 offsets, read 2026-12-13) |
| [CS] | https://developer.apple.com/documentation/foundation/characterset and its pages `init()`, `init(charactersin:)-87m2b` (the one that takes a `String`), `whitespaces`, `whitespacesandnewlines`, `decimaldigits`, `letters` (fetched 2026-12-03) |
| [Or] | Oracle observation: the public goldens of this area on main, recorded by the second run of cycle 47 (the commits `b5521107`, `b38171cb` and `355bc12e`) |
| [Or47] | Oracle observation: the run of this area in cycle 47, whose public goldens the commits `be7c39f8` and `8d51a40a` recorded and whose rejected probes the commit `2531faa5` names; all were reverted with the unit and are read from the history only |

[OvlS], [OvlR] and [OvlB] are Apple's official open-source repository (PROMPT.md §2.1 item 4).
They are the last published state of an overlay that has since left that repository: they say
how these members were written then, and the simulator's Foundation may have changed since.
Every statement taken from them is therefore repeated under "Unspecified" as an item for the
oracle, and where the simulator disagrees the simulator decides (PROMPT.md §3). The archived
guides date from 2014 and are treated the same way wherever a reference page says otherwise.

## Scope

### The declarations

163 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSString"`:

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
- `CharacterSet`, kind `struct` and marked `"membersTranscribed": false`, with six of its
  members: `init()`, the `init(charactersIn:)` that takes a `String`, and the four read-only
  static properties `whitespaces`, `whitespacesAndNewlines`, `decimalDigits`, `letters` [CS].
  They were added in the run that implements the area: five members of `NSString` take a
  `CharacterSet`, the target's Foundation has no such type and no other area has transcribed
  it. Only what "Means of observation" lets a probe of this area write is transcribed; the
  rest of the type ([CS] lists two more `init(charactersIn:)`, the set operations and 13
  conformances) belongs to the area that will own it (`Foundation/CharacterSet`, which now
  holds these six entries too: `docs/spec/Foundation/CharacterSet.md`), and nothing here states its behavior
  beyond D74.

ADR-0142 moves the class `NSString`, the alias `NSRange`, and the struct `_NSRange`
from `Foundation/Bridge` to this area and gives each a compile probe. This area also includes
`NSRange.init(_:in:)`, `NSString.localizedStringWithFormat(_:_:)`, `String:CVarArg`, and
`Range.init(_:in:)` (D75 to D82).
The other eight bridge entries retain their area: `NSString.length`,
`NSString.character(at:)`, `NSString.init()`, `NSString.getCharacters(_:range:)`,
`NSString:NSCopying`, `unichar`, `_NSRange.location`, and `_NSRange.length`. Their
behavior is described here (D1 to D6, D60). The types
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
  rest): a later area of M4. Nothing else in this area reads the user's locale;
  `localizedStringWithFormat(_:_:)` does, and is probed only where the locale cannot change its
  output (H7 to H12).
- Formatting (`init(format:...)`, `appendingFormat(_:_:)`, `appendFormat(_:_:)`), and with it
  what an `NSString` does as a `CVarArg`: a later area of M4. Here `CVarArg` is a conformance
  entry only. `localizedStringWithFormat(_:_:)` was added to the area by ADR-0142 (D78 to D80,
  H7 to H12) because applications call it; only what a probe can record without depending on
  the current locale is in scope.
  The `String: CVarArg` conformance its calls need (D81) and the reverse of `NSRange.init(_:in:)`,
  `Range.init?(_:in:)` (D82), are in the area for the same probes.
- `padding(toLength:withPad:startingAt:)`, `commonPrefix(with:options:)`,
  `folding(options:locale:)`, the four normalization properties, `applyingTransform(_:reverse:)`,
  `enumerateLines(_:)`, `enumerateSubstrings(in:options:using:)`, `lineRange(for:)`,
  `paragraphRange(for:)` and the two `get...Start` members, and the percent-encoding members:
  `Foundation/String` describes their behavior through the `String` members that forward to
  them; their `NSString` declarations are left for a later run of this area.
- The option `regularExpression` of [CO]: the area of regular expressions. Every member of
  this area that is given it is unimplemented and says so, naming the option.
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
  `init(_:in:)`, and the `Range` initializers that take an `NSRange`): no entry
  (`nashi-spec-author.md` R6), and probes do not call them (R29). The functions of [Rf] cover the
  same ground.
- The toll-free bridging to `CFString` [S], [M]: CoreFoundation. With it go `CFStringGetTypeID()`
  and `CFGetTypeID(_:)`: CoreFoundation has no area, no `api-docs` file and no memo, and Nashi
  declares the two functions in no header, so no probe of this area can call them (R29); the
  numbers they answer are not documented. Nashi's answers to them, which the standard library
  needs before it hashes a bridged `String`, are checked by the target test of
  `Foundation/Bridge`, not by probes.
- Subclassing `NSString` or `NSMutableString` ([S], subclassing notes).
- Bridging of collections that hold strings (`[String] as NSArray`): `Foundation/NSArray` and
  `Foundation/NSDictionary`. X3 below asks only what a single string does inside `AnyHashable`.
- The protocol `_ObjectiveCBridgeable`, through which [OvlB] makes `as` work for `String` and
  `Substring`: its four members are entries of `Foundation/Bridge`; probes reach it only through
  `as`, `as?`, `as!` and `is`.

## What Nashi declares

The declarations of the area for the Nashi target and where each is implemented. A member
without a selector is not reachable from Objective-C and a subclass cannot override it.

- `Sources/Foundation/Bridge/include/Foundation/NSString.h` and `Bridge/NSString.m`: the class
  `NSString`, `length`, `character(at:)`, `getCharacters(_:range:)`, `init()`, the
  `init(string:)` that takes a `String`, `init(characters:length:)` (selector
  `initWithCharacters:length:`), the conformance to `NSCopying`, `hash` (A10), `isEqual(_:)`
  and `description`. The class holds short text itself: one to seven ASCII code units, eight
  or nine of a set of 64 ASCII characters, ten or eleven of a set of 32 (A22, O-S). Its
  `init(string:)` drops a U+FEFF from the start of a bridged `String` (O-S): of the object the
  standard library makes of one, which it tells by the class that library derives from
  `NSString` (`__SwiftNativeNSStringBase`, `stdlib/public/core/StringBridge.swift` and
  `stdlib/public/stubs/SwiftNativeNSXXXBase.mm.gyb` of swiftlang/swift), and of no other
  string, an application's own subclass among them.
- `Sources/Foundation/String/include/Foundation/NSMutableString.h` and `NSMutableString.m`: the
  class `NSMutableString` with `init` and `initWithCapacity:` as designated initializers and
  the selectors `appendString:`, `insertString:atIndex:`, `deleteCharactersInRange:`,
  `replaceCharactersInRange:withString:`, `setString:`; `mutableCopyWithZone:` of `NSString`.
  An immutable string that is not short is an instance of this class that refuses every
  change, because the oracle answers `is NSMutableString` with true for it (O-M, A1, A22).
- `Sources/Foundation/String/NSString.swift`: the eleven encoding constants; the conformance
  of `NSString` to `NSSecureCoding` and through it to `NSCoding` (names without members until
  `Foundation/NSCoding`); the alias `NSString.CompareOptions`; the 58 members of `NSString`
  that take or return a Swift type; `NSMutableString.replaceOccurrences(of:with:options:range:)`;
  and, in `ThirdParty/swift-overlay/Sources/Foundation/CollectionMembers.swift`,
  `String.init(_:)` and the representation of a string object inside `AnyHashable` (D72).
  The work of the members is in the files beside it: `StringEncodings.swift` with
  `StringLegacyEncodings.swift` (the toolchain ICU's Mac OS Roman converter, A3) and
  `StringEncodingTables.swift` (the lossy ASCII spellings from A5), `StringComparison.swift`
  with `StringWidth.swift`
  (its table is `ThirdParty/ucd/Sources/Foundation/HalfwidthFullwidthForms.swift`),
  `StringClusters.swift`, `StringCase.swift` (case mappings and the categories of characters
  passed over for case), `StringCaseTables.swift` (cased letters from A11 and A29),
  `StringNumbers.swift`, `StringPaths.swift` (`path(withComponents:)` and `isAbsolutePath`; the other path members are in
  `ThirdParty/swift-foundation/Sources/Foundation/PathStrings.swift`). What is adapted from Apple's
  CoreFoundation is in
  `ThirdParty/swift-corelibs-foundation/Sources/Foundation/`: `CFStringComparison.swift`,
  `CFStringClusters.swift`, `CFStringCase.swift` (the final sigma, capitalizing) and
  `CFStringHash.m`, which use what those files of Nashi hold.
- `Sources/Foundation/String/RangeFunctions.swift`: four of the six functions;
  `ThirdParty/swift-overlay/Sources/Foundation/NSRange.swift`: `NSUnionRange`, `NSIntersectionRange` and the conformances of
  `NSRange` to `Equatable`, `Hashable`, `CustomStringConvertible`,
  `CustomDebugStringConvertible`, `CustomReflectable`, `Decodable` and `Encodable`.
- `Sources/Foundation/String/CharacterSet.swift`: the structure `CharacterSet` with the six
  members of D74; a set is a set of scalar values or one of the four named sets.
- `ThirdParty/swift-overlay/Sources/Foundation/Bridging.swift`: the bridge of `Substring`, by way of `String`
  (D71, K11); `Sources/Foundation/Bridge/StringMembers.swift`: `init(stringLiteral:)` with the
  three literal conformances; `ThirdParty/swift-overlay/Sources/Foundation/StringCodeUnits.swift`:
  `String.init(utf16CodeUnits:count:)`, which the probes of A34 write the second text of a
  comparison with (its own behavior is A36), as the `String` of the object `init(characters:length:)` makes of the same
  units (the overlay of swiftlang/swift, release 5.4,
  `stdlib/public/Darwin/Foundation/NSStringAPI.swift`).
- `NSRange` with `init()`, `init(location:length:)`, its two fields and `NSNotFound`
  (`Sources/Foundation/Bridge/include/Foundation/NSRange.h`); `BitwiseCopyable`, `Sendable`
  and `SendableMetatype` come with a C structure of two integers.
- `String.CompareOptions`, its eight constants, `init(rawValue:)` and its conformances are
  swift-foundation's (`FoundationEssentials`, exported by the target's Foundation); the
  vendored declaration is changed to state `BitwiseCopyable` and `@frozen`, which upstream
  leaves out where the type is not the system's (`ThirdParty/swift-foundation/README.md`).
- The conformances of `NSMutableString` are all inherited from `NSString`; none to `Sendable`
  (K8).

What is not implemented and says so (PROMPT.md §2.3 item 2): every call the pages answer with
an exception (N1, N15), named after the member that was called; an encoding that is none of the
eleven constants, in every member that takes one; and what `Bridge/NSString.m` leaves of
`getBytes` and of the comparison with a locale.

Where the rules come from. The oracle's answers decide every case it recorded. Between and
beyond them the implementation follows Apple's open sources, which is recorded in each file:
comparing, searching, the hash, capitalizing and the range of a composed character sequence
follow `Sources/CoreFoundation/CFString.c` of swiftlang/swift-corelibs-foundation, the path
members except `path(withComponents:)` and `isAbsolutePath` follow
`Sources/FoundationEssentials/String/String+Path.swift` of swiftlang/swift-foundation, and the properties of characters (categories, case mappings,
canonical decompositions, combining classes, grapheme breaking) are the standard library's
for the characters version 16.0 of the Unicode Character Database assigns; a later character
is unassigned (O-U, A32). CoreFoundation reads its own tables of character properties, which are data files of the
system; where one of them differs from the standard library's property the goldens show it
only for the characters they hold (N18). Capitalizing and final sigma use the standard library's
general categories for characters that are passed over and the recorded set for cased letters (O-S).

- `Sources/Foundation/String/NSStringAdditions.swift` (ADR-0142): `NSRange.init(_:in:)` and
  `NSString.localizedStringWithFormat(_:_:)`, both without a selector. Range conversion uses
  the target's UTF-16 offsets, including offsets relative to a slice (H4) and an endpoint
  inside a surrogate pair (H5). Localized formatting uses the shared string formatter with
  the current locale (H19) and constructs the result through the receiving class (H10).
- The API index assigns `NSString`, `NSRange` and `_NSRange` to this area. Their compile
  probes are `compile_class_NSString`, `compile_typealias_NSRange` and
  `compile_struct__NSRange`, respectively. The two added members are covered by
  `compile_range_init_region_in` and `compile_localizedStringWithFormat`.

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
  UTF-16, and returns `nil` when they are not valid in that encoding [Sinit]. Contradicted for
  ASCII [Or]: a byte above 0x7F read as ASCII gave a string, not `nil` (O-L, A2).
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
  Contradicted in part [Or47]: a line feed at the start was not skipped (V2). [Or]: a carriage
  return was not skipped either, and `integerValue` gave the extremes of `Int` on overflow.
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
  as `Á` becomes `A` in ASCII [Senc]. [Or]: the mark is written for `NSUTF16StringEncoding` and
  `NSUTF32StringEncoding` only, as FF FE and FF FE 00 00 before little-endian units, and not
  for the constants that name a byte order (O-E).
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

### The two members of ADR-0142

`NSRange.init(_:in:)` has no page on developer.apple.com: neither page of `NSRange` ([R], the
Swift type alias, and F/nsrange-c.struct, the C structure) lists it, and the URLs a page of it
would have return nothing (tried 2026-12-13). All that is known of it comes from Apple's open
source, [OvlR] and [Std], so PROMPT.md §2.3a lets the area declare it, and no line in
`docs/known-gaps.md` is needed. Its `api-docs` entry points at [OvlR] and has no availability.

- D75. By [OvlR]: the initializer is generic over a range expression `R` and a string type `S`
  (any `StringProtocol`, so a `String` or a `Substring`), with the bounds of `R` the index type
  of `S`. It first resolves the expression against the target (`relative(to:)`), so a
  partial range (`i...`, `..<i`, `...i`) is completed with the target's own bounds and a closed
  range `a...b` becomes `a..<` the index after `b`, where "after" steps by one `Character` of
  the target. It then turns the two indexes into UTF-16 offsets and makes the range from them:
  the location is the lower offset and the length the difference.
- D76. By [Std]: the offsets are counted in the target's `utf16` view from the target's own
  start index. For a `Substring` this is the start of the substring, not of the string it was
  cut from; so the same two indexes give different locations with the string and with a
  substring of it. Nothing in either file clamps, checks or rounds the indexes.
- D77. The result is a value of the C structure: no `NSNotFound` appears unless a field
  happens to have that value; the empty expression `i..<i` gives length 0 at the offset of `i`.
- D78. `localizedStringWithFormat(_:_:)` is a class method that takes the format as an
  `NSString` and the arguments as a variadic list of `CVarArg`, and returns `Self`; available
  from iOS 8.0 [LSF]. The Swift page has a declaration only.
- D79. By the Objective-C twin of [LSF]: it substitutes the arguments into the format as
  `init(format:locale:arguments:)` does with the user's current locale. The locale changes the
  decimal separator of numbers, and objects are described with their locale-aware description
  where they have one. The page's example gives a comma as the separator of `%f` in a French
  locale and a point in an American one. A `nil` format raises an exception in Objective-C; the
  Swift signature takes a non-optional `NSString`, so a Swift caller cannot pass one.
- D80. The page does not say which class the result is when the receiver is `NSMutableString`
  (the declaration returns `Self`), nor what the format members do with specifiers that have no
  matching argument. The directives themselves are those of `String(format:)`, which
  `Foundation/String` covers; this area records only that the method agrees with it on
  locale-free input (H9).

### The two members the H probes need

- D81. Foundation gives the Swift `String` the `CVarArg` conformance, so a `String` can be
  passed where a variadic list of `CVarArg` is taken ([Str] lists the conformance; the
  overlay declares it in
  https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/String.swift).
- D82. `Range<String.Index>` has a failable initializer from an `NSRange` and the string it
  indexes, in one form taking a `String`
  (https://developer.apple.com/documentation/swift/range/init(_:in:)-5cclx, iOS 8.0) and one
  generic over `StringProtocol`
  (https://developer.apple.com/documentation/swift/range/init(_:in:)-5qfor, iOS 13.0). Both pages
  have declarations only. The open-source overlay [OvlR] counts the offsets in the target's
  `utf16` view and returns `nil` for `NSNotFound` or a bound it cannot place; the simulator
  decides the edge cases (H13 to H16).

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

### Character sets

- D74. A `CharacterSet` is a set of Unicode scalars. `init()` makes the empty set;
  `init(charactersIn:)` with a `String` makes the set of the characters in that string;
  `whitespaces` holds the characters of the general category Zs and U+0009;
  `whitespacesAndNewlines` those of the categories Z*, U+000A to U+000D and U+0085;
  `decimalDigits` those of the category of decimal numbers; `letters` those of the categories
  L* and M* [CS]. The pages do not say which version of Unicode decides a category (A19).

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- Record Swift values only: `Bool`, `Int`, `String`, arrays and string-keyed dictionaries of
  them. Never hand an `NSString`, an `NSMutableString`, an `NSRange`, a `Data`, or a
  `ComparisonResult` to the recorder (`nashi-probe-author.md` R58).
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
- Hash values are recorded as equalities between two hashes (D23). A33 alone records the
  value, with `String(x)`, since it is word-sized and the recorder keeps integers only within
  ±2^53. D23 lets the value change with the system release: such a golden holds for the
  pinned runtime only.
- Where an item says the text is made with `init(characters:length:)`, the probe builds an
  array of `unichar` (a pair of surrogates for a scalar beyond the basic plane) and never
  passes the text through a `String`: `init(string:)` of a bridged `String` changes a text
  that begins with U+FEFF (O-S), and a `String` replaces a lone surrogate (B4). A probe of
  A31 to A33 does not make its receiver with `NSString(string: String(scalar))`.
- Identity is observed with `===` on two objects that are both alive at that point
  (`nashi-probe-author.md` R67); the items that use it say so.
- A character set is built in the probe from the characters the item names
  (`CharacterSet(charactersIn:)`) or is one of `.whitespaces`, `.whitespacesAndNewlines`,
  `.decimalDigits`, `.letters`; an item never depends on the full membership of a predefined
  set, but for A19, which records the two whitespace sets whole over the domain it names.
- Text outside ASCII is written in the probe with `\u{...}` escapes, so that the source file
  itself fixes the spelling (precomposed or decomposed).
- Nothing in this area reads the user's locale, the time zone, the file system, or the home
  directory. The path members get only literal text.
- On Linux the probes of the area are built for the Nashi target against the declarations
  under "What Nashi declares" once the area is listed (PROMPT.md §6.3). A probe may
  use of `CharacterSet` only the six members D74 names, and of other areas only what the
  target's Foundation already declares; whether a statement builds is found with
  `harness/build-request`, not from this memo. The forms `x as Any as? NSString` and
  `x as AnyObject as? NSString` reach the bridge through a dynamic cast and are separate items
  (B7) for that reason.
- A domain that R68 asks to be recorded whole (the items of A that say "whole") is recorded as
  arrays in the order of the domain, one element for each point with none left out, cut into
  as many records as the time limit of a probe needs; an element that would be `nil` is
  recorded as -1 or as an empty array, as the item says.
- Items marked "may end the process" can raise an Objective-C exception or trap on iOS: such a
  call is observed alone, after every other value of its case has been recorded, and is
  handled by `nashi-probe-author.md` R64 if it does end the process. The calls under "Ended the
  process" are not made at all.
- An item is a group for reference, not one behavior. Each case an item lists (one input, one
  option, one member on one kind of receiver) is a behavior of its own with an answer of its
  own, and the cases of one item often have open answers that do not depend on each other;
  PROMPT.md §7.1 and `nashi-probe-author.md` R19 apply to the case, not to the item. The inputs an
  item names are the classes of input the area has: nothing is to be observed with a class of input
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

### H: NSRange(_:in:) and localizedStringWithFormat (ADR-0142)

Each item states the inputs and the values that tell the open answers apart. Ranges are recorded
as "Means of observation" says. No probe of `localizedStringWithFormat(_:_:)` may depend on the
current locale (PROMPT.md §7.1): its formats hold only literal text, `%@` with `String` or
`NSString` arguments, `%%`, and positional `%n$@`, whose output no locale changes by D79. Whether
`%d` is also free of the locale (digits other than ASCII in some locales) is not asked; see N31.
H19 to H24 also use `%@` with an object of the probe's own, whose descriptions do not read the
locale they are given and only say whether there was one. H23 and H24 call `String(format:)`
with no locale and with a `nil` one; by [fmt] the first names no locale, and neither object
reads one.

- H1. `NSRange(s.startIndex..<s.endIndex, in: s)` and `NSRange(s.startIndex..., in: s)` for
  `s` = `""`, `"abc"`, `"e\u{301}x"` (a combining mark), `"a😀b"` (a pair of surrogates),
  `"🇯🇵"` (two regional indicators): by D75 the location is 0 and the length the UTF-16 count
  (0, 3, 3, 4, 4). The oracle records those ranges in
  `h1_whole_half_open` and `h1_whole_partial_from`.
- H2. Partial and closed ranges on `"a😀b"`: `..<i`, `...i` and `i..<j` and `i...i` where `i` is
  the index of the emoji (from `s.firstIndex(of: "😀")!`) and `j` the index after it. By D75:
  `..<i` is `{0, 1}`, `...i` is `{0, 3}`, `i..<j` is `{1, 2}`, `i...i` is `{1, 2}`.
  The oracle confirms them in `h2_partial_up_to`, `h2_partial_through`, `h2_half_open_emoji`,
  and `h2_closed_emoji`, and records `{1, 0}` in `h2_empty_at_emoji`.
- H3. A closed range over a cluster of several scalars: `s` = `"xe\u{301}y"`, `i` the index of
  the second `Character`; `i...i` gives `{1, 2}` by D75 (the step is a `Character`), and
  `i..<s.unicodeScalars.index(after: i)` gives `{1, 1}`. The oracle confirms both in `h3_closed_cluster` and
  `h3_upper_inside_cluster`.
- H4. A `Substring` target (D76): `let s = "hello world"; let sub = s[s.index(s.startIndex,
  offsetBy: 6)...]`; `NSRange(sub.startIndex..<sub.endIndex, in: sub)` gives `{0, 5}` by D76,
  and the same indexes with `in: s` give `{6, 5}`. The oracle confirms both in `h4_substring_target`.
- H5. Indexes of views finer than a `Character` (allowed because `String.Index` is shared):
  on `"a😀b"`, the index `s.utf16.index(s.startIndex, offsetBy: 2)` (inside the pair) as the
  upper bound of `s.startIndex..<that`. The oracle preserves this UTF-16 boundary and records
  `{0, 2}` in `h5_upper_inside_pair`.
- H6. Agreement with the round trip: for `s` = `"a😀b"` and the range `r` of H2's `i..<j`,
  the oracle records `Range(NSRange(r, in: s), in: s) == r` as true in `h6_round_trip`.
  The initializer of the reverse conversion is D82.
- H7. The oracle records `"a and b"` for `"%@ and %@"` with two Swift string literals in
  `h7_two_objects` and `"tea with milk"` for two Swift string variables in `h7_string_variables`.
- H8. Positional and percent directives: format `"%2$@-%1$@ 100%%"` with `"x"`, `"y"`: `"y-x
  100%"`, recorded in `h8_positional_percent`.
- H9. The oracle records agreement with `String(format:)` for two Swift string arguments in
  `h9_agrees_two_objects` and for positional and percent directives in `h9_agrees_positional`.
  With a decomposed `NSString` argument, both results contain the UTF-16 units `[101, 769]`
  in `h9_agrees_nsstring_argument`.
- H10. A call with `"%@"` and `"a"` produces a mutable result on `NSMutableString`
  (`h10_class_mutable_receiver`) and an immutable result on `NSString`
  (`h10_class_immutable_receiver`).
- H11. An empty format, and a format without directives with extra arguments: `""` with no
  argument gives `""` (`h11_empty_format`); `"abc"` with `"x"` gives `"abc"`
  (`h11_extra_argument`).
- H12. Text beyond ASCII in the format and in an argument: format `"é%@"` with `"😀"` gives the
  units `[0xE9, 0xD83D, 0xDE00]` in `h12_beyond_ascii`.
- H13. On `"a😀b"`, the oracle records UTF-16 bounds `[1, 3]` for `{1, 2}` in
  `h13_range_pair` and `[4, 4]` for `{4, 0}` in `h13_range_empty_at_end`. It records a nil
  result for `{3, 2}` in `h13_range_past_end`.
- H14. The oracle records a nil result for `{NSNotFound, 0}` on `"abc"` in
  `h14_range_not_found`.
- H15. The oracle preserves a bound inside a surrogate pair on `"a😀b"`. It records offsets
  `[0, 2]` for `{0, 2}` in `h15_range_ends_inside_pair` and `[2, 4]` for `{2, 2}` in
  `h15_range_starts_inside_pair`.
- H16. With the slice of `"hello 😀 world"` starting at offset 6, converting `{0, 2}` and
  subscripting the slice by the result gives `"😀"` in `h16_range_substring`. The offsets are
  relative to the slice.
- H17. A negative field in the reverse conversion, on `"abc"`: `{-1, 1}` and `{1, -1}` each
  ended the process on the oracle ("Ended the process"), so no probe of them is kept. The
  nearest inputs without a negative field are `{0, 1}` in `h17_range_zero_location`, `{1, 0}`
  in `h17_range_zero_length` and `{0, 0}` in `h17_range_zero_both`. Each records whether the
  result is nil and, if it is not, its UTF-16 bounds. The oracle records bounds `[0, 1]` for
  `{0, 1}`, `[1, 1]` for `{1, 0}`, and `[0, 0]` for `{0, 0}`.
- H18. `%@` of `NSArray(object: NSNumber(value: 1.5))` through `String(format:locale:_:)`, the
  initializer D79 names for this method. The oracle records the same text,
  `(\n    "1.5"\n)`, with `fr_FR` and with a `nil` locale in
  `h18_explicit_locale_array_number`. The number inside the array retains its decimal point
  in both calls, limiting D79's description of locale-aware object formatting: the array's
  number is not localized in this case.
- H19. `%@` of an object that overrides `description` (`"plain"`) and answers
  `descriptionWithLocale:` with `"withLocale"` or `"nilLocale"` by whether the argument is nil.
  The oracle records `"withLocale"` from `localizedStringWithFormat(_:_:)` in
  `h19_object_with_locale_description`, consistent with D79 for this object.
- H20. The boundary of H19: an object with `description` only, in the format `"<%@>"`; by D79
  `"<plain>"`, which the oracle records in `h20_object_without_locale_description`.
- H21. With the object of H19 as the sole element of an `NSArray`, the oracle records
  `(\n    plain\n)` from `localizedStringWithFormat(_:_:)` in
  `h21_array_element_locale_description`. The text contains the element's plain description.
- H22. Which description method the formatter calls on the array argument itself: an `NSArray`
  subclass (no elements) whose `description` gives `"plain"`, whose `description(withLocale:)`
  gives `"withLocale"` or `"nilLocale"`, and whose `description(withLocale:indent:)` gives
  `"indentWithLocale"` or `"indentNilLocale"`, under `%@` in
  `localizedStringWithFormat(_:_:)`. The oracle records `"withLocale"` in
  `h22_array_subclass_description_method`, showing that the formatter calls
  `description(withLocale:)` with a non-nil locale on the array argument itself. H18 and H21
  record ordinary descriptions for the individual number and custom object inside an array.
- H23. For the object of H19, both `String(format:)` (key `format`) and
  `String(format:locale:_:)` with a nil locale (key `nilLocale`) record `"nilLocale"` in
  `h23_object_description_without_locale`. Both call `descriptionWithLocale:` with nil.
- H24. For the array subclass of H22, the same two calls both record `"nilLocale"` in
  `h24_array_subclass_without_locale`. Both select the one-argument
  `description(withLocale:)` and pass nil.

### A: asked after the run

Items that the answers of [Or] ("Observed") leave open, or whose answer is one datum for each
point of a domain that no rule known to this memo generates. For the second kind
`nashi-probe-author.md` R68 applies: the domain is recorded whole in public probes, and until it is,
the implementation of that member is not finished. Such items say "whole" and name the domain. A
hypothesis stated here is a way to choose inputs, not a statement about Apple's behavior.

- A1. `NSString()` (D5): its length (0), `isEqual(to: "")`, its `hash` against that of a
  literal `""`, and `NSString() is NSMutableString` (A22).
- A2. Bytes above 0x7F read as ASCII (D9 is contradicted for them, O-L). Whole: each byte from
  0x80 to 0xFF, alone, through `init(data:encoding:)` with `NSASCIIStringEncoding`, recorded
  as the one code unit of the result, or -1 for `nil`. [Or] has two points, 0xC8 and 0xE9,
  both the code unit of the same value. The same 128 bytes through
  `init(bytes:length:encoding:)` and `init(cString:encoding:)` (open: whether the three
  initializers agree). The other direction: `data(using: NSASCIIStringEncoding)` of each of
  U+0080 to U+00FF, as a `Bool` for `nil`, whole.
- A3. Mac OS Roman. Whole: each byte from 0x00 to 0xFF, alone, through `init(data:encoding:)`
  with `NSMacOSRomanStringEncoding`, recorded as the code units of the result (an array, since
  a byte may give more than one unit, and empty for `nil`); and for each of those 256
  strings, the bytes `data(using:)` gives back. [Or] has one point, U+00E9 and the byte 0x8E.
  Then, whole over U+0080 to U+00FF and over the code points the first record produced:
  whether `canBeConverted(to:)` is true.
- A4. ISO Latin 1. [Or] has the bytes 0x80 to 0xFF, each read as the code unit of its value.
  Whole: the bytes 0x00 to 0x7F the same way, and `data(using: NSISOLatin1StringEncoding)` of
  each of U+0080 to U+00FF as the byte, or -1. U+0100 and U+20AC (open: `nil`).
- A5. Lossy conversion (D45, O-E). The byte or bytes a character becomes when it cannot be
  written in the encoding is a table: [Or] has `Á` to `A`, `é` to `e`, `ß` to `s`, `日` to `?`,
  U+0301 after `a` to `?`, U+1F600 to one `?`. Whole, for each of `NSASCIIStringEncoding`,
  `NSISOLatin1StringEncoding` and `NSMacOSRomanStringEncoding`: for every scalar from U+0080
  to U+FFFF outside U+D800 to U+DFFF, the bytes of `data(using:allowLossyConversion:)` with
  `true` for the string of that one scalar. Beyond the basic plane the first and the last
  scalar of each plane from 1 to 16 (open: one `?` each, as U+1F600). A lone high and a lone
  low surrogate with each of the three encodings and with UTF-16 and UTF-32 (open: `nil`, as
  UTF-8 gave, or bytes). Hypothesis that fits the six points, for choosing where a table could
  give way to a rule: the first ASCII letter of a decomposition, otherwise `?`; `ß` to `s`
  fits no decomposition, so the records decide.
- A6. The order without options (C1 to C3, O-C). Two rules fit [Or]: (a) both sides are
  decomposed canonically and compared scalar by scalar by code point; (b) letters are compared
  first and marks only to break a tie. Pairs on which they differ, each also reversed:
  `"\u{E9}a"` against `"eb"` ((a) descending, (b) ascending); `"\u{E9}"` against `"ez"`;
  `"e\u{301}"` against `"f"`; `"\u{E9}"` against `"e\u{302}"`; `"a\u{301}"` against
  `"a\u{300}"`; U+FF41 against `"b"`; U+00C5 against `"B"`; U+FB01 against `"fi"` and against
  `"fj"` (a compatibility form, not a canonical one); U+F900 against U+8C48, its canonical
  equivalent (open: same) and against U+9000; U+AC00 against U+1100 followed by `"z"`. With
  `literal`: U+FFFF against U+10000 and U+E000 against U+1F600 (open: by code unit, descending
  for both, or by code point as without the option).
- A7. `caseInsensitive` beyond C4 (O-C: `ß` equals `SS`, final sigma equals sigma, U+0130 is
  after `i`). Comparison of: U+0130 against `"i\u{307}"`; U+FB01 against `"FI"`; U+01C5 against
  U+01C6 and against U+01C4; U+212A (Kelvin) against `"k"`; U+0131 against `"I"`; U+1E9E
  against `"ss"`. Search with the option: `"STRASSE"` for `"ß"` (open:
  `{4, 2}` or not found); `"ss"` for `"ß"` with `anchored`; `"aß"` for `"S"` (open: found
  inside the folded letter or not).
- A8. `numeric` beyond C5 (O-C). `"a\u{FF12}"` against `"a10"` (ascending if the full-width
  digit counts as the number 2, descending if it is a plain character); `"a007b"` against
  `"a7a"`; `"a1"` against `"a01"` and the reverse with `[.numeric, .forcedOrdering]` (O-C has
  one direction: the longer run is after); `"a2b10"` against `"a2b9"`; a run of digits against
  a longer run of zeros (`"a0"` against `"a000"`); `"1.5"` against `"1.10"` at the start of a
  string.
- A9. `diacriticInsensitive` and `widthInsensitive` beyond C7. Comparison with the first
  option of: `"ø"` against `"o"`, `"ł"` against `"l"`, `"æ"` against `"ae"` (letters without a
  canonical decomposition; open: ordered); `"e\u{301}\u{302}"` against `"e"`; U+3099 after
  U+304B against U+304B (a Japanese voicing mark; open); U+AC00 against U+1100. With the
  second: half-width U+FF76 U+FF9E against U+30AC; U+3000 against a space; U+FF11 against
  `"1"`; U+FFE5 against U+00A5. A search with each option whose match is longer or shorter
  than the argument, recorded as the range.
- A10. Where `hash` reads (C12, O-C). Whole, for a string of one repeated letter of each of
  the lengths 32, 64, 96, 97, 128, 200 and 1000: for every index, whether replacing the unit
  at that index by another letter changes the hash (an array of `Bool` in index order). And
  for the same lengths, that an `NSMutableString` and an object made with
  `init(characters:length:)` of equal content hash like the one made with `init(string:)`.
- A11. Which characters end a word for `capitalized` (D33 contradicted, O-T: a hyphen, a
  digit and a no-break space do, an apostrophe does not). Whole over ASCII: for every
  character `c` from U+0020 to U+007E, `capitalized` of `"a"`, `c`, `"b"`, recorded as the
  code units of the result. Beyond ASCII, the same three-character form with U+2019, U+00B7,
  U+00AD, U+0301, U+200B, U+200D, U+2014, U+3000, U+0660, U+65E5, U+1F600 and U+00DF. Hypothesis
  for choosing more inputs: a cased letter starts a word unless the nearest character before
  it that Unicode does not call case-ignorable is a cased letter. Also: `"ǆ"` in the middle of
  a word after uppercase letters (`"AǄB"`), `"ﬁx"` (open: `"Fix"`, or the ligature kept), and
  a word of one titlecase letter U+01C5. Whole beyond ASCII (N19): for every scalar `c` of
  the basic plane, of U+10000 to U+1FFFF and of U+E0000 to U+E0FFF, the last code unit of
  `capitalized` of `"a"`, `c`, `"b"` (whether `c` ends the word) and of `c`, `"b"` (whether
  `c` counts as a cased letter before `"b"`), recorded as runs of equal answers.
- A12. What the numeric members skip at the start (V2, O-V). Whole: every code unit from
  U+0000 to U+FFFF (the surrogates alone among them) and every scalar from U+10000 to U+1FFFF
  and from U+E0000 to U+E0FFF, each before `"5"` for `integerValue` and `doubleValue`, before
  `"y"` for `boolValue`, and between `"-"` and `"5"` for `integerValue`, the string made with
  `init(characters:length:)` so that nothing is taken from its start first (N26); the
  category Zs, U+0009, U+000B, U+000C, U+001C to U+001F, U+0085, U+180E, U+2028, U+2029,
  U+200B and U+FEFF are points of that domain and not its extent. After a
  sign (O-V: `"- 5"` is -5 for the integer members only): `"+ 5"`, `"-\t5"`, `"-\u{A0}5"`,
  `"- - 5"`, `"-\n5"` for `intValue`, `integerValue` and `longLongValue`.
- A13. Which digits count (V4, O-V: full-width and Arabic-Indic digits do). For the three
  integer members and `doubleValue`: U+0967 U+0968 (Devanagari), U+06F1 U+06F2, U+0E51 U+0E52
  (Thai), U+1D7CF U+1D7D0 (beyond the basic plane), `"1"` followed by U+FF12 (mixed), U+00B2
  (a superscript, not a decimal digit), U+2160 (a Roman numeral), U+4E00 U+4E8C (ideographs).
  For `doubleValue` also: U+FF11 `"."` U+FF15; U+FF11 U+FF0E U+FF15 (a full-width period);
  `"1"` U+066B `"5"`; `"1e"` U+FF12; U+FF0D `"5"` and U+2212 `"5"` (other minus signs). For
  `boolValue`: U+FF11 alone, and U+0660 followed by `"y"`.
- A14. `boolValue` after zeros and signs (D43 contradicted, O-V). `"0y"`, `"00t"`, `"0Y"`
  (zeros without a sign: true by D43; false if a letter counts only as the first character
  after the whitespace), `"+0y"`, `" +1"`, `"+ 1"`, `"--1"`, `"+-1"`, `"-0"`, `"-00"`, `"1y"`,
  `"2"`, `".1"`, `"+.1"`, `"0x1"`, `"y1"`, `"Yes"`, `"tRUE"`.
- A15. The notation of `doubleValue` and `floatValue` beyond V3 and V4. `"1E3"`, `"1e-2"`,
  `"1e+2"`, `"1e 2"`, `"1.5.2"`, `"1_000"`, `"0x1p3"`, `"1d3"`, `"1e400"` and `"-1e400"`
  (the infinities by D41), `"4.9e-324"`, `"2e-324"` (open: 0 or the smallest subnormal),
  `"1.7976931348623159e308"` (open: infinity or the largest finite value),
  `"9007199254740993"` (the nearest `Double`), `"0.1000000000000000055511151231257827"`; each
  recorded with `String(x)`. For `floatValue`: `"1.000000178813934316171875"`, which is just
  below the middle of two neighbouring `Float` values and whose nearest `Double` is that
  middle (open: the lower `Float` if the text is read as a `Float`, the upper if a `Double`
  is read and then narrowed); `"1e-46"`; `"3.4028235e38"` and `"3.4028236e38"`.
- A16. Which characters an extension may hold (P5, P8, O-P: a separator and a space make
  `appendingPathExtension` answer `nil`, and `"a.t xt"` has no extension). Whole over ASCII:
  for every character `c` from U+0020 to U+007E, whether
  `("a" as NSString).appendingPathExtension("t" + c + "x")` is `nil`, and the `pathExtension`
  of `"a.t"`, `c`, `"x"`. Beyond: the extensions `"t."`, `"."`, `".."`, `"t\u{A0}x"`, `"é"`,
  U+1F600, U+3000 inside, and a tab; the receivers `"a."`, `".a"`, `"a/."`.
- A17. Leading periods and separators (P5, P3, O-P: `"..a"` and `".tiff"` have no extension,
  `".scratch.tiff"` has one). `pathExtension` and `deletingPathExtension` of `".a"`, `"...a"`,
  `"..a.b"`, `".a."`, `"a..b"`, `"/x/..a"`, `"a.b."`, `"."` followed by 300 letters.
  `pathComponents`, `lastPathComponent` and `deletingLastPathComponent` of `"///"`, `"/a//"`,
  `"a///b"`, `"~"`, `"~/"`, `"~a/b"`.
- A18. Composed character sequences beyond Q2 (O-Q). At each index of: three regional
  indicators (open: how the odd one is grouped); `"\n\r"`; a base with U+FE0F; the keycap
  sequence `"1\u{FE0F}\u{20E3}"`; `"a\u{200D}b"` (a joiner between letters; open: one
  sequence or three); a flag made of tag characters (U+1F3F4 and six tags with U+E007F);
  U+0915 U+094D U+0937 (N13); U+0E01 U+0E33 (Thai with SARA AM); a Hangul syllable U+AC00
  followed by the jamo U+11A8; a lone low surrogate followed by a mark; two U+200D in a row
  between emoji.
- A19. `CharacterSet` as this area needs it (D74), observed through the string members that
  take a set. Whole over the domain of A12 (every code unit of the basic plane, the scalars
  from U+10000 to U+1FFFF and from U+E0000 to U+E0FFF): whether `rangeOfCharacter(from:)` of
  the string of that unit or scalar alone, made with `init(characters:length:)`, finds it with
  `.whitespaces`, and with `.whitespacesAndNewlines`. `.decimalDigits` with `"5"`, U+FF15, U+0665, U+00B2,
  U+2160 and U+1D7CF; `.letters` with `"a"`, U+0301, `"5"`, U+65E5, U+01C5 and U+1D400.
  `init(charactersIn:)` with a string that repeats a character, with a decomposed `é` (two
  members, O-F), with U+1F600 (one member, O-F), and with the empty string (the same as
  `init()`, which finds nothing: O-F has the empty set through one of the two only).
  `trimmingCharacters(in:)` of `"a\u{301}"` with a set that holds U+0301, and of `"e\u{301}x"`
  with a set that holds `e`.
- A20. `maximumLengthOfBytes(using:)` with the other constants (E9, O-E: one byte a code unit
  for ASCII, three for UTF-8, two for UTF-16, four for UTF-32): `"abc"` and U+1F600 with each
  of the eleven constants.
- A21. `fastestEncoding` and `smallestEncoding` beyond E10 (N11, O-E). U+00D0 (in ISO Latin 1,
  not in Mac OS Roman); U+03C0 (in Mac OS Roman, not in ISO Latin 1); `"é"` with U+03C0; 300
  ASCII letters; `"abc"` made with `init(data:encoding:)` from UTF-16 data; a mutable string
  that held `"é"` and was set to `"abc"`; a `String` of ASCII bridged with `as`.
- A22. Where the answer of M10 changes (O-M). For `init(string:)` and for a typed literal:
  ASCII text of every length from 0 to 16, and of 20 and 30, each recorded as
  `x is NSMutableString`; three characters outside ASCII (`"日本語"`); for the copy of a
  mutable string the lengths 0, 7, 8, 12 and 16. A repeated `a` samples the length with one
  letter only, so the domain is recorded whole (N23): for `init(string:)` and the copy of a
  mutable string, every text of 1 to 16 units that is `a` but for one code unit from U+0000
  to U+007F at any index, every text of 1 to 16 copies of one such unit, for `init(string:)`
  every text of 2 to 12 units that is `a` but for any two such units last, and every text of
  1 to 12 units that is `a` but for one unit from U+0080 to U+FFFF last, with each scalar
  beyond the basic plane alone; for a typed literal, texts of 1 to 12 units of sixteen kinds
  of ASCII text (a NUL among them) and with one unit outside ASCII last. No mutating member is called on an object
  that was made as immutable: what such a call does is "Not probed" (N15).
- A23. Malformed UTF-8 beyond L5, through `init(bytes:length:encoding:)` and
  `init(data:encoding:)`: a lone continuation byte; F4 90 80 80 (above U+10FFFF); a five-byte
  form; C0 80; EF BF BE (U+FFFE, a noncharacter; open: kept); the mark EF BB BF through
  `init(bytes:length:encoding:)` and `init(utf8String:)` (dropped by `init(data:encoding:)`,
  O-L; open for the other two) and the mark alone.
- A24. UTF-16 and UTF-32 input beyond L8 (O-L). `NSUTF16StringEncoding`: the two bytes of a
  mark alone; one byte; a lone high surrogate; the mark in the middle of the data (open: kept
  as U+FEFF). `NSUTF32StringEncoding` and the two constants that name an order: the value
  0x110000, the value 0xD800, five and seven bytes, the mark alone.
- A25. A lone surrogate written out (E5, E7, O-E: `canBeConverted(to:)` is true for UTF-8 and
  UTF-16; the UTF-8 data is `nil`): the bytes of `data(using:)` with `NSUTF16StringEncoding`,
  the two UTF-16 constants that name an order, and `NSUTF32StringEncoding` (open: `nil`, the
  unit as it is, or U+FFFD), and `lengthOfBytes(using:)` of the same receiver with UTF-8.
- A26. `NSIntersectionRange` with an empty range (G6, O-G: `{2, 0}` with `{0, 5}` gave
  `{2, 0}`, adjacent ranges `{0, 0}`). `{0, 5}` with `{2, 0}` (the other order); `{3, 0}`
  with `{3, 4}` and the reverse; `{5, 0}` with `{0, 5}` and the reverse; `{2, 0}` with
  `{2, 0}`; `{0, 0}` with `{0, 0}`. `NSUnionRange` of `{2, 0}` with `{0, 5}`.
- A27. Searching and equivalence beyond F1 (O-F). `"cafe\u{301}"` searched for `"e"` in the
  range `{0, 4}`, which ends between the base and its mark (open: `{3, 1}` or not found);
  the same receiver for `"e"` with `anchored` in the range `{3, 2}` (C13 found the base as a
  prefix; open); `"caf\u{E9}"` for `"e\u{301}"` with `backwards`, and with `[.literal,
  .caseInsensitive]` for `"CAF"`; `"x\u{1F600}y"` for the high surrogate alone, made with
  `init(characters:length:)` and passed as a `String` (open: what reaches the search).
- A28. Replacing and dividing across spellings (O-T). `"cafe\u{301}s"` with `"\u{E9}"`
  replaced by `"E"`, without options: the code units of the result (open: both units of the
  receiver's spelling are replaced), and the count from `replaceOccurrences` with the content.
  `replaceOccurrences` with `anchored` and a replacement that is the target (`"aab"`, `"a"` by
  `"a"`: the count).
- A29. Case mapping beyond T2 (O-T). `lowercased` of `"Σ"`, `"ΑΣ."`, `"ΑΣΑ"`, `"Σ Σ"`;
  `uppercased` of U+0149, U+01F0, U+0390, U+1F80; both of a string that holds a lone
  surrogate, recorded as the `utf16` code units of the result; `uppercased` of `"i"` and
  `lowercased` of `"I"` (no locale: `"I"` and `"i"`). Whole for the final sigma (N19): for
  every scalar `c` of the ranges of A11, the code unit that U+03A3 becomes in `lowercased` of
  `c`, U+03A3; of U+0391, `c`, U+03A3; and of U+0391, U+03A3, `c`, recorded as runs.
- A30. `init(string:)` of a bridged `String` that begins with U+FEFF (O-S, N26). O-S has two
  answers, both indirect (`is NSMutableString` of the mark alone, and the sigma after a mark);
  no golden holds the content of such an object. Each case records `length`, the code units
  by `character(at:)`, and `is NSMutableString`. The `String` is built at run time from
  scalars (not a literal typed as `NSString`), and its `utf16` and `utf8` counts are recorded
  beside the answer. The texts: the mark alone; the mark and then `a` repeated n times for
  every n from 1 to 16 and for 20 and 40; two marks; two marks and `a`; three marks and `a`;
  the mark and U+00E9 repeated 1, 6 and 7 times; the mark and U+65E5 repeated 1, 4, 5 and 40
  times; the mark and U+1F600; `a` and the mark; `a`, the mark, `b`; and the mark with `a`
  in a `String` whose storage was first reserved for 64 units (`reserveCapacity`). The same
  texts with `NSMutableString(string:)`, and the mark alone, the mark with `a` and the mark
  with 40 `a` through `s as NSString`. Open answers, and the case that parts them: (a) one
  mark is dropped at every length (length is the `utf16` count less 1 everywhere); (b) every
  mark at the start is dropped (two marks and `a` has length 1, not 2); (c) the mark is
  dropped only up to some size of the `String`, and then whether the size is counted in
  UTF-8 bytes or in UTF-16 units (the mark with 12 and with 13 `a`; with 6 and 7 of U+00E9;
  with 4 and 5 of U+65E5); (d) the form of the storage decides and not the size (the
  reserved `String` against the plain one of the same text); (e) the mark is kept and the
  two answers of O-S have another cause (length equal to the `utf16` count everywhere).
  Hypothesis for choosing the sizes, from Apple's open source and not a statement about the
  simulator: `_bridgeToObjectiveCImpl` in `stdlib/public/core/StringBridge.swift` of
  swiftlang/swift
  (https://github.com/swiftlang/swift/blob/main/stdlib/public/core/StringBridge.swift, read
  2026-12-07) treats a `String` held in the small inline form apart from every other: on the
  main branch only small ASCII text of at most 11 units is handed to CoreFoundation as
  bytes, every other small text is first copied into the library's own storage class, and a
  comment there gives as one reason that CoreFoundation would otherwise delete a mark. Which
  release of that file the simulator's runtime holds is not known. The small form holds at
  most 15 UTF-8 bytes, of which the mark takes 3, which is why 12 and 13 units of ASCII after
  the mark are both asked. A mark that is not first (the last two texts) is open the same
  way: kept, or dropped.
- A31. Lossy conversion of U+FEFF (A5, D45, N26). The whole sweep of A5 made the text with
  `init(string:)`, which had removed the mark, so the point U+FEFF of that table is without
  an answer. The receivers are made with `init(characters:length:)`: the unit 0xFEFF alone;
  `a`, the mark; the mark, `a`; `a`, the mark, `b`. For each, `length` and the code units
  first (open: `init(characters:length:)` keeps the mark at the start, as the sweeps of A12
  and A19 took for granted), then for each of `NSASCIIStringEncoding`,
  `NSISOLatin1StringEncoding` and `NSMacOSRomanStringEncoding`: the bytes of
  `data(using:allowLossyConversion:)` with `true`, whether the same call with `false` is
  `nil`, and `canBeConverted(to:)`. Open answers for the lossy bytes: (a) the byte 0x3F for
  the mark, as for other characters the encoding lacks; (b) nothing written for it (the data
  of the mark alone is empty and of `a`, mark, `b` is two bytes); (c) `nil`; (d) the answer
  depends on the place of the mark (first against inside or last). The lossless call tells
  apart "the encoding lacks it" (`nil`, and `canBeConverted` false) from "the mark is not
  counted as content" (data without it, and true).
- A32. Case and `CharacterSet.letters` for the scalars the standard library's tables do not
  hold (O-S, N28). The case sets O-S recorded hold 52 scalars as cased letters that the
  standard library on the target leaves unassigned: U+1C89 and U+1C8A, U+A7CB to U+A7CD,
  U+A7DA to U+A7DC, U+10D50 to U+10D65, U+10D70 to U+10D85. What each maps to is one datum
  for each scalar and no rule known to this memo gives it, so the domain is recorded whole
  (R68): for every one of the 52 scalars `c`, with the receiver made by
  `init(characters:length:)`, the `utf16` code units of `lowercased`, of `uppercased` and of
  `capitalized` of `c` alone; of `capitalized` of `c`, `c` (the second place of a word); of
  `uppercased` of the `lowercased` result and of `lowercased` of the `uppercased` result
  (which shows a partner outside the 52 without this memo naming one); and whether
  `rangeOfCharacter(from: .letters)` of `c` alone finds it, with the range. Open answers,
  each scalar on its own: the three members leave `c` as it is, or give another scalar, or
  more than one; `.letters` holds it or does not. Hypothesis for reading the records, not
  for the implementation: a scalar the case sets call cased has a partner in at least one
  direction, and `letters` holds what the case sets hold. Nothing is assumed about which
  scalar the partner is. The five scalars that follow the ranges and are still
  unassigned for the standard library are asked the same way, so that the records show the
  edge: U+1C8B, U+A7CE, U+A7DD, U+10D66 and U+10D86 (open: unchanged and in no set).
- A33. The value of `hash` (D23, C12, A10, N27). Every earlier probe records an equality of
  two hashes; this one records the value, as `String(x.hash)`. The texts, of ASCII: the
  empty text, `a`, `abc`, `abcd`, `abcde`, `hello world`, the 26 small letters, and one
  letter repeated 96, 97 and 200 times (A10 holds where a long text is read). Outside ASCII:
  U+00E9 alone; `caf` and U+00E9; U+65E5 U+672C U+8A9E U+5B57 (four units of great value in
  one group); U+00FD and `abc`; `a`, U+00FD, `bc`; U+00FC and `abc` (one below it); U+1F600
  (a pair); U+65E5 repeated 96 and 97 times; and a lone U+D800. Each text is made three
  ways and the three values are recorded apart: `init(characters:length:)`, an
  `NSMutableString` appended to from that object, and (but for the lone surrogate)
  `init(string:)` of a `String`; for `abc`, the 26 letters and the four ideographs also
  `s as NSString`. Open answers and the texts that part them: (a) the value is that of
  `__CFStrHashCharacters` of `Sources/CoreFoundation/CFString.c` of
  swiftlang/swift-corelibs-foundation as written, where each group of four units is joined
  in unsigned 32-bit arithmetic before it is added to the word-sized sum; (b) the same
  function with the group joined at word size: equal to (a) for every ASCII text here,
  different for the four ideographs and for U+00FD first in a group, equal again for U+00FC
  first; (c) another function: different already for `abc`. Also open: that the ways of
  making the object agree in value (A10 has equalities for one repeated letter only), and
  that the value is the same in a second launch (the oracle's repeated run shows it; if it
  is not, no golden can hold the value and the item falls back to N27).
- A34. Case, the three sets and case folding for every scalar Unicode 17.0 added (N28). The
  only record of where the target's data stops is U+A7CE (A32, O-U): it keeps its case and
  is in no set. Nashi treats each 17.0 scalar as unassigned. Which 17.0 scalars the target
  knows is one datum per scalar, and no rule gives it, so the domain is recorded whole
  (R68). The domain is the 4803 scalars whose age is 17.0 in `DerivedAge.txt` of Unicode
  17.0 as Apple's official OSS ships it (swiftlang/swift,
  `utils/gen-unicode-data/Data/17/DerivedAge.txt`; the 47 ranges are written in each
  probe), split into ten probes by range (`a34_age17_<first>_to_<last>`, the CJK block
  U+323B0 to U+33479 in two). For each scalar `c`, with the receiver of `c` alone made by
  `init(characters:length:)`, each probe records: `lowercased`, `uppercased` and
  `capitalized` of `c`, and `capitalized` of `c`, `c` (each `same` when its code units are
  the receiver's, else the code units); `rangeOfCharacter(from:)` with `.letters`,
  `.decimalDigits` and `.whitespaces`; and the raw value of `compare(_:options:)` with
  `caseInsensitive` of `c` against its `lowercased` and its `uppercased` result. Records are
  runs of consecutive scalars with one value. The eight probes outside the CJK blocks also
  record every two scalars of their ranges that compare equal with `caseInsensitive`. Case
  folding then shows even where the case members leave both scalars alone (for example the
  Beria Erfe capitals U+16EA0 to U+16EB8 against the smalls U+16EBB to U+16ED3). Open
  answers, each scalar on its own: (a) unchanged, in no set, equal only to itself (the
  target's data predates 17.0 for it, as for U+A7CE); (b) the 17.0 properties: a partner
  for the cased letters (U+A7CE and U+A7CF, U+16EA0 and U+16EBB), `letters` for the
  letters and ideographs, `decimalDigits` for U+11DE0 to U+11DE9; (c) a mix, e.g. sets
  known but case not, or the other way around. Answered in O-V: (a) for all 4803.
- A35. Composed character sequences and canonical order for every scalar Unicode 17.0 added
  (N28, with A34). The cut at 16.0 also decides, for each 17.0 scalar, whether it extends the
  sequence before it and its combining class in the canonical order a non-literal comparison
  uses. Unicode 17.0 makes 42 of the 4803 marks (U+1ACF to U+1ADD, U+1AE0 to U+1AEB, U+10EFA,
  U+10EFB, U+11B60 to U+11B67, U+1E6E3, U+1E6E6, U+1E6EE, U+1E6EF, U+1E6F5) and gives 34 of
  them a class other than 0 (230; 220 for U+1ADD, U+1AE6, U+10EFA, U+10EFB; 234 for U+1AEB),
  and none of the 4803 a canonical decomposition (`UnicodeData.txt` of Unicode 17.0,
  swiftlang/swift, `utils/gen-unicode-data/Data/17/UnicodeData.txt`), so a decomposition
  decides nothing here and no probe asks for one. Whole, over the domain of A34, each probe
  one member, records by runs as A34 does, receivers made by `init(characters:length:)`:
  `rangeOfComposedCharacterSequence(at: 0)` and `(at: 1)` of `"a"`, `c`
  (`a35_age17_composed_at_0_after_a`, `a35_age17_composed_at_1_after_a`);
  `rangeOfComposedCharacterSequences(for:)` of the first unit of `c`, `"a"`
  (`a35_age17_composed_sequences_c_then_a`); and the raw value of `compare(_:)` of `"a"`, `c`,
  `m` against `"a"`, `m`, `c` for `m` U+0334 (class 1) and U+0301 (class 230)
  (`a35_age17_reorder_overlay`, `a35_age17_reorder_acute`). Open answers, each scalar on its
  own: (a) the target's data predates 17.0 for it as in O-V: `c` stands alone ((0, 1) at 0,
  (1, length of `c`) at 1) and the two texts compare unequal; (b) the 17.0 properties: each of
  the 42 marks joins `"a"` ((0, 1 + length of `c`)), and with U+0334 the 34 of a class other
  than 0 compare `orderedSame`, with U+0301 only the five of class 220 or 234; (c) a mix, e.g.
  the sequences of 17.0 but the classes not. Answered in O-W: (a) for all 4803.
- A37. The other half of the cut at 16.0 (N28, with A34 and A35). Where the target's data
  stops matters also for scalars of age 16.0 or earlier whose properties Unicode 17.0
  changed. The domain is every scalar of age 16.0 or earlier for which `Data/16` and `Data/17`
  of swiftlang/swift (`utils/gen-unicode-data`, the 16 files from the `release/6.2` branch)
  differ in `UnicodeData.txt`, `SpecialCasing.txt`, `CaseFolding.txt` or
  `DerivedCoreProperties.txt`: 696 scalars in 73 ranges, written in each probe. They are
  U+A7D3 and U+A7D5 (17.0 gives them the uppercase partners U+A7D2 and U+A7D4), U+0295
  (Lowercase and Cased added), 8 cuneiform signs (a field of UnicodeData changed), 671
  Indic_Conjunct_Break consonants of the Myanmar, Khmer, Tai Tham, Balinese, Sundanese,
  Javanese and other blocks, and the 14 linkers (for example U+1039, U+17D2, U+1B44) that
  become Extend and Linker. Probes, recorded by runs over the whole domain as in A34 and A35:
  `a37_age16_changed_case_sets` (the three case members, `capitalized` of two, the three
  sets and `caseInsensitive` against the lowercased and uppercased result, as A34; and, over
  U+0295 and U+A7D2 to U+A7D5, every pair that compares equal with `caseInsensitive`);
  `a37_age16_changed_composed_at_0_after_a`, `a37_age16_changed_composed_at_1_after_a`,
  `a37_age16_changed_composed_sequences_c_then_a`, `a37_age16_changed_reorder_overlay` and
  `a37_age16_changed_reorder_acute` (as A35); and two probes of the conjunct rule:
  `rangeOfComposedCharacterSequence(at: 0)` of U+0915, U+094D, `c`
  (`a37_age16_changed_incb_linker_then_c`) and of U+0915, `c`, U+0915
  (`a37_age16_changed_incb_c_between`). Open answers, each scalar on its own: (a) the
  properties of 16.0 (U+A7D3 and U+A7D5 keep their case and compare unequal to U+A7D2 and
  U+A7D4 as the target's data does for them; no conjunct joining); (b) the 17.0 properties;
  (c) a mix. Answered in O-X: (a) for the case members, the three sets and case folding.
- A38. The lower side of the cut: every scalar Unicode 16.0 added (N28, with A32, A34 and
  A35). The memo takes the standard library's properties for the scalars 16.0 assigns, and
  A32 records only 52 of them, the cased letters. Which of the other 16.0 scalars the target
  knows, for case folding, canonical order, composed sequences and the digit and letter sets,
  is one datum per scalar and no rule gives it, so the domain is recorded whole (R68): the
  5185 scalars whose age is 16.0 in `DerivedAge.txt` of Unicode 17.0 as Apple's official OSS
  ships it (swiftlang/swift, `utils/gen-unicode-data/Data/17/DerivedAge.txt`; 47 ranges,
  written in each probe), among them the marks of Kawi, Garay, Todhri and others, the decimal
  digits of Garay, Gurung Khema, Kirat Rai and Ol Onal, and the Egyptian hieroglyph and
  Tulu-Tigalari letters. Five probes `a38_age16_<first>_to_<last>` split the domain by count
  and record as A34 does (the three case members, `capitalized` of two, `.letters`,
  `.decimalDigits`, `.whitespaces`, `caseInsensitive` against the lowercased and uppercased
  result, by runs), and the pairs that compare equal with `caseInsensitive` for each scalar
  a case member changes against every other scalar of the probe. Five probes over the whole
  domain record as A35 does: `a38_age16_composed_at_0_after_a`,
  `a38_age16_composed_at_1_after_a`, `a38_age16_composed_sequences_c_then_a`,
  `a38_age16_reorder_overlay` (U+0334, class 1) and `a38_age16_reorder_acute` (U+0301, class
  230). Open answers, each scalar on its own: (a) the 16.0 properties (a mark joins `"a"`
  and reorders by its class, digits are in `.decimalDigits`, letters in `.letters`, the cased
  letters have partners and fold); (b) the target predates 16.0 for it, as for 17.0 (O-V);
  (c) a mix. The records over the 52 can be read against A32. Answered in O-Y: (a), but for
  the Todhri letters in `letters` and the order of marks of class zero.
- A36. `String.init(utf16CodeUnits:count:)`, the overlay initializer that A34 uses
  only with well-formed units of 17.0 scalars. The page says it makes a string of the first `count` units of
  the buffer; it says nothing of a text that starts with a mark, a lone surrogate, or a
  leading U+FEFF, where the bridging of O-S and A30 surprised. Each probe records the code
  units of the result: `"abc"`, all three (`a36_utf16_units_abc`); U+0301 first, then `"a"`
  (`a36_utf16_units_mark_first`), and alone (`a36_utf16_units_mark_alone`); U+FEFF first
  (`a36_utf16_units_bom_first`); the pair of U+1F600 (`a36_utf16_units_pair`), and its high
  half alone by a count of 1 (`a36_utf16_units_count_splits_pair`); a lone high surrogate
  first (`a36_utf16_units_lone_high`) and a lone low surrogate last
  (`a36_utf16_units_lone_low_last`); a count of 2 of four units
  (`a36_utf16_units_count_short`) and of 0 of three (`a36_utf16_units_count_zero`). Two more
  record whether the result equals, and has the code units of, the `String` of
  `init(characters:length:)` of the same units, U+0301 first and a lone high surrogate first
  (`a36_utf16_units_mark_first_equals_characters`,
  `a36_utf16_units_lone_high_equals_characters`). Open answers: (a) the units as given, each
  lone surrogate and a leading U+0301 or U+FEFF kept; (b) a lone surrogate replaced by U+FFFD;
  (c) a leading mark or U+FEFF dropped or changed, as a decoding with a byte-order mark would;
  the equality probes tell apart whether the two ways agree. Answered in O-W: (b), and the two ways agree.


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
| `CharacterSet`, `init()`, `init(charactersIn:)` | D74, F8, T5 | F8 and T5 (empty set), A19 (repeated, decomposed, beyond the basic plane) | F9, T5, T6, A19 (trimming) |
| `CharacterSet.whitespaces`, `whitespacesAndNewlines` | D74, T6 | A19 (each documented member, the newline characters) | T6, X9 |
| `CharacterSet.decimalDigits`, `letters` | D74, A19 | A19 (digits and letters that are not of the category, beyond the basic plane) | A19 (through `rangeOfCharacter(from:)`) |
| `NSRange.init(_:in:)` | D75, D76, H1, H2 | H1 (empty string, whole string), H3 (a cluster of several scalars), H5 (inside a pair), N30 | H4 (`Substring`), H6 (`Range.init?(_:in:)`, `substring(with:)`) |
| `Range.init?(_:in:)` (both forms) | D82, H6, H13 | H13 (empty at the end, past the end), H14, H15, H17 (zero fields; a negative field ends the process) | H16 (`Substring`), H6 (`NSRange.init(_:in:)`) |
| `String: CVarArg` | D81, H7 | H12 (beyond ASCII), H11 | H8, H9 (`String(format:)`) |
| `NSString.localizedStringWithFormat(_:_:)` | D78, D79, H7, H8, H19 | H11 (empty format, extra argument), H12 (beyond ASCII), H20 (no locale-aware description), H21 (element of an array), H22 (array subclass), N31 | H9 (`String(format:)`), H10 (`NSMutableString`), H18 (explicit locale), H23 and H24 (no locale) |

The items of A extend the rows of the members they name: A1 `init()`; A2 to A5, A23 to A25 the
initializers from bytes and data, `data(using:allowLossyConversion:)` and
`canBeConverted(to:)`; A6 to A9 the `compare` members and the searches with options; A10
`hash`; A11 and A29 the case members; A12 to A15 the six numeric properties; A16 and A17 the
path members; A18 the two composed-sequence members; A20 and A21 the four encoding
properties and estimates; A22 the two classes; A26 the two range functions; A27 and A28 the
searching and replacing members; A30 both `init(string:)` and the cast (the boundary: a mark
first, at each size of the `String`); A31 `data(using:allowLossyConversion:)` and
`canBeConverted(to:)`; A32 the three case members and `CharacterSet.letters`; A33 `hash`; A34 the three case members, `compare(_:options:)`
with `caseInsensitive`, and `rangeOfCharacter(from:)` with three sets; A35 the two
composed-sequence members and `compare(_:)`; A36 `String.init(utf16CodeUnits:count:)`, whose
compile probe is `compile_String_init_utf16CodeUnits_count`.

## Observed

What [Or] recorded, by the items above; every sentence is an oracle observation (PROMPT.md §2.1 item
4). An answer the pages already gave is repeated only where an item called it open. Inputs are those
the item names unless stated.

- O-K. K1 and K2 built and gave the stated types and equal results with and without
  `options:`. K3: the raw values are `caseInsensitive` 1, `literal` 2, `backwards` 4,
  `anchored` 8, `numeric` 64, `diacriticInsensitive` 128, `widthInsensitive` 256,
  `forcedOrdering` 512; the two option types are one; `init(rawValue: 1 << 20)` keeps the bit.
  K5: the three typed literals and the generic cluster literal gave the code units of the
  literal as written (`e` with U+0301 stays two units). K6: a literal typed `NSMutableString`
  builds and `append(_:)` changes it. K7: the three inherited initializers give objects that
  `append(_:)` changes. K10 is true. K11: a `Substring` bridges with `as` to its own code
  units. K12: `hashValue` equals `hash`, and `==` compares content.
- O-L. L4: `init(characters:length:)` keeps lone and reversed surrogates as given. L5: all
  four malformed inputs of `init(utf8String:)` gave `nil`. L6: valid UTF-8 gave its text; a
  length that cuts a sequence gave `nil`; length 0 the empty string; an embedded NUL is a
  character; the byte 0xE9 read as ASCII gave U+00E9. L7: empty data gave the empty string;
  invalid UTF-8 `nil`; a leading EF BB BF is dropped; the Latin 1 bytes 0x80 to 0xFF gave the
  code units 0x80 to 0xFF; the byte 0xC8 read as ASCII gave U+00C8. L8, `NSUTF16StringEncoding`:
  no mark reads big-endian (so little-endian bytes without a mark gave 0x6800 0x6900), either
  mark decides and is dropped, and of five bytes the last is dropped. With the big-endian or
  little-endian constant nothing is detected: a mark of the same order stays as U+FEFF, one
  of the other order as U+FFFE, and the units are read in the named order. L8,
  `NSUTF32StringEncoding`: no mark reads big-endian, either mark decides and is dropped,
  little-endian bytes without a mark gave `nil`, and of six bytes the last two are dropped;
  with a constant that names the order a mark of that order stays as U+FEFF and bytes of the
  other order gave `nil`, with or without a mark. L9: the byte 0xE9 in an ASCII C string gave
  U+00E9. L10: no normalization.
- O-C. C1 and C2: `"a"` is after `"B"`, `"Z"` before `"a"`, `"a"` after `"_"`, U+00E9 before
  `"f"`, a prefix before the longer string, U+FFFF before U+10000, U+E000 before U+1F600; each
  reversed pair gave the reverse. So the order is not by UTF-16 code unit (the last pair) and
  not alphabetical (the first); A6 names the rules that fit. C3: without options the
  precomposed and decomposed spellings of `é`, U+212B and U+00C5, and U+AC00 and its jamo are
  the same; with `literal` each precomposed form is after its decomposition. C4:
  `"straße"` equals `"STRASSE"`, final sigma equals sigma, U+0130 is after `"i"`. C5:
  `"a007"` equals `"a7"`; the 30-digit runs order by their last digit; `"a"` followed by
  U+FF12 is after `"a2"`; `"a"` is after `"1"`. C6: with `[.numeric, .forcedOrdering]` `"a007"`
  is after `"a7"`; `forcedOrdering` alone leaves equal strings the same. C7: each option makes
  its pair the same, and without it the accented and the full-width string come after. C8:
  the range of one decomposed character equals the precomposed argument; an empty range equals
  `""` and is before `"a"`. C9: equal throughout. C11: `isEqual(_:)` is false for a number and
  for `nil`; `==` follows `isEqual(_:)` and calls the two spellings of `é` unequal. C12: the
  four ways of making equal content hash alike; of a string of 200 equal letters a change at
  index 100 changes the hash and a change at index 50 does not, so the hash does not read
  every unit (A10). C13: literal matching throughout, as [Or47].
- O-F. F1: without options each spelling of `é` finds the other, with the length of what the
  receiver holds; with `literal` neither does; `"e"` is not found inside a decomposed `é`.
  F2: `"aaaa"` searched backwards for `"aa"` gave `{2, 2}`. F4: nothing is found in an empty
  range; the anchors are the ends of the range. F5: not found and `false` in all eight cases.
  F6: `"straße"` searched for `"SS"` case-insensitively gave `{4, 1}`; the other options find
  their text; `numeric` changes nothing. F7 follows F1. F9: a set that holds U+1F600 finds
  `{1, 2}` forwards and backwards; the mark alone is found at `{1, 1}`. F10: `caseInsensitive`
  has no effect on a character search (not found).
- O-T. T1: a lone high surrogate before the appended text is U+FFFD in the returned `String`.
  T2: U+FB01 uppercases to `FI`, U+0130 lowercases to `i` and U+0307, the last sigma of
  `"ΟΔΟΣ"` becomes the final form, U+01C6 uppercases to U+01C4, U+10428 to U+10400. T3:
  as [Or47], and U+01C6 at the start of a word becomes the titlecase U+01C5, `"ßa"` becomes
  `"Ssa"`, a no-break space ends a word, runs of spaces are kept. T4: the empty receiver
  gave one empty piece; the empty separator gave the receiver as one piece; `"aaa"` by
  `"aa"` gave `""` and `"a"`; each spelling of `é` as separator splits at the other. T5: the
  empty set and the empty receiver gave one piece; a set that holds U+1F600 splits at the
  pair. T7: the empty range at the end is accepted; a cut inside a surrogate pair gives U+FFFD
  for the lone half in the returned `String`; a cut between base and mark keeps both sides as
  cut. T8: the result is not scanned again; `"aaa"` gave `"ba"`; the empty target changes
  nothing. T9: `anchored` replaces every occurrence that follows the anchor without a gap
  (`"aaab"` gave `"xxxb"`, and backwards `"baaa"` gave `"bxxx"`); `backwards` on `"aaa"` gave
  `"ab"`; an occurrence that crosses the end of the range stays; an empty range changes
  nothing; with `literal` the other spelling is not replaced.
- O-Q. Q1 as stated. Q2: two marks belong to their base; a flag is one sequence of four
  units, and of four regional indicators the first two are one sequence; the modifier
  belongs to its emoji; the family joined with U+200D is one sequence of eight units; the
  three jamo are one sequence; the carriage return of `"\r\n"` is a sequence of its own. Q3:
  a mark at index 0 is a sequence of one unit. Q4: an empty range between a base and its mark
  grows to the pair, an empty range at 0 grows to the first character, and an empty range at
  the length stays empty.
- O-V. V2: spaces, a tab, U+00A0, U+2002, U+2007 and U+3000 are skipped by all six members; a
  line feed, a carriage return and the two together are not. `"+5"` is 5; `"--5"` and `"+-5"`
  are 0. `"- 5"` is -5 for the three integer members, 0 for the two floating-point members
  and `false`. V3: `"1e3"` is 1000 for `doubleValue` and 1 for the integer members; `"1e"` and
  `"1e+"` are 1; `".5"`, `"5."` and `"-.5"` are read; `"."` is 0. V4: hexadecimal, binary and
  octal prefixes give 0, `"010"` is 10; every spelling of infinity and NaN gives 0; full-width
  and Arabic-Indic digits are read as 12 by the integer members and by `doubleValue`; 400
  digits give infinity, `"1e-400"` 0, and `"-0"` and `"-0.0"` give negative zero. V5:
  `integerValue` gives the extremes of `Int` like `longLongValue`. V6: `floatValue`
  overflows to the infinity of the sign; `"16777217"` gave 16777216. V7: as [Or47]; also
  `"+1"` and `"+01"` are true, `"-y"` and `"+0t"` false, `"- 1"` false, a full-width `Ｙ`
  false, `"0.5"` false.
- O-E. E1: ASCII 1, UTF-8 4, ISO Latin 1 5, Unicode and UTF-16 10, Mac OS Roman 30, UTF-16
  big-endian 0x90000100, UTF-16 little-endian 0x94000100, UTF-32 0x8C000100, UTF-32
  big-endian 0x98000100, UTF-32 little-endian 0x9C000100; each equals the raw value of the
  `String.Encoding` constant of the same name. E2: no mark for UTF-8; the empty string gave
  empty data. E3: `NSUTF16StringEncoding` writes FF FE and little-endian units,
  `NSUTF32StringEncoding` FF FE 00 00 and little-endian units, and the empty string gave the
  mark alone; the four constants that name an order write no mark, and empty data for the
  empty string. E4: every round trip that had data gave the code units back without a
  U+FEFF. E5: `é` is the byte 0xE9 in Latin 1 and 0x8E in Mac OS Roman; a lone surrogate gave
  `nil` for UTF-8. E6, lossy ASCII: `Á` gave `A`, `é` gave `e`, `ß` gave the one byte `s`,
  `日` gave `?`, `a` with U+0301 gave `a?`, U+1F600 gave one `?`; a lone surrogate with UTF-8
  gave `nil` even with the leave. E7: the answer equals "the lossless data is not `nil`"
  except for the lone surrogate with UTF-8 (true, data `nil`). E8: UTF-16 counts two bytes a
  code unit and UTF-32 four a scalar, without a mark. E9: for `"abc"` 3 with ASCII, 9 with
  UTF-8, 6 with UTF-16, 12 with UTF-32; 0 for the empty string. E10: `fastestEncoding` is 1
  for `"abc"` and for the empty string and 10 for the three other receivers;
  `smallestEncoding` is 1, 1, 30 for `"é"`, and 10 for `"日本"` and U+1F600. E11: the empty
  string gave a pointer to a NUL; a lone surrogate `nil`. E12 as D48.
- O-P. P1: every example but the trailing separator of D52. P2: the empty string has no
  components, an empty last component, extension and parent, is not absolute, and
  `appendingPathExtension` gave `nil`. P3: a trailing separator gives a last component `"/"`
  (`"//"` gave `"/"` twice, `"a//b/"` gave `"a"`, `"b"`, `"/"`); `deletingLastPathComponent`
  drops doubled separators with the component (`"/tmp//scratch"` gave `"/tmp"`, `"a//b/"`
  gave `"a"`, `"a/"` gave `""`). P4: `"."` and `".."` are ordinary components without an
  extension, and nothing is resolved. P5: no extension for `".tiff"`, `"a."`, `"..a"`,
  `"a.b/.c"`, `"/a.b/c"` and `"a.t xt"`; `"a .txt"` gave `"txt"` and `"a "`; `"/a.b/"` gave
  `"b"` and `"/a"`; `"a.tar.gz"` gave `"gz"` and `"a.tar"`; `"a.txt/"` gave `"txt"` and `"a"`;
  an extension of 300 characters is one. P6: true for `"/"`, `"/a"`, `"//a"`, `"~"`, `"~/a"`
  and `"~user/a"`, false for the rest. P7: one separator joins whatever the two sides carry
  (`"/tmp"` with `"/x"` or `"x/"` gave `"/tmp/x"`, `"/tmp//"` with `"x"` the same); the empty
  component gave `"/tmp"`; `".."` is appended as it is. P8: `nil` for an extension that holds a
  separator or a space and for the receivers `"/"` and `""`; the empty extension gave the
  receiver; `".txt"` gave `"a..txt"`; `"a/"` and `"a//"` gave `"a.txt"`; `"~"` gave `"~.txt"`.
  P9: `"//a"` gave `"/"`, `"a/b//"` gave `"a"`, `"~/a"` gave `"~"`, `"~"` and `"a"` gave `""`.
  P10: empty components are dropped wherever they stand (`[""]` and `[]` gave `""`,
  `["", "a"]` gave `"a"`); `["a", "/", "b"]` and `["a/", "b"]` gave `"a/b"`; `["/", "/"]` gave
  `"/"`. P11: the spelling given is kept.
- O-M. M2: appending the string's own content doubles it. M3 and M4: a surrogate pair can be
  split by an insertion or a deletion, and the halves stay. M6: the counts are 3, 0, 2, 3,
  1 for `backwards` on `"aaa"` (content `"ab"`), 3 for `anchored` on `"aaab"`, 2 with the
  longer replacement, and 0 for the empty target. M9: `copy()` of an immutable string of 40
  characters is the same object. M10: `is NSMutableString` and the conditional cast are
  false for a literal of 3 characters, for `init(string:)` from 3 characters, for the copy of
  a mutable string of 7 characters and for a `String` of 41 characters bridged with `as`,
  and true for a literal of 40 characters, for `init(string:)` from 40 characters and for the
  copy of a mutable string of 40 characters; `is NSString` is true for all. Both the way the
  object is made and its length decide (A22).
- O-G. G1: `NSRange()` is `{0, 0}`. G2: `NSMaxRange` of `{NSNotFound, 1}` wraps to the
  smallest `Int` and does not trap. G5: the union of `{0, 0}` and `{5, 2}` is `{0, 7}` and of
  `{1, 0}` and `{4, 0}` is `{1, 3}`: an empty range counts with its location. G6: ranges that
  are apart or adjacent gave `{0, 0}`; `{2, 0}` with `{0, 5}` gave `{2, 0}`. G7:
  `description` writes `NSNotFound` as its digits and `debugDescription` as the word. G9 and
  G10 as D69: two children, and the text `[[3,4]]`; a short array throws. G11: negative
  fields read back.
- O-B. B4: a lone surrogate is U+FFFD in the `String`, and the object made from that `String`
  again has the original code units. B5: identical in both cases. B6 and B9: the `String`
  keeps the content it had; the bridge copies a mutable string. B7: every cast succeeds. B8:
  the two spellings are unequal as objects and equal as `String` values. B10: all five forms
  give the content itself, without quotes or escapes.
- O-X. X3: all equal, one member, and the two spellings of `é` are equal inside `AnyHashable`
  (the rule of `String`). X4: the pieces `""`, `"usr"`, `"local"`, `"bin"` join to
  `"usr/local/bin"`. X7: the same. X12: `"/a/b/"` comes back as `"/a/b"`. The rest as their
  items state.

- O-A. What the second run recorded for the items A1 to A29, as far as the implementation
  uses it; the probes of an item begin with its number in lower case (`a1_`, `a2_`, ...).
  A1: `NSString()` has length 0, equals `""`, hashes like the literal `""` and answers
  `is NSMutableString` with true. A2: read as ASCII, every byte from 0x80 to 0xFF gives the
  code unit of its value, through all three initializers; written as ASCII without loss, a
  unit above U+007F gives `nil`. A3: `a3_macroman_decode_all` and
  `a3_macroman_roundtrip_all` record all bytes and their inverse. The toolchain ICU's
  `macintosh` converter supplies these mappings. The encoder also accepts U+2126 as
  U+03A9 (0xBD), preserving the A5 result in `a5_lossy_macroman_block_2`. A4: ISO Latin 1 is
  the identity below U+0100 in both directions and `nil` above. A5:
  lossy ASCII writes the spellings held in `StringEncodingTables.swift` for 600 characters of
  the basic plane (some of them empty), `?` for every other unit and one
  `?` for a surrogate pair. The ASCII table is retained under ADR-0156. ICU's
  `Latin-ASCII` transform gives `ss` for U+00DF, where `e6_lossy_ascii_sharp_s` records
  `s`. Replacing output outside ASCII with `?` gives these representative differences:

  | Protected probe | Input | Simulator bytes | ICU-derived bytes |
  | --- | --- | --- | --- |
  | `a5_lossy_ascii_block_0` | U+0080 | 00 | 3F |
  | `a5_lossy_ascii_block_1` | U+1680 | 20 | 3F |
  | `a5_lossy_ascii_block_2` | U+200B | 20 | 3F |
  | `a5_lossy_ascii_block_3` | U+3001 | 3F | 2C |
  | `a5_lossy_ascii_block_A` | U+A730 | 3F | 46 |
  | `a5_lossy_ascii_block_F` | U+FB00 | 3F | 66 66 |

  Lossy ISO Latin 1 and Mac OS Roman write `?` for each code unit they cannot write, so two
  for a pair. U+FEFF has no answer in this sweep because `init(string:)` dropped it (O-S, N26).
  A6 to A9, A27 and A28: each recorded comparison, search and replacement follows `CFString.c`
  (`CFStringCompareWithOptionsAndLocale`, `CFStringFindWithOptionsAndLocale`) with the
  standard library's decompositions, case foldings and combining classes; of A6, rule (a).
  A10: the hash reads every unit of a string of at most 96 units, and of a longer one the
  first 32, the 32 that begin at half the length less 16, and the last 32. A11: of the ASCII
  characters only the apostrophe, `^` and the grave accent do not end a word. A12: over the
  whole domain the numeric members skip the code units of the category Zs, U+0009 and U+200B
  and no other, which is what `whitespaces` holds of the basic plane (A19); U+FEFF made with
  `init(characters:length:)` is not skipped, and nothing beyond the basic plane is skipped or
  counted as a digit; the integer members skip the same again after a sign. A13: the decimal
  digits of the basic plane count, those beyond it and the other numeric characters asked do
  not. A14: `boolValue` is true for `Y`, `y`, `T`, `t` as the first character after what is
  skipped, or for an optional sign, any ASCII zeros and an ASCII digit from 1 to 9. A15: an
  exponent counts only where a digit follows its letter and optional sign, the period is the
  ASCII one, and the result is the nearest value, an infinity beyond the range. A16: over
  ASCII only a space and a separator make an extension invalid. A17: as the rule of
  swift-foundation's `String+Path.swift`. A18: as Q2, and three regional indicators are a
  pair and one alone; `"\n\r"` is two sequences; U+FE0F and the keycap belong to their base;
  a joiner between two letters joins them for the first two indexes and not for the third
  (N18); U+0E33 is a sequence of its own. A19: `whitespaces` holds the category Zs, U+0009
  and U+200B; `whitespacesAndNewlines` also U+000A to U+000D, U+0085, U+2028 and U+2029;
  neither holds U+001C to U+001F, U+180E or U+FEFF. A20: one byte a code unit for the three
  byte encodings, three for UTF-8, two for the UTF-16 constants and four for the UTF-32
  constants. A21: `fastestEncoding` is 1 for text that is all ASCII and 10 otherwise, and a
  mutable string that has held a unit outside ASCII keeps 10; `smallestEncoding` is 1, 30 for
  text Mac OS Roman can write, and 10. A22: with `init(string:)`, a typed literal and the copy
  of a mutable string, a repeated `a` of 1 to 11 units is no `NSMutableString`, and the empty
  string, 12 or more copies of `a` and the three characters outside ASCII are; what other
  text of 1 to 11 units gives is in O-S. A23: malformed UTF-8 of every kind
  asked gives `nil`, a noncharacter is kept. A24: one byte of UTF-16 gives `nil`, a mark alone
  the empty string, a lone surrogate and a mark in the middle are kept; UTF-32 values that
  are surrogates or above U+10FFFF give `nil`. A25: a lone surrogate is written as it is in
  the UTF-16 encodings, gives `nil` in the UTF-32 encodings without loss and the value 63
  with it. A26: the intersection of ranges that touch only at an empty range's location is
  that empty range where it lies inside the other, and `{0, 0}` otherwise. A29: the final
  sigma needs a cased letter before it and none after it, characters that are passed over
  not counting (and nothing but such characters before it will do as well, O-S); a lone
  surrogate is U+FFFD in the result.

- O-S. What the sweeps of A22, A11 and A29 recorded (third run).
  - The short class. With `init(string:)` and with the copy of a mutable string, a text of 1
    to 7 units that is `a` but for one unit is no `NSMutableString` for every unit from U+0000
    to U+007F at every index (U+0000 and U+007F among them); a text of 8 or 9 units only where
    that unit is one of the 64 characters space, `-`, `.`, `/`, the ten digits, the capital
    letters but `Q` and `Z`, `_`, and the small letters but `q`; a text of 10 or 11 units only
    where it is one of the 32 characters space, `.`, `0`, `1`, `3`, `4`, `C`, `I`, `M`, `R`,
    `S`, `T`, `a`, `c` to `p`, `r`, `s`, `t`, `u`, `x`; a text of 12 to 16 units never. Texts
    of one repeated unit answer by the same sets, and so do texts with two units other than
    `a` last: both units have to be of the set of the length. The typed literals agree, a NUL
    inside the text included. One unit from U+0080 to U+FFFF last makes an `NSMutableString`
    at every length from 1 to 12, with one exception (the mark, below), and so does every
    scalar beyond the basic plane alone. The implementation takes this as: the text is of the
    short class when every unit is of the set of its length.
  - The mark. `init(string:)` of the `String` that is U+FEFF alone is no `NSMutableString`,
    where every other single unit outside ASCII is one, and where `a` followed by U+FEFF is
    one at every length. The copy of a mutable string made of the same `String` is an
    `NSMutableString`. In the sweep of A29, U+FEFF between U+0391 and U+03A3 leaves the sigma
    final, as every character that is passed over does, but U+FEFF first and U+03A3 after it
    gives U+03C3, where every other character that is passed over gives U+03C2 there. The
    initializers that read UTF-8 drop a mark at the start (A23), and a comment in
    `stdlib/public/core/StringBridge.swift` of swiftlang/swift says that CoreFoundation
    deletes a mark when it makes a string of such bytes. The implementation reads the two
    answers as one behavior: `init(string:)`, sent to the class itself with a bridged
    `String`, drops a U+FEFF that begins the text, and the empty text that is left of the mark
    alone is an object of the short class. With the mark dropped the text of the second case
    is U+03A3 alone, which is not final (A29). By `StringBridge.swift` a `String` that is not
    ASCII reaches Objective-C as an object of the standard library's own class at every
    length, so the reading holds for every length and for that class alone; the copy of any
    other string and `init(string:)` of it keep the mark. No golden holds the length or the
    code units of such an object: N26. The earlier readings of U+FEFF first in a `String` (A5: nothing
    written for it in a lossy conversion; A12: skipped by the numeric members) are answered by
    the same behavior and do not show what those members do with the character: the whole
    sweeps of A12 show that the numeric members do not skip it, and A5 is asked again in A31.
  - The characters of case. For every scalar `c` of the three ranges, `a`, `c`, `b` keeps the
    small `b` exactly where U+0391, `c`, U+03A3 gives the final sigma, and `c`, `b` keeps it
    exactly where U+0391, U+03A3, `c` gives U+03C3; `c`, U+03A3 gives the final sigma exactly
    where the first form does, but for U+FEFF. So there are two sets: the cased letters (4147
    scalars: the second answer), and the characters that are passed over (2734 scalars: the
    first answer without the second). A character that is passed over and stands first, before
    the sigma, leaves it final: the search backwards that meets nothing else does not refuse,
    which is what `CFUniCharGetConditionalCaseMappingFlags` does. `StringCase.swift` uses
    the standard library's general categories Mn, Me, Cf, Lm and Sk for assigned scalars
    (N28), plus U+0027 and U+2019, to decide what is passed over. This predicate matches the
    previous set across all Unicode code points. The whole cased-letter set remains in
    `StringCaseTables.swift`. Swift puts U+0295 in Lo, so using only Lu, Ll and Lt would
    capitalize the following `b` in `a11_capitalized_a_c_b_0000_to_3FFF` and
    `a11_capitalized_c_b_0000_to_3FFF`. It would give nonfinal sigma in
    `a29_lowercased_A_c_sigma_0000_to_3FFF` and `a29_lowercased_c_sigma_0000_to_3FFF`,
    and final sigma in `a29_lowercased_A_sigma_c_0000_to_3FFF`. The protected goldens record
    the opposite results for U+0295.
- O-U. What A30 to A33 recorded (fourth run).
  - A30. `init(string:)` of a `String` built from scalars at run time drops one U+FEFF that
    begins it at every size asked: the mark alone gives length 0 and no `NSMutableString`;
    the mark and `a` repeated 1 to 16, 20 and 40 times, the mark with `é` 1, 6 and 7 times,
    with U+65E5 1, 4, 5 and 40 times, and with U+1F600, give the text without the mark
    (`a30_init_string_mark_a_1_to_16`, `a30_init_string_mark_nichi_40`). Only the first of two
    or three marks goes (`a30_init_string_two_marks_a`), a mark after `a` stays
    (`a30_init_string_a_mark`). `NSMutableString(string:)` keeps the mark
    (`a30_mutable_mark_alone`) and so does `s as NSString` (`a30_cast_mark_a`): the reading of
    O-S holds for `init(string:)` sent to the class itself and N26 is answered.
  - A31. A lossy conversion to ASCII, ISO Latin 1 and Mac OS Roman writes the byte 0x3F for
    the mark wherever it stands (answer (a)), the lossless call is `nil` and
    `canBeConverted(to:)` false (`a31_lossy_mark_alone`, `a31_lossy_a_mark_b`). The reading of
    A5 that nothing is written for it is withdrawn.
  - A32. Each of the 52 scalars has the mappings of version 16.0 of the Unicode Character
    Database, which added them, and `letters` holds it; the five edges, U+A7CE among them,
    keep their case and are in no set (`a32_case_letters_A7CB_to_A7CE` and the four others).
    The standard library of the toolchain Nashi builds with holds version 17.0, which assigns
    U+A7CE a lowercase partner; so the string class reads the standard library's properties
    only for scalars that version 16.0 or before assigns (`StringUnicodeData.swift`), and takes
    a later one as unassigned. The memo's statement that the standard library on the target
    leaves the 52 unassigned is not shown by these goldens: they record Foundation alone.
  - A33. The values are those of answer (a), the group of four joined in unsigned 32-bit
    arithmetic, and the ways of making each text agree (`a33_hash_value_abc`,
    `a33_hash_value_ideographs_4`, `a33_hash_value_y_acute_abc`,
    `a33_hash_value_lone_high_surrogate` and the others of A33).
- O-V. What A34 recorded (fifth run). Each of the 4803 scalars of age 17.0 is answer (a):
  the three case members leave it as it is, alone and in the second place of a word; none of
  `.letters`, `.decimalDigits` and `.whitespaces` holds it; it compares equal with
  `caseInsensitive` to its own case results; and no two scalars of one range compare equal,
  the Beria Erfe capitals and smalls among them (`a34_age17_16EA0_to_16FF6`; the other nine
  probes of A34 the same). The target's data predates Unicode 17.0 for every scalar that
  version added, which is what Nashi's cut at version 16.0 (O-U, A32) gives.
- O-W. What A35 and A36 recorded (sixth run).
  - A35. Each of the 4803 scalars is answer (a). After `"a"`, `c` stands alone: the sequence
    at 0 is (0, 1) and the one at 1 is (1, 1) for the 14 ranges below U+10000 and (1, 2) for
    the 33 above (`a35_age17_composed_at_0_after_a`, `a35_age17_composed_at_1_after_a`); the
    sequences of the first unit of `c` before `"a"` are (0, length of `c`)
    (`a35_age17_composed_sequences_c_then_a`); and `"a"`, `c`, `m` compares
    `orderedDescending` (raw value 1) against `"a"`, `m`, `c` for U+0334 and for U+0301 alike
    (`a35_age17_reorder_overlay`, `a35_age17_reorder_acute`). The 42 marks of 17.0 neither
    join the sequence before them nor take a combining class other than 0 on the target: its
    data predates 17.0 here as in O-V, which Nashi's cut at 16.0 gives.
  - A36. Answer (b). The units are kept as given (`a36_utf16_units_abc`, `a36_utf16_units_pair`),
    a leading U+0301 and a leading U+FEFF among them (`a36_utf16_units_mark_first`,
    `a36_utf16_units_mark_alone`, `a36_utf16_units_bom_first`), unlike `init(string:)` of O-S
    and A30; a lone surrogate, first, last, or the high half of a pair cut by the count, becomes
    U+FFFD (`a36_utf16_units_lone_high`, `a36_utf16_units_lone_low_last`,
    `a36_utf16_units_count_splits_pair`); only the first `count` units are read, none for 0
    (`a36_utf16_units_count_short`, `a36_utf16_units_count_zero`). The result equals, unit for
    unit, the `String` of `init(characters:length:)` of the same units
    (`a36_utf16_units_mark_first_equals_characters`,
    `a36_utf16_units_lone_high_equals_characters`), as Nashi's declaration makes it; the
    compile probe builds (`compile_String_init_utf16CodeUnits_count`).
- O-X. What A37 recorded (seventh run), over the 696 scalars of age 16.0 or earlier that
  Unicode 17.0 changed.
  - Case and sets (`a37_age16_changed_case_sets`). The three case members leave every one of
    them as it is, alone and twice; each is in `.letters` and in neither `.decimalDigits` nor
    `.whitespaces`; each compares equal with `caseInsensitive` to its case results; and no two
    of U+0295 and U+A7D2 to U+A7D5 compare equal. U+A7D3 and U+A7D5 keep their case, which is
    answer (a): the target's case data for them is that of 16.0. The standard library of the
    toolchain maps them to U+A7D2 and U+A7D4; Nashi takes no mapping (case or case folding)
    of an assigned scalar whose result holds a scalar later than 16.0, so these two keep their
    case (`StringUnicodeData.swift`).
  - Composed sequences and order. After `"a"`, the 14 linkers (U+1039, U+17D2, U+1A60, U+1B44,
    U+1BAB, U+A9C0, U+AAF6, U+10A3F, U+11133, U+113D0, U+1193E, U+11A47, U+11A99, U+11F42)
    join it (`a37_age16_changed_composed_at_0_after_a`, `..._at_1_after_a`), and the others
    stand alone; the sequences of the first unit of `c` before `"a"` are (0, length of `c`)
    (`a37_age16_changed_composed_sequences_c_then_a`). After U+0915, U+094D every `c` joins:
    the sequence at 0 is the whole text (`a37_age16_changed_incb_linker_then_c`); between two
    U+0915 the sequence at 0 is (0, 3) for the 14 linkers and (0, 1) for the others
    (`a37_age16_changed_incb_c_between`). `"a"`, `c`, `m` against `"a"`, `m`, `c` is
    `orderedAscending` (-1) for U+0295, `orderedSame` (0) for the 14 linkers and
    `orderedDescending` (1) for the others, for U+0334 and U+0301 alike
    (`a37_age16_changed_reorder_overlay`, `a37_age16_changed_reorder_acute`). Nashi's build
    gives all of these as it was.

- O-Y. What A38 recorded (eighth run), over the 5185 scalars of age 16.0.
  - Case and sets (`a38_age16_897_to_1378C` and the four other `a38_age16_<first>_to_<last>`).
    The case members, case folding, `.decimalDigits` and `.whitespaces` are those of 16.0 for
    every scalar, the 52 of A32 among them (the Garay capitals U+10D50 to U+10D65 lowercase to
    U+10D70 to U+10D85; the Garay digits U+10D40 to U+10D49 are in `.decimalDigits`). `letters` holds every letter and mark of 16.0 except the Todhri letters
    U+105C0 to U+105F3, which it leaves out though 16.0 makes them Lo; no other set holds them
    and the case members leave them as they are. Nashi takes the standard library's 16.0
    properties and leaves U+105C0 to U+105F3 out of `letters` (`StringUnicodeData.swift`).
  - Composed sequences (`a38_age16_composed_at_0_after_a`, `..._at_1_after_a`,
    `a38_age16_composed_sequences_c_then_a`). The marks of 16.0 join `"a"` and nothing else
    does, as the standard library's Grapheme_Extend gives, the spacing vowel signs U+113B8,
    U+113C2, U+113C5, U+113C7 to U+113C9 of Tulu-Tigalari and U+1611E to U+16129 of Gurung
    Khema among them.
  - Canonical order (`a38_age16_reorder_overlay`, `a38_age16_reorder_acute`). `"a"`, `c`, `m`
    compares `orderedSame` with `"a"`, `m`, `c` for every mark `c` of class 0 that joins `"a"`
    (U+10EFC, U+113B8, U+113BB to U+113C0, U+113D2, U+113E1, U+11F5A, U+1611E to U+16129 and
    others), for U+0334 and U+0301 alike, and for a mark of another class as its class against
    1 or 230 orders it. A mark of class 0 after a mark of a higher class moves before it, as
    `CFUniCharPrioritySort` of `CFUnicodeDecomposition.c` (swiftlang/swift-corelibs-foundation)
    sorts every character after the leading ones of class 0; Nashi's ordering does the same
    (`CFStringComparison.swift`). Unicode's canonical ordering, which never moves a character
    across one of class 0, is not what the target does.

## Ended the process

Source: [Or47]. Recorded as `nashi-probe-author.md` R64, `nashi-spec-author.md` R66 require: the
call, its receiver, the inputs, the precondition, and the cases that bound it. Nothing of what the
host printed is kept.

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

Source: the run of H17. Recorded under the same rules.

- The call: `Range<String.Index>.init?(_:in:)`, spelled `Range(NSRange(...), in: s)`.
- The receiver: the type `Range<String.Index>`; the target is a Swift `String` literal.
- The inputs that ended the process: `{-1, 1}` and `{1, -1}` on `"abc"`.
- Precondition, as a property of the input: the location and the length of the `NSRange` are
  both non-negative. Both calls break it, and no recorded value contradicts it. `{NSNotFound,
  0}` meets it and gives nil (H14).
- The cases that bound it: `{0, 1}`, one step short of `{-1, 1}`; `{1, 0}`, one step short of
  `{1, -1}`; and `{0, 0}`, the input without a negative field nearest to both (H17).
- Reached only by analogy and therefore "Not probed" (N32): other negative fields, and a
  target that is a `Substring`.

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named
(`nashi-implementer.md` R62).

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
- N11. `fastestEncoding` and `smallestEncoding`: answered for the five receivers of E10 (O-E),
  and asked for other texts and ways of making the object in A21. Still not probed: strings
  of thousands of characters, and a receiver that is a subclass of the application's own.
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
- N15. A mutating member called on an object that was made as immutable and answers `true`
  to `is NSMutableString` (O-M, A22): `(NSString(string: s) as! NSMutableString).append("x")`
  for 40 characters of text. The pages give such an object no mutating members, and the call
  may end the process.
- N16. Everything of `CharacterSet` beyond the six members of D74: the other initializers,
  `contains(_:)`, the set operations, `inverted`, the conformances, and the bridge to
  `NSCharacterSet`. They belong to the area that will own the type.
- N17. Text that a byte encoding could only write after composing it: `e` with U+0301 written
  as ISO Latin 1 or Mac OS Roman, lossless and lossy. Nashi converts code unit by code unit,
  so the lossless call gives `nil` and the lossy one `e?`. Input: `"e\u{301}"` with
  `data(using:allowLossyConversion:)` and both constants.
- N18. The characters that belong to the one before them, beyond those the probes of Q2 and
  A18 hold. Nashi takes the categories Mn, Mc and Me of the standard library and U+200D for a
  composed character sequence (A18: of `a`, U+200D, `b` the first two indexes answer `{0, 3}`
  and the third `{2, 1}`), and the property Grapheme_Extend
  without U+200D for the clusters a search respects. Inputs: `rangeOfComposedCharacterSequence(at:)`
  over one base followed by each character of those categories and by U+200C; `range(of:)`
  of `"a"` in `"a\u{200D}b"`.
- N19. The characters that capitalizing and the final sigma pass over, and the cased letters,
  outside the ranges the sweeps of A11 and A29 hold (O-S): the planes from U+20000 to U+DFFFF,
  U+E1000 to U+10FFFF, and a surrogate without its partner. The standard library categories
  put the assigned scalars outside the passed-over set, and a lone surrogate has no scalar
  property. The recorded cased-letter set contains none of these inputs.
  Inputs: the five forms of A11 and A29 over those ranges, and with U+D800 and U+DC00
  as `c` through `init(characters:length:)`. Whether a character can be in both sets is not
  observable through the two members: the functions ask for the second set only where the
  first has refused.
- N20. Input of one to three bytes with one of the three UTF-32 constants. Nashi gives `nil`,
  as it does for one byte of UTF-16 (L8); A24 holds five bytes. Input: `Data([0x61])` and
  `Data([0, 0, 0])`.
- N21. `init(bytes:length:encoding:)` with a negative length ends the process in Nashi (N2).
- N22. A width form of U+FF00 to U+FFEF beyond those of C7 and F6: Nashi maps each to the
  character of its `<wide>` or `<narrow>` decomposition in the Unicode Character Database.
  Input: `compare(_:options:)` with `widthInsensitive` over the whole block.
- N23. The short class beyond the sweeps of A22 (O-S). Nashi asks every unit of the text for
  the set of its length, which the sweeps show for one and for two units that are not `a`
  (the two last). Still not probed: three or more such units in one text, two that are not
  adjacent or not last, a unit outside ASCII that is not last, and a scalar beyond the basic
  plane after other text. Also not probed: which of the other ways to make an immutable
  string (`init(characters:length:)`, the initializers that take bytes or data, the members
  that return an `NSString`) give the short class; Nashi answers alike for all of them.
- N24. `deletingLastPathComponent` of a path with doubled separators above its last two
  components (P3 and P9 hold them only beside the last component): Nashi returns what stands
  before the last component as it is written. Inputs: `"//a/b"`, `"a//b/c"`.
- N25. Equivalence between two characters beyond the basic plane whose first code units are
  equal: U+10400 against U+10428 with `caseInsensitive`, U+1D15E against U+1D157 U+1D165
  without options. `CFString.c` compares code unit by code unit and joins a pair only where
  the first units differ, so by it these are not the same, and Nashi answers so (T2 holds
  U+10428 only for `uppercased`). Inputs: `compare(_:options:)` and `range(of:options:)` of
  those two pairs.
- N26. What `init(string:)` makes of a `String` that begins with U+FEFF and what a lossy
  conversion writes for the mark are answered in O-U (A30, A31). Still not probed: lengths
  beyond 40, and a literal
  typed as `NSString` that begins with the mark (`let x: NSString = "\u{FEFF}a"`),
  `init(string:)` given an `NSString` or an `NSMutableString` that begins with it (made with
  `init(characters:length:)`), and `is NSMutableString` of the string
  `init(bytes:length:encoding:)` makes of the three UTF-8 bytes of the mark; each read with
  `length` and `character(at:)`. The sweeps of A12 and A19, made with
  `init(characters:length:)`, show that the numeric members do not skip U+FEFF and that
  neither whitespace set holds it.
- N27. The value of `hash` is answered in O-U (A33). Nashi computes it as `__CFStrHashCharacters` of
  `CFString.c` at the pinned release writes it: each group of four code units is joined in
  unsigned 32-bit arithmetic before it is added to the word-sized result. Still not probed:
  the value on another system release (D23 lets it differ; a golden of another runtime
  would show it), and of texts of thousands of units beyond the three lengths of A33.
- N28. The case mappings and the membership in `letters` of the 52 scalars of Unicode 16.0
  that the recorded case sets (O-S) hold are answered in O-U (A32), and with U+A7CE the
  version of the target's data. Every other scalar Unicode 17.0 added is answered in O-V
  (A34): unassigned for case, the three sets and case folding, and for composed sequences and
  canonical order (A35, O-W). The scalars of age 16.0 or earlier whose properties 17.0
  changed keep those of 16.0 for case, the three sets and case folding (A37, O-X). Every
  other scalar of age 16.0 is answered in O-Y (A38): the 16.0 properties, but the Todhri
  letters U+105C0 to U+105F3 are not in `letters`. Still not
  probed: canonical decompositions (`decomposedStringWithCanonicalMapping` is not of this
  area; `compare(_:)` of a scalar against itself decides nothing), and, for scalars of age
  15.1 or earlier, any property other than those of A37 and the ranges of A11. Inputs:
  `rangeOfCharacter(from:)` with `.letters` and `.decimalDigits`, and the three case
  members, over every scalar of the ranges of A11.
- N29. The numbers `CFStringGetTypeID()` and `CFGetTypeID(_:)` answer (Not in this area): no
  page documents them and no golden records them. Nashi numbers its CoreFoundation types
  from 1 in its own order, and `CFGetTypeID(_:)` of every string, of Foundation's class or a
  subclass, answers the number of the string type; that agreement is all the standard
  library needs. Inputs that settle the value, in a CoreFoundation area: `CFStringGetTypeID()`,
  and `CFGetTypeID(_:)` of `"a" as NSString`, of `NSMutableString(string: "a")` and of a
  subclass of `NSString`.
- N30. `NSRange.init(_:in:)` with indexes that do not belong to the target (taken from another
  string), or that lie beyond its end, and a closed range whose upper bound is the end index
  (`i...s.endIndex`, which steps past the end): [OvlR] and [Std] check nothing, so the answer
  may be a wrong range or the end of the process. Inputs that settle it: `s` = `"abc"`, `t` =
  `"abcdef"`, `NSRange(t.index(t.startIndex, offsetBy: 5)..<t.endIndex, in: s)`, and
  `NSRange(s.startIndex...s.endIndex, in: s)`.
- N31. `localizedStringWithFormat(_:_:)` with any directive the locale changes (`%f`, `%d`,
  `%ld`, `%@` of an `NSNumber`, a `Date`, or an `NSArray` containing `NSNumber(value: 1.5)`):
  the probe would depend on the current locale,
  which PROMPT.md §7.1 forbids, and the method takes no locale. What it gives under a locale
  the run sets (`nashi set locale fr_FR`, then `"%.1f"` with 1.5: `"1,5"` by D79, or `"1.5"`)
  is for an area whose probes may set the locale of the run. The French-locale result through
  this method stays unobserved here: no parameter passes a locale, Foundation documents no
  call that sets the current one, and a probe that read the run's own locale would break
  PROMPT.md §7.1. For the `NSArray` case, H18 asks the formatting D79 names, with the locale
  as an argument; it does not observe this method. H19 observes locale-aware description for
  a direct custom object argument, H21 the text of a custom array element, and H22 which
  description method is called on the array itself. None records the decimal separator
  through this method.
- N32. A negative field in the reverse conversion other than the two calls under "Ended the
  process" (for example `{-1, 0}`, `{0, -1}` or `{-1, 2}` on `"abc"`) is not asked: it breaks
  the precondition stated there. The same precondition applies when the target is a
  `Substring`, for example a slice spanning all of `"abc"` with range `{-1, 1}`.
- N33. Localized numeric formatting when the ICU formatter fails. In Apple's
  [CFString.c](https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/CoreFoundation/CFString.c),
  `__CFStringAppendFormatCore` uses its `snprintf` path when `__CFStringFormatLocalizedNumber`
  reports failure. No probe records this: no public API replaces or breaks the formatter, and
  no input is known that makes ICU report an error. A long result is not such an input in
  [CFNumberFormatter.c](https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/CoreFoundation/CFNumberFormatter.c),
  which formats again into a larger buffer; what iOS returns for one is asked in the
  Foundation/String memo (`format_locale_long_precision`, `format_locale_long_width`). The
  source also reads an undocumented environment variable that turns localization off; a probe
  may not use it, and it is read once for the whole process. The fallback therefore rests on the
  source alone.

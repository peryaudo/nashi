<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/CharacterSet

Spec memo for the structure `CharacterSet` and the classes `NSCharacterSet` and
`NSMutableCharacterSet`: the predefined sets, the initializers, the set algebra, membership,
inversion, the bitmap representation, the bridge between the structure and the classes,
`Codable`, keyed archiving, hashing and the text descriptions. It also gathers what is known of
the members of `String` (`StringProtocol`) and `NSString` that take a character set; their
api-docs entries stay with `Foundation/String` and `Foundation/NSString`, whose memos
(`docs/spec/Foundation/String.md`, `docs/spec/Foundation/NSString.md` D30, D35, D36, D74, A19)
remain the record of what their own goldens answered.

This area owns the api-docs entries of the three types (`api-docs/Foundation.json`). Their
entries point to compile probes in `Foundation/CharacterSet`. The established NSString
compile probes and Locale exemplar probe remain at their existing paths.

The simulator observations below come from the first oracle run of Foundation/CharacterSet.
The other behavior descriptions cite documentation or Apple's official OSS.

## Sources

Fetched 2026-12-14, one page at a time, more than one second apart. The developer.apple.com
pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each member is in
`api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [CS] | https://developer.apple.com/documentation/foundation/characterset (overview: a set of Unicode scalars for searching, copy-on-write value, bridged to `NSCharacterSet`; topic lists; conformances) |
| [CSm] | the member pages under [CS]: the 21 static sets, `init()`, the three `init(charactersin:)` (`-87m2b` string, `-8tcll` half-open range, `-87iva` closed range), `init(bitmaprepresentation:)`, `init(contentsoffile:)`, `bitmaprepresentation`, `inverted`, `invert()`, `contains(_:)`, `insert(_:)`, `update(with:)`, `remove(_:)`, the three `insert(charactersin:)` and three `remove(charactersin:)`, `union(_:)`, `formunion(_:)`, `intersection(_:)`, `formintersection(_:)`, `symmetricdifference(_:)`, `formsymmetricdifference(_:)`, `subtracting(_:)`, `subtract(_:)`, `issuperset(of:)`, `hasmember(inplane:)`, `==(_:_:)` |
| [NCS] | https://developer.apple.com/documentation/foundation/nscharacterset (overview: class cluster with private concrete subclasses, `characterIsMember(_:)` the primitive, toll-free bridged to `CFCharacterSet`, bridged to `CharacterSet` in Swift; conformances) |
| [NCSm] | the member pages under [NCS]: the 21 class properties, `init(coder:)`, `init(charactersin:)`, `init(charactersinstring:)`, `init(range:)`, `init(bitmaprepresentation:)`, `init(contentsoffile:)`, `bitmaprepresentation`, `inverted`, `characterismember(_:)`, `longcharacterismember(_:)`, `hasmemberinplane(_:)`, `issuperset(of:)`; and `https://developer.apple.com/documentation/foundation/1560803-nsopenstepunicodereservedbase` (no Swift declaration on the page) |
| [MCS] | https://developer.apple.com/documentation/foundation/nsmutablecharacterset (overview: mutable subclass, less efficient than an immutable copy, toll-free bridged to `CFMutableCharacterSet`; conformances) |
| [MCSm] | the member pages under [MCS]: the 15 class factory methods (`alphanumeric()` ... `whitespaceAndNewline()`), `init(charactersin:)`, `init(range:)`, `init(bitmaprepresentation:)`, `init(contentsoffile:)`, `addcharacters(in:)-4ppyw` (range), `addcharacters(in:)-7q02` (string), `removecharacters(in:)-70nqp` (range), `removecharacters(in:)-762gt` (string), `formunion(with:)`, `formintersection(with:)`, `invert()` |
| [Ov] | Apple's Swift overlay for Darwin, https://github.com/apple/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/CharacterSet.swift (the iOS-side structure: storage, bridge, `Codable`, descriptions, the AnyHashable form of `NSCharacterSet`) |
| [CL] | swift-corelibs-foundation, tag `swift-6.4.3-RELEASE`: `Sources/Foundation/CharacterSet.swift` and `Sources/Foundation/NSCharacterSet.swift` (the keys of keyed archiving) |

Pages that do not exist (404 on 2026-12-14): `characterset/init(from:)`, `encode(to:)`,
`description`, `debugdescription`, `hash(into:)`, `hashvalue`, `init(arrayliteral:)`,
`element`, `arrayliteralelement`, `referencetype`, `setalgebra-implementations`;
`nscharacterset/init()`, `nscharacterset/supportssecurecoding`,
`nsmutablecharacterset/init()`. Those members exist through the conformances [CS] lists; what
they do is known only from [Ov] or not at all, and api-docs records them as conformance
entries, not as members.

## Documented behavior

### The value type

- D1. A `CharacterSet` is a set of Unicode scalar values used to search text; it has value
  semantics with copy-on-write and bridges to `NSCharacterSet` [CS]. Its conformances [CS]:
  `CustomDebugStringConvertible`, `CustomStringConvertible`, `Decodable`, `Encodable`,
  `Equatable`, `ExpressibleByArrayLiteral`, `Hashable`, `ReferenceConvertible`, `Sendable`,
  `SetAlgebra` (plus the implicit `Copyable`, `Escapable`, `SendableMetatype`). Its element is
  `Unicode.Scalar` ([CSm] `contains(_:)`, `insert(_:)`); `ReferenceType` is `NSCharacterSet`
  [Ov].
- D2. `init()` makes the empty set [CSm]. Through `SetAlgebra` the type also has the standard
  library's default members (`isEmpty`, `isSubset(of:)`, `isStrictSubset(of:)`,
  `isStrictSuperset(of:)`, `isDisjoint(with:)`, `init(_:)` from a sequence of scalars,
  `init(arrayLiteral:)`); [CS] gives them no page of their own.
- D3. `init(charactersIn:)` with a `String` makes the set of the characters of the string
  [CSm]; [NCSm] adds that the empty string gives the empty set. [Ov] builds it from the string
  as a `CFString`, i.e. from its UTF-16 content (Q3).
- D4. `init(charactersIn:)` with a `Range<Unicode.Scalar>` or a `ClosedRange<Unicode.Scalar>`
  holds the scalars of the range; the pages leave it to the caller that the values are valid
  scalars [CSm]. [Ov] turns the half-open range into a location and a length `upper - lower`
  and the closed one into `upper - lower + 1`. `insert(charactersIn:)` and
  `remove(charactersIn:)` with the same three argument types add or remove those scalars
  [CSm].
- D5. `init(bitmapRepresentation:)` makes a set from a bitmap (D20), for data read from a file
  or other external source [CSm]. `init?(contentsOfFile:)` reads a file and answers `nil` when
  reading fails [CSm]; [Ov] reads the file's bytes and makes the set from them as a bitmap.
- D6. The set algebra [CSm]: `union(_:)`/`formUnion(_:)`, `intersection(_:)`/
  `formIntersection(_:)`, `symmetricDifference(_:)`/`formSymmetricDifference(_:)` (exclusive
  or), `subtracting(_:)`/`subtract(_:)` (members of `self` not in the argument); the
  non-mutating forms return a new set, the `form`/`subtract` forms change the receiver.
  `isSuperset(of:)` is true when every member of the argument is a member of `self`.
- D7. `insert(_:)` adds a scalar and answers whether it was new together with the member after
  the call; `update(with:)` adds a scalar; `remove(_:)` removes one and answers it, or `nil`
  (by `SetAlgebra`'s contract: `update` answers the old member if it was present, else `nil`);
  all three are `@discardableResult` [CSm].
- D8. `contains(_:)` tests membership of a scalar [CSm].
- D9. `inverted` answers a copy holding exactly the scalars the receiver lacks; `invert()`
  does that in place [CSm]. [NCSm] says inverting an immutable set is much cheaper than
  inverting a mutable one (performance only).
- D10. `hasMember(inPlane:)` is true when the set has at least one member in the given plane;
  plane 0 is the Basic Multilingual Plane [CSm].
- D11. `==` is true when the two sets are equal [CSm]; [Ov] compares the underlying CF sets,
  i.e. by membership, whatever the way each was built (Q10).

### The predefined sets

- D12. By the pages [CSm][NCSm]:
  - `controlCharacters`: general categories Cc and Cf (soft hyphen U+00AD, bidi controls and
    language-tag characters among them).
  - `whitespaces`: category Zs and U+0009; no newline or carriage return.
  - `whitespacesAndNewlines`: categories Z*, U+000A to U+000D, U+0085.
  - `newlines`: U+000A to U+000D, U+0085, U+2028, U+2029.
  - `decimalDigits`: the category of decimal numbers (Nd), the digits of many scripts.
  - `letters`: categories L* and M*.
  - `lowercaseLetters`: Ll. `uppercaseLetters`: Lu and Lt. `capitalizedLetters`: Lt.
  - `nonBaseCharacters`: M* (also described as the characters with a non-zero combining
    class).
  - `alphanumerics`: L*, M* and N*.
  - `punctuationCharacters`: P*. `symbols`: S* (`$` and `+` among them).
  - `decomposables`: the scalars with a standard decomposition in Unicode 3.2, compatibility
    and precomposed characters both, but not the Hangul syllables of Unicode 2.0.
  - `illegalCharacters`: the noncharacters and the values not yet assigned in Unicode 3.2.
  The pages name categories but no Unicode version, except 3.2 for the last two (Q1, Q2).
- D13. The URL sets [CSm][NCSm]: `urlUserAllowed`, `urlPasswordAllowed`, `urlHostAllowed`,
  `urlPathAllowed`, `urlQueryAllowed`, `urlFragmentAllowed` hold the characters allowed in that
  component; the pages explain the components with examples but list no members (Q1).
  `NSString.md` and `URLComponents.md` record what other areas observed through
  `addingPercentEncoding(withAllowedCharacters:)`.
- D14. `NSCharacterSet` has the same 21 sets as class properties answering a `CharacterSet`
  [NCSm]; `NSMutableCharacterSet` has 15 class factory methods answering a fresh
  `NSMutableCharacterSet` with the content of the like-named set (`alphanumeric()`,
  `capitalizedLetter()`, `control()`, `decimalDigit()`, `decomposable()`, `illegal()`,
  `letter()`, `lowercaseLetter()`, `newline()`, `nonBase()`, `punctuation()`, `symbol()`,
  `uppercaseLetter()`, `whitespace()`, `whitespaceAndNewline()`) [MCSm]. There is no factory for
  the URL sets.

### The classes

- D15. `NSCharacterSet` is a class cluster: an instance is of a private subclass, and its
  interface is that of `NSCharacterSet` or `NSMutableCharacterSet` [NCS]. It conforms to
  `NSCopying`, `NSMutableCopying`, `NSSecureCoding` (and `NSCoding`, `NSObjectProtocol`,
  `CVarArg`, `Equatable`, `Hashable`, the two description protocols) [NCS]; a copy of either
  kind converts one to the other [NCS]. The primitive is `characterIsMember(_:)`; a subclass
  needs that and `mutableCopy(with:)`, and should override `bitmapRepresentation` [NCS].
  [MCS] lists `Sendable` for `NSMutableCharacterSet`. The simulator compiler rejects that
  instance conformance, as recorded under Probe coverage. Both classes are toll-free
  bridged to the CF types [NCS][MCS].
- D16. Initializers [NCSm]: `init(charactersIn:)` (empty string → empty set),
  `init(range:)` (from `location` to `location + length - 1`; length 0 → empty set; example:
  `a` with length 26 is the lowercase English letters), `init(bitmapRepresentation:)`,
  `init?(contentsOfFile:)` (the page asks for a path ending in `.bitmap`, says the method does
  not de-duplicate sets by file name, and suggests reading the data and calling
  `init(bitmapRepresentation:)` instead), and `init(coder:)`. [NCSm] also lists
  `init(charactersInString:)`; the simulator compiler diagnoses that spelling as obsolete
  (Q16). `NSMutableCharacterSet` has the first four again [MCSm].
- D17. Membership [NCSm]: `characterIsMember(_:)` takes a UTF-16 unit (`unichar`);
  `longCharacterIsMember(_:)` takes a 32-bit value (`UTF32Char`, which has no page and is
  declared as `UInt32`: `docs/known-gaps.md`); `hasMemberInPlane(_:)` as
  D10; `isSuperset(of:)` takes a `CharacterSet`. `inverted` answers a `CharacterSet` [NCSm].
- D18. Mutation [MCSm]: `addCharacters(in:)` and `removeCharacters(in:)` with an `NSRange`
  (length 0: no effect) or a `String` (empty: no effect); `formUnion(with:)` and
  `formIntersection(with:)` with a `CharacterSet`; `invert()`. Mutable sets are slower;
  [MCS] recommends an immutable `copy`.
- D19. `NSOpenStepUnicodeReservedBase` has a page [NCSm] that shows no Swift declaration and
  no platforms. The simulator imported the constant into Swift (Q19).

### The bitmap

- D20. `bitmapRepresentation` [NCSm] (and [CSm]): bytes suited to saving or sending. The first
  8192 bytes are the BMP, bit `n` (byte `n >> 3`, bit `n & 7`, least significant first) set when
  scalar `n` is a member. After them come zero to sixteen further planes, each a single plane
  number byte followed by 8192 bytes. Worked size: an ASCII-only set is 8192 bytes; ASCII plus
  emoji of plane 1 is 16385 bytes. The page does not say whether a plane without members is
  written, in what order planes come, or whether an inverted set writes all 16 (Q6).
  `init(bitmapRepresentation:)` reads the same layout [NCSm]; what it does with a shorter,
  longer or malformed buffer is not stated (Q7).

### Bridging, Codable, archiving (official OSS)

- D21. The bridge [Ov]: `CharacterSet` is `_ObjectiveCBridgeable` with `NSCharacterSet`; to
  Objective-C it hands its storage's reference, from Objective-C it keeps a `copy()` of the
  object; a `nil` source of the unconditional bridge gives the empty set. `NSCharacterSet`'s
  `AnyHashable` is that of the `CharacterSet` it bridges to. `as CharacterSet` from an
  `NSMutableCharacterSet` therefore snapshots it (Q12).
- D22. `Codable` [Ov][CL]: a keyed container with one key, `bitmap` (an `Int`-backed coding
  key, so its string value is `"bitmap"` and its integer value 0), holding `Data` of
  `bitmapRepresentation`; decoding makes the set from that data. With `JSONEncoder`'s default
  data strategy the value is therefore a Base64 string (Q14).
- D23. `description` and `debugDescription` are those of the underlying CF set [Ov]; no source
  gives their text (Q15).
- D24. Keyed archiving of `NSCharacterSet` [CL] (the Linux port, which Apple keeps in step
  with Darwin's archive format but which is not the iOS code): keys `NSBuiltinID`
  (a predefined set by number), `NSRange` (a range set as one 64-bit value, location in the
  high and length in the low 32 bits), `NSString` (a string set, as a property-list string),
  `NSBitmap` (bitmap data), `NSBuiltinID2` with `NSIsInverted2` (predefined set plus bitmap),
  `NSIsInverted`; non-property-list coders use `NSStringObject`/`NSBitmapObject`.
  `supportsSecureCoding` is true. Which keys iOS writes for which set is Q17.

### The string members that take a set

- D25. `NSString.rangeOfCharacter(from:)`, `...(from:options:)`, `...(from:options:range:)`,
  `components(separatedBy:)` with a set, `trimmingCharacters(in:)` (NSString.md D30, D35, D36)
  and the `StringProtocol` forms of the same (String.md), and
  `addingPercentEncoding(withAllowedCharacters:)`, test each scalar (or UTF-16 unit, Q4) of the
  receiver against the set. The `StringProtocol` page of `rangeOfCharacter(from:options:range:)`
  returns a `Range<String.Index>?`. Their goldens are those of their areas.

## Unspecified: confirm with a probe

Each item names inputs whose answers tell the open possibilities apart.

- Q1. Membership of each predefined set (D12, D13) on the target. Each scalar's membership is
  one datum that no rule known here generates (the Unicode version, and the URL sets' lists,
  are unstated), so the domain must be recorded whole (R68): for each of the 21 sets, every
  scalar from U+0000 to U+10FFFF, recorded compactly as the list of maximal member ranges
  `[[lo, hi], ...]` obtained by walking `contains(_:)` (bounded: 1,114,112 calls per set,
  surrogate values U+D800 to U+DFFF reached through `Unicode.Scalar` being impossible, so
  through `NSCharacterSet.longCharacterIsMember(_:)` instead). Open per scalar: member or not.
- Q2. `decomposables` and `illegalCharacters`: whether they follow Unicode 3.2 as stated or a
  later version: U+0220 (assigned in 3.2), U+0221 (assigned in 4.0), U+1F600 (6.1), U+AC00
  (Hangul syllable), U+FDD0 (noncharacter), U+00E9 and U+FB01 in `decomposables`. Covered by
  Q1; listed so a smaller probe can tell the versions apart.
- Q3. `init(charactersIn:)` with a string holding a non-BMP scalar (U+1F600), a decomposed
  `e` + U+0301, and a lone surrogate made through `NSString(characters:length:)`: whether
  U+1F600 is a member (or its two surrogate units are, checked with
  `characterIsMember(0xD83D)`), whether both `e` and U+0301 are members.
- Q4. `NSCharacterSet.characterIsMember(_:)` with a surrogate unit for a set holding U+1F600:
  true or false. `longCharacterIsMember(_:)` with 0x110000 and 0xFFFFFFFF: false or a trap.
- Q5. `init(charactersIn:)` with `Range`/`ClosedRange` of scalars: the empty half-open range
  `"a"..<"a"` (empty set or not); the closed range U+0000...U+10FFFF (`count` of members via
  Q1's walk, and `inverted` is empty or not); `NSCharacterSet(range:)` with location 0x10FFFF
  length 2, with location 0xD800 length 0x800, with length 0, and with location
  `NSNotFound`: the members, or that the process ended (record only that).
- Q6. `bitmapRepresentation.count` for: the empty set (8192 or else), `["a"]`, `["a",
  U+1F600]` (16385 by D20), `[U+10FFFF]`, `inverted` of the empty set, `.letters`,
  `.illegalCharacters`; and for a set with members in planes 2 and 1 inserted in that order,
  the plane bytes at offsets 8192 and 16385 (order of planes). The whole bytes of the small
  cases (as `[Int]`) for comparison.
- Q7. `init(bitmapRepresentation:)` with: empty `Data`; 1 byte `0x01`; 8191 bytes; 8192 bytes
  with byte 12 = 0x02 (expect U+0061 member); 8193 bytes; 16385 bytes whose plane byte is 0x11
  (out of range) or 0x00; then `contains("a")`, `contains(U+1F600)`, `bitmapRepresentation`
  round trip. Open: empty set, partial read, or the process ended.
- Q8. `init?(contentsOfFile:)` on a missing path (`nil` by D5), on an empty file, and on a file
  holding Q7's 8192-byte bitmap, with and without the `.bitmap` extension.
- Q9. `insert(_:)` answers: a new scalar `(true, s)`, an existing one `(false, s)`;
  `update(with:)` for absent (`nil`) and present (`s` or `nil`); `remove(_:)` for present and
  absent; the same on a predefined set (`.letters` removing `"a"`) and on an inverted one.
- Q10. Equality across construction: `CharacterSet(charactersIn: "ab") ==
  CharacterSet(charactersIn: "a"..."b")`; `.letters == .letters.inverted.inverted`;
  `CharacterSet() == CharacterSet(charactersIn: "")`; `hashValue` equal for each equal pair
  (true/false), and `Set<CharacterSet>` of the three spellings of `"ab"` has count 1 or more.
  `NSCharacterSet.isEqual(_:)` between `NSCharacterSet(charactersIn: "ab")` and an
  `NSMutableCharacterSet` with the same members; `hash` equal or not.
- Q11. The algebra on inverted and predefined sets: `.letters.subtracting(.lowercaseLetters)
  .contains("a")`, `.decimalDigits.isSuperset(of: CharacterSet(charactersIn: "0123"))`,
  `CharacterSet().isSuperset(of: CharacterSet())`, `.whitespaces.symmetricDifference(
  .whitespacesAndNewlines)` membership of `"\n"` and `" "`, `isEmpty` and `isSubset(of:)` of
  the default implementations, `hasMember(inPlane:)` for planes 0, 1, 2, 14, 16, 17 and 255 on
  `.letters`, `CharacterSet()`, `CharacterSet().inverted`.
- Q12. The bridge: the class name (`String(describing: type(of: x as NSCharacterSet))`) of a
  bridged value is private, so record only `x as NSCharacterSet is NSMutableCharacterSet`;
  whether mutating an `NSMutableCharacterSet` after `let v = m as CharacterSet` changes `v`
  (D21 says no); `CharacterSet` from `NSMutableCharacterSet.letter()` after
  `removeCharacters(in: "a")`; `AnyHashable(ns) == AnyHashable(ns as CharacterSet)`.
- Q13. `NSMutableCharacterSet` factory results are fresh objects: `letter() !== letter()`;
  mutating one leaves `CharacterSet.letters` unchanged. `copy()` of a mutable set answers an
  object that is not an `NSMutableCharacterSet`, and `mutableCopy()` of an immutable one is.
- Q14. `Codable`: `JSONEncoder` text of `CharacterSet(charactersIn: "a")` and of
  `CharacterSet()` (with `.sortedKeys`); `PropertyListEncoder` XML of the same; decoding
  `{"bitmap":""}`, `{}` (a `keyNotFound` error or else) and `{"bitmap":"AA=="}`; round trip of
  `.letters`. Open: the key, the Base64 length (8192 bytes → 10924 characters), the error.
- Q15. `description`, `debugDescription`, `String(describing:)` and `"\(x)"` of
  `CharacterSet()`, `CharacterSet(charactersIn: "ab")`, `.letters`, `.urlQueryAllowed`,
  `.letters.inverted`, and of the `NSCharacterSet` forms; recorded as text (private class
  names and addresses, if any, make an item unstable: record whether the text contains
  `"0x"`).
- Q16. `NSCharacterSet.init(charactersInString:)`: whether the target compiles it (a compile
  probe) and whether its set equals `init(charactersIn:)`'s.
- Q17. `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding: true)` of
  `NSCharacterSet(charactersIn: "abc")`, of `NSCharacterSet(range: NSRange(location: 97,
  length: 3))`, of `CharacterSet.letters as NSCharacterSet`, of its `inverted`, and of an
  `NSMutableCharacterSet` with `"x"`, decoded back with `NSKeyedUnarchiver` (equality, members),
  and the archive read as a property list: the keys of the root object's dictionary (sorted)
  and the class names of `$classes`.
- Q18. String members with sets beyond their areas' records: `trimmingCharacters(in:)` with
  an inverted set; `components(separatedBy: CharacterSet())` of `"abc"`;
  `rangeOfCharacter(from: CharacterSet(charactersIn: "\u{1F600}"))` on `"a\u{1F600}"` (String
  and NSString forms: a range of 1 or 2 UTF-16 units, or not found);
  `addingPercentEncoding(withAllowedCharacters: CharacterSet())` of `"aé"`.
- Q19. Whether `NSOpenStepUnicodeReservedBase` is visible to Swift on the target (a compile
  probe); if it is, its value (the page does not give one).

## Probe coverage

Public probes cover predefined membership across the Unicode domain, value and reference
operations, bitmap input and output, file loading, equality, bridging, coding, and the
String and NSString interactions in Q18. Potentially trapping bitmap, range, and membership
inputs have separate public probes so the oracle can attribute process termination.
The protected coverage under `conformance/holdout/` samples predefined membership,
initializers, mutation and algebra, inversion and planes, bitmap and file handling,
equality, bridging, descriptions, coding, and string interactions with other inputs.

The simulator compiler diagnosed `NSCharacterSet.init(charactersInString:)` as obsoleted
in Swift 3 and directed callers to `init(charactersIn:)` (Q16). The simulator compiler
also rejected using a `NSMutableCharacterSet` instance as `Sendable` because the inherited
`NSCharacterSet` conformance is unavailable, despite the conformance listed by [MCS].
The compile probe now exercises the mutable class's metatype separately.
The Q19 visibility probe compiled and recorded `NSOpenStepUnicodeReservedBase` as 62464.

The Nashi target typecheck reported missing CharacterSet members and conformances,
missing NSCharacterSet and NSMutableCharacterSet types, and missing
`NSString.addingPercentEncoding(withAllowedCharacters:)`. These are subjects of the
probes. The repaired probes need fresh simulator observations.

## Ended the process

- Q5. The simulator ended while calling `NSCharacterSet(range:)` before the
  initializer returned an instance. The inputs were location `NSNotFound` with
  length 1, and U+10FFFF with length 2. A nonempty range must lie entirely within
  U+0000 through U+10FFFF. The repaired probes use an empty range at U+10FFFF and
  a two-element range ending there. The existing last-point probe checks length 1.
- Q7. The simulator ended while calling `CharacterSet(bitmapRepresentation:)`
  before the initializer returned a value. The 16385-byte input had byte 12 set
  to 2 and a supplementary block marked plane zero, with one bit set at the offset
  corresponding to U+F600. Supplementary blocks must have plane numbers from 1
  through 16 because the leading block already represents plane zero. The repaired
  probe uses a plane-one block, and a separate probe inspects the malformed input
  immediately before the initializer would be called.

## Declarations

- `Sources/Foundation/String/CharacterSet.swift` (existing) holds the structure and the members
  `Foundation/NSString` needed.
- `Sources/Foundation/String/CharacterSetMembers.swift` declares the rest of [CSm] and the
  conformances [CS] lists (with the witnesses `hash(into:)`, `description`,
  `debugDescription`, `init(from:)`, `encode(to:)` and the four bridge requirements of [Ov]),
  bodies `nashiUnimplemented`.
- `Sources/Foundation/String/NSCharacterSet.swift` declares `NSCharacterSet` and
  `NSMutableCharacterSet` with the members of [NCSm] and [MCSm] and the requirements of
  `NSCopying`, `NSMutableCopying` and `NSSecureCoding`. The four initializers of
  `NSMutableCharacterSet` [MCSm] are the inherited ones of `NSCharacterSet`.
  `NSCharacterSet` also overrides `NSObject.init()` (no page of its own, 404), since its
  required `init(coder:)` would otherwise hide the inherited one.

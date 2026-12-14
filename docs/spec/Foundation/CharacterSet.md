<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/CharacterSet

Spec memo for the structure `CharacterSet` and the classes `NSCharacterSet` and
`NSMutableCharacterSet`: the predefined sets, the initializers, the set algebra, membership,
inversion, the bitmap representation, the bridge between the structure and the classes,
`Codable`, keyed archiving, hashing and the text descriptions. It also gathers what is known of
the members of `String` (`StringProtocol`) and `NSString` that take a character set; their
existing api-docs entries stay with `Foundation/String` and `Foundation/NSString`, whose memos
(`docs/spec/Foundation/String.md`, `docs/spec/Foundation/NSString.md` D30, D35, D36, D74, A19)
remain the record of what their own goldens answered.

This area owns the api-docs entries of the three types (`api-docs/Foundation.json`). Their
current Swift entries point to compile probes in `Foundation/CharacterSet`. The new
`NSString.addingPercentEncoding(withAllowedCharacters:)` entry uses this area’s NSString
compile probe. The established NSString compile probes and Locale exemplar probe remain
at their existing paths.

The simulator observations below come from the public Foundation/CharacterSet oracle runs.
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

## Simulator observations

- Q1. The 21 `domain_*` goldens record the complete membership of each predefined set
  as maximal inclusive ranges over U+0000–U+10FFFF. The probes use reference membership
  for surrogates. The implementation stores these ranges in `CharacterSetPredefined.swift`.
- Q2. `domain_illegalCharacters` excludes U+0221 and U+1F600 from the illegal set and
  includes U+FDD0. `domain_decomposables` includes U+00E9 and U+AC00 and excludes U+FB01.
  These results differ from the Unicode 3.2 and compatibility-decomposition descriptions in D12.
- Q3. `lone_surrogate_string` retains U+D83D and does not substitute U+FFFD.
  `value_string_2` and `reference_string_2` exclude U+1F600 in mixed strings.
  `bitmap_layout_2` records U+F600 in the BMP block and omits plane 1 for
  `"a\u{1F600}"`. Foundation/String's `rangeOfCharacter_surrogate_start_base_end`
  similarly finds the BMP member instead of the supplementary scalar in the mixed set.
  This differs from a scalar-by-scalar reading of D3.
  `surrogate_membership` records U+1F600 for the pure singleton, and `bitmap_layout_7`
  records both planes when a string contains only supplementary scalars from two planes.
  `remove_range_closed_2` records a nonempty result after both supplementary members
  are removed, without recording the remaining membership. The implementation retains
  the low 16-bit projection for multi-member supplementary strings.
  `insert_string_2`, `mutable_add_string_2`, and `mutable_formUnion_2` record that
  adding the supplementary scalar to the mixed set does not make it a member.
- Q4. `surrogate_membership` reports U+1F600 as a member and both surrogate halves as
  nonmembers when the set is made from the paired input. `long_membership_past_last`
  and `long_membership_uint32_max` both report false.
- Q5. `full_scalar_range` records 1,112,064 scalar members and an empty inverse.
  `reference_range_surrogates` records both surrogate endpoints as members.
  `reference_range_last` and `reference_range_past_last` include U+10FFFF.
  `reference_range_not_found` exercises the empty range at U+10FFFF.
- Q6. `bitmap_layout_*` record the 8192-byte BMP block even for empty sets. Supplementary
  planes in these output records appear in increasing order. The inverse of the empty
  set emits all sixteen supplementary planes. `bitmap_layout_6` also emits all sixteen
  for `.illegalCharacters`, although `domain_illegalCharacters` has no members in
  planes 15 and 16.
- Q7. `bitmap_init_CharacterSet_empty`, `bitmap_init_CharacterSet_one_byte` and
  `bitmap_init_CharacterSet_short` record zero-padding of the BMP. The
  `trailing_plane` and `plane_17` cases record only BMP membership and output.
  `bitmap_init_CharacterSet_valid_plane` records an exact round trip.
- Q8. The `file_*` probes report nil for missing paths and successful reads for both
  extensions and empty files. The simulator does not require the `.bitmap` suffix in D16.
- Q9. All three `insert_scalar_*` calls report true, including insertion of an existing
  member. All three `update_scalar_*` calls return the input scalar, including when
  the set was empty. These results differ from the SetAlgebra contract in D7.
  `remove_scalar_*` returns the removed member when present and nil otherwise.
- Q10. `equality_*` and `reference_equality_*` record equality and matching hashes
  across constructions. The latter also record matching AnyHashable values after bridging.
- Q11. `subtracting_predefined`, `superset_*`, and `planes_*` record algebra and
  plane membership. Plane indices 17 and 255 report false.
- Q12. `bridge_copy_*` records a mutable reference type after bridging a snapshot
  back. Later mutation of the source does not affect that snapshot.
  `bridge_mutated_factory` records the already-mutated membership after bridging.
- Q13. The `factory_*_independence` probes report distinct objects and independent
  membership. `bridge_copy_*` reports that copying the sampled mutable sets also
  yields mutable objects, contrary to D15.
- Q14. `codable_json_*` and `codable_plist_*` record the `bitmap` data field and
  successful round trips. `decode_missing_key` records `bitmap` as missing.
  `decode_empty_bitmap` and `decode_one_byte` record an 8192-byte output.
- Q15. `description_*` record stable value descriptions and only an address marker
  for the reference descriptions. The stable forms observed are Empty, Items,
  Predefined Letter Set (also when inverted), and Bitmap within the CFCharacterSet wrapper.
- Q16. The simulator compiler diagnosed the old initializer spelling as obsoleted
  in Swift 3 and directed callers to `init(charactersIn:)`.
- Q17. `keyed_archive_0` through `keyed_archive_4` record secure coding and
  round trips for string, range, predefined, inverted predefined and mutable string
  sets. They record the keys `NSString`, `NSRange`, `NSBuiltinID`, and
  `NSIsInverted` for those representations. They record the class lists but
  do not record values for the numeric archive fields.
- Q18. `trim_inverted_0` yields `abc`, `search_non_bmp_2` finds a two-unit range,
  and `percent_encode_empty_3` encodes both ASCII and non-ASCII bytes.
- Q19. `compile_openstep_unicode_reserved_base` imports the constant and records
  62464 after converting it to Int.

## Probes awaiting oracle observations

- Supplementary string probes record membership at the supplementary points and
  at their low-16-bit BMP projections after initialization, insertion, and string
  removal. They use single, repeated, distinct, and mixed BMP/supplementary inputs
  in both orders. Separate probes record the remaining members after range removal
  and the membership and bitmap after union with a range, bitmap, or string set.
- Bitmap probes supply duplicate planes with distinct bits and complete all-zero
  blocks, alone or after a populated block for the same plane. They record membership,
  serialized length, plane order, and offsets and values of nonzero bytes. These
  records determine the complete output bitmap.
- Archive probes record numeric builtin and range payloads, fields emitted for
  bitmap, empty, and mutated factory sets, and round-trip membership. For a bitmap
  archive with a secondary builtin ID, separate probes vary the inversion field
  between absent, false, and true. Membership samples distinguish a bitmap member,
  a letter absent from the bitmap, and points outside both sets.
- Description probes cover a range, a supplementary string, and a mutated
  predefined set, including their inverses. Bridge probes compare identity across
  casts, attempt mutation when the returned reference supports it, and record
  subsequent value and reference membership.
- A separate public probe records the constant's inferred Swift type before
  conversion and the converted value, retaining the original value probe.

## Probe coverage

`make conform FILTER=Foundation/CharacterSet` reported 463/463 public probes
passing on the Nashi target. The related runs reported 2071/2071 for
Foundation/NSString, 464/464 for Foundation/Locale, and 1010/1132 for Foundation/String.
None of the String failures appear in the recorded passing list.

Public probes cover predefined membership across the Unicode domain, value and reference
operations, bitmap input and output, file loading, equality, bridging, coding, and the
String and NSString interactions in Q18. Potentially trapping bitmap, range, and membership
inputs have separate public probes so the oracle can attribute process termination.
The protected coverage under `conformance/holdout/` samples predefined membership,
initializers, mutation and algebra, inversion and planes, bitmap and file handling,
equality, bridging, descriptions, coding, and string interactions with other inputs.

The earlier Foundation/String plane goldens agree with the new domain ranges for
letters (plane 1), alphanumerics (planes 1–16), and punctuation (planes 1–16).
The String unit program derives letter and alphanumeric membership from general
categories across the Tangut blocks and uses scalar membership for mixed strings.
Those expectations differ from the oracle's domain ranges and mixed-string records.

The simulator compiler diagnosed `NSCharacterSet.init(charactersInString:)` as obsoleted
in Swift 3 and directed callers to `init(charactersIn:)` (Q16). The simulator compiler
also rejected using a `NSMutableCharacterSet` instance as `Sendable` because the inherited
`NSCharacterSet` conformance is unavailable, despite the conformance listed by [MCS].
The compile probe now exercises the mutable class's metatype separately.
The Nashi Swift 6 compiler diagnoses both the renamed initializer and the missing
instance Sendable conformance. These diagnostics are the negative evidence for the
two inventory entries, which are marked unavailable on iOS. The oracle and
conformance harness treat compiler rejection as a build error and can record a
golden only after the probe builds. A negative compiler golden for either entry
therefore requires harness support for expected build failures. The successful
mutable metatype probe checks only `SendableMetatype`.
The Q19 visibility probe compiled and recorded `NSOpenStepUnicodeReservedBase` as 62464.

## Ended the process

- Bridge identity. The simulator ended when `addCharacters(in: "!")` was called on
  the first `NSCharacterSet` reference bridged from
  `CharacterSet(charactersIn: "a")` after a successful cast to
  `NSMutableCharacterSet`. The simulator diagnostic identified the receiver as
  immutable. Mutation requires mutable backing storage, and a successful cast
  alone did not establish that precondition. The repaired probe records the cast
  result and reference identity before mutating an explicit `mutableCopy()`.
  The mutable-source bridge probe separately records the result of mutating a
  reference obtained from a value initialized through a mutable source.
- Q5. The simulator ended while calling `NSCharacterSet(range:)` before the
  initializer returned an instance. The inputs were location `NSNotFound` with
  length 1, and U+10FFFF with length 2. A nonempty range must lie entirely within
  U+0000 through U+10FFFF. The repaired probes use an empty range at U+10FFFF and
  a two-element range ending there. The existing last-point probe checks length 1.
- Q7. The simulator ended while calling `CharacterSet(bitmapRepresentation:)`
  before the initializer returned a value. The 16385-byte input had byte 12 set
  to 2 and a supplementary block marked plane zero, with one bit set at the offset
  corresponding to U+F600. A complete supplementary block cannot be marked plane
  zero because the leading block already represents that plane. The repaired
  probe uses a plane-one block, and a separate probe inspects the malformed input
  immediately before the initializer would be called.

## Implementation

- `Sources/Foundation/String/CharacterSet.swift` holds membership and bitmap storage.
  `CharacterSetPredefined.swift` holds the recorded domain ranges and
  `CharacterSetMembers.swift` supplies algebra, descriptions, Codable and bridging.
- `Sources/Foundation/String/NSCharacterSet.swift` supplies the reference classes
  and the inherited initializers. `CharacterSetCoding.swift` handles keyed archiving.
- `Sources/Foundation/String/NSString.swift` uses the shared percent encoder for
  `addingPercentEncoding(withAllowedCharacters:)`.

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
  The `supplementary_string_*` probes record only supplementary members for pure
  supplementary strings, including repeats and multiple distinct scalars. Mixed strings
  project to the BMP in either order during initialization and insertion into an empty
  set. String removal clears the original supplementary scalar and leaves its BMP
  projection, as recorded in `supplementary_string_bmp_first` and
  `supplementary_string_bmp_last`.
  `insert_string_2`, `mutable_add_string_2`, and `mutable_formUnion_2` record that
  adding U+1F600 to the mixed set does not make it a supplementary member.
  `supplementary_range_removal` preserves independently inserted BMP points while
  clearing the targeted supplementary interval.
  The `supplementary_union_*` probes retain its BMP projection after range removal and
  show that subsequent unions can add supplementary members from range, bitmap, and string
  operands. The implementation promotes string storage on supplementary range removal. It retains
  previously occupied supplementary blocks, which accounts for the nonempty result of
  `remove_range_closed_2` without inventing BMP members for pure supplementary strings.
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
  `bitmap_blocks_duplicate` uses the last complete block for a repeated plane.
  `bitmap_blocks_duplicate_zero` and `bitmap_blocks_zero` serialize the supplied
  plane even when its block has no set bits. With a zero BMP block and a single
  zero plane-one block, `bitmap_only_zero_supplementary_plane` reports nonempty,
  unequal to the empty set, and true for planes 0 and 1 but false for plane 2.
  `supplementary_removed_range_bitmap` likewise reports plane-one membership
  and inequality with the empty set after removal, even though the serialized
  plane-one block is zero and the sampled BMP points are absent.
- Q8. The `file_*` probes report nil for missing paths and successful reads for both
  extensions and empty files. The simulator does not require the `.bitmap` suffix in D16.
- Q9. All three `insert_scalar_*` calls report true, including insertion of an existing
  member. All three `update_scalar_*` calls return the input scalar, including when
  the set was empty. These results differ from the SetAlgebra contract in D7.
  `remove_scalar_*` returns the removed member when present and nil otherwise.
- Q10. `equality_*` and `reference_equality_*` record equality and matching hashes
  across constructions. The latter also record matching AnyHashable values after bridging.
  In `bitmap_equality_zero_supplementary_plane`, the bitmap for U+0061 and the same
  bitmap with a zero plane-one block compare unequal but hash alike. Equality
  therefore also depends on explicit zero supplementary blocks, beyond the
  membership comparison described in D11.
- Q11. `subtracting_predefined`, `superset_*`, and `planes_*` record algebra and
  plane membership. Plane indices 17 and 255 report false.
- Q12. `bridge_copy_*` records a mutable reference type after bridging a snapshot
  back. Later mutation of the source does not affect that snapshot.
  `bridge_mutated_factory` records the already-mutated membership after bridging.
  `bridge_identity_value` records the same mutable-class reference on repeated casts
  of a string-created value. Its mutable copy is separate, and changing that copy
  leaves the value and the reused reference unchanged.
  `bridge_identity_mutable_source` records different references on repeated casts
  after a mutable-source snapshot. Changing one leaves the value and other references unchanged.
- Q13. The `factory_*_independence` probes report distinct objects and independent
  membership. `bridge_copy_*` reports that copying the sampled mutable sets also
  yields mutable objects, contrary to D15.
- Q14. `codable_json_*` and `codable_plist_*` record the `bitmap` data field and
  successful round trips. `decode_missing_key` records `bitmap` as missing.
  `decode_empty_bitmap` and `decode_one_byte` record an 8192-byte output.
- Q15. `description_*` record stable value descriptions and only an address marker
  for the reference descriptions. The stable forms observed are Empty, Items,
  Predefined Letter Set (also when inverted), and Bitmap within the CFCharacterSet wrapper.
  The `description_construction_*` probes record Range for a range and for a
  supplementary singleton, and Bitmap for a mutated predefined set. The inverse
  of each retains the corresponding description.
- Q16. The simulator compiler diagnosed the old initializer spelling as obsoleted
  in Swift 3 and directed callers to `init(charactersIn:)`.
- Q17. `keyed_archive_0` through `keyed_archive_4` record secure coding and
  round trips for string, range, predefined, inverted predefined and mutable string
  sets. The reference initialized from a string archives under NSCharacterSet
  in `keyed_archive_0`. The explicitly mutable reference archives under
  NSMutableCharacterSet in `keyed_archive_4`. The probes record the keys
  `NSString`, `NSRange`, `NSBuiltinID`, and
  `NSIsInverted` for those representations. The `archive_payload_*` probes record
  builtin ID 5 for letters and a packed range of 416611827715 for location 97
  and length 3. The sampled empty set uses `NSString`. The bitmap-backed and
  mutated factory sets use `NSBitmap`.
  In the `archive_secondary_builtin_*` probes, a secondary builtin supersedes the
  bitmap membership at the sampled points. An absent or false `NSIsInverted2`
  selects letters. A true field selects their complement.
  `archive_secondary_builtin_only` decodes a secondary decimal-digit builtin
  without a bitmap. `archive_secondary_builtin_conflicting` decodes the primary
  letter builtin when both IDs are present and there is no bitmap. Both decodes
  succeed without an error.
- Q18. `trim_inverted_0` yields `abc`, `search_non_bmp_2` finds a two-unit range,
  and `percent_encode_empty_3` encodes both ASCII and non-ASCII bytes.
- Q19. `compile_openstep_unicode_reserved_base` records 62464 after conversion.
  `openstep_unicode_reserved_base_type` records the inferred type as Swift.Int.

- Q20. For both String and NSString, `trim_all_members` returns an empty string
  and `trim_preserves_interior` retains the interior separator. The split probes
  record empty components around adjacent and terminal separators and the original
  string as the sole component when no separator matches. The bounded backwards
  search probes find the match at offset 3 and report no match when the bounds
  exclude it. The percent-encoding probes preserve an allowed plus, encode space
  and the UTF-8 bytes of é, and encode the percent in an existing escape whose
  percent is excluded. `compile_substring_members` records successful compilation
  of the same API families on Substring.

- Supplementary-only string and range sets record plane membership through both
  value and reference APIs, including plane zero.
- Explicit plane blocks are probed with supplementary-only membership and with
  an all-zero block through intersection, subtraction, symmetric difference,
  inversion, Codable, and keyed archiving. The probes record plane membership,
  emptiness, equality, and the serialized block layout.
- Strings longer than 64 UTF-16 units exercise value construction, value
  insertion, and reference construction with ASCII and mixed supplementary
  input. The probes record value descriptions, public mutable casts, copy
  membership and bitmap agreement, and keyed-archive fields. Separate probes
  sweep UTF-16 lengths through 66 using distinct and repeated BMP units and
  mixed BMP and supplementary input to locate any storage transition.
- Combining two nonempty string-built sets is probed through value insertion,
  both union forms, and mutable reference addition. Combined UTF-16 lengths
  60 through 66 cover disjoint BMP input, repeated units shared across operands,
  and BMP and supplementary input in both operand orders. The probes record
  descriptions, membership, bitmap layout, archive keys, and public mutable casts.

- Q21. The nine `string_storage_*` sweeps change from Items to Bitmap and
  from the NSString archive key to NSBitmap at 64 UTF-16 units for distinct,
  repeated, and mixed input. This transition occurs in both string initializers
  and in insertion into an empty value. Below the transition, the mixed sweeps
  show the projected BMP member in descriptions and membership. At and above
  it, they report the original supplementary scalar. The six `long_input_*`
  probes also record Bitmap and NSBitmap for their 66-unit ASCII and 70-unit
  mixed strings. The mixed string retains U+1F600 and U+20001 without their BMP
  projections. The recorded original and copied references cast to
  NSMutableCharacterSet and agree on membership and bitmap bytes. The empty
  string initialization sweeps record NSString, while empty insertion into a
  default value records NSBitmap.
- Q22. `supplementary_planes_range` reports only plane 1 for a range confined
  to that plane. `supplementary_planes_string` reports planes 0, 1 and 2 for
  its two supplementary string scalars.
- Q23. The `explicit_plane_*` probes round-trip a zero plane-one block through
  Codable and keyed archiving. The sampled subtraction and symmetric difference
  retain that block, while intersection with the empty set drops it. Inversion
  produces populated blocks in all supplementary planes. The populated
  plane-one bitmap compares equal to the corresponding supplementary singleton.

- Q24. The four `append_string_storage_*` probes retain Items and the NSString
  archive key for short BMP appends. Distinct BMP members promote to Bitmap
  and NSBitmap at 64 combined units. Repeated inputs with the same three
  members retain Items through 66 input units. With BMP storage first and
  U+1F600 appended, union and formUnion retain the BMP projection at a combined
  input length of 64 and promote at 65. String insertion and mutable addition
  promote at 64. After promotion the supplementary scalar is a
  member and its BMP projection is absent in those samples. Starting from
  the supplementary singleton and appending BMP text yields Bitmap and
  preserves the supplementary scalar throughout the sampled lengths.

  In `repeated_receiver_storage_threshold`, a receiver built from 63 copies
  of "a" remains in Items storage and archives with NSString after adding
  "b" through either insert(charactersIn:) or formUnion(_:). Both results
  contain "a" and "b" and exclude the sampled "c". This confirms that the
  receiver's repeated original units do not consume append capacity.

- Mixed receivers and receivers containing two supplementary scalars are
  exercised through insertion, both union forms, and mutable reference
  addition. Short BMP and supplementary appends and combined UTF-16 lengths
  63–65 sample representation and membership, including BMP projections.

- Q25. In the four `append_supplementary_receiver_*` probes, the mixed
  receiver keeps the BMP projection of its original supplementary scalar
  after appending. All four operations promote with the sampled BMP suffix
  at a combined input length of 65, even though a BMP member overlaps.
  With a mixed suffix at that length, string insertion and mutable addition
  promote and keep the incoming supplementary scalar. Union and formUnion
  stay in Items storage with the suffix's BMP projection. The receiver built
  from two supplementary scalars promotes for every sampled append and keeps
  both original scalars. When appending the mixed suffix to that receiver,
  string insertion and mutable addition preserve the incoming supplementary
  scalar, while union uses the suffix set's projected BMP member.

- Short mixed and supplementary-only inputs are added to predefined, bitmap,
  range, inverted, and previously range-mutated receivers. Value insertion,
  both union forms, and mutable reference addition record before and after
  membership at supplementary scalars and their BMP projections, plus
  descriptions, bitmap plane blocks, and archive keys.

- Q26. In `append_nonstring_receiver_*`, the predefined, bitmap, range,
  inverted predefined, and range-removal receivers yield Bitmap descriptions,
  NSBitmap archives, and references that cast to NSMutableCharacterSet.
  String insertion and mutable addition preserve the incoming supplementary
  scalars. Union with the sampled mixed string set uses its BMP projection.
  Union and formUnion on inverted letters with the pure supplementary
  string set leave both incoming scalars absent, including U+1F600, which
  was present before union. The plane-one bit count falls by one rather than
  rising by one as it does with string insertion. This differs from D6.

  `inverted_singleton_string_union` also records both incoming scalars
  absent for inverted range and bitmap receivers containing only U+10400
  before inversion. Both union forms record the same plane-one bitmap
  for the two receiver constructions.

- Inverted predefined, string, range, and bitmap receivers are combined
  with supplementary-only input of 2, 4, 62, 64, and 66 UTF-16 units.
  The probes compare value and mutable union, both symmetric difference
  forms, and string insertion. They record incoming membership, description,
  plane-one bitmap bytes as runs, and keyed-archive keys.

- Q27. The `inverted_supplementary_operand_*` probes sample 1, 2, 31, 32,
  and 33 supplementary scalars. For the single-scalar operand, union adds
  membership on the inverted predefined, range, and bitmap receivers, and
  excludes the scalar on the inverted string receiver. The multi-scalar
  operands are excluded by union on every sampled receiver, including at
  and beyond the 64-UTF-16-unit transition. Symmetric difference excludes
  all incoming scalars for each sample. Both operations produce bitmap
  descriptions and archives. String insertion adds the incoming scalars
  on the sampled non-string receivers. Insertion on the inverted string
  receiver excludes the first scalar in all samples and includes the
  remaining ones.

  `inverted_string_insertion_order` tests U+10400 and U+1F600 in both
  orders. In each order the first scalar is absent and the second is
  present. The recorded plane-one bitmaps distinguish the two orders.

- Inverted BMP, mixed, and supplementary-only string receivers are
  sampled through value insertion and mutable reference addition. Inputs
  include both orders of mixed scalars, a repeated first scalar, and a
  first scalar excluded by the receiver. The probes record incoming scalar
  and BMP projection membership before and after, plane-one bitmap bytes,
  description, and keyed-archive keys.

- Q28. The `inverted_string_insertion_neighbors_*` probes observe the same
  behavior for value insertion and mutable reference addition. On the
  inverted BMP and mixed string receivers, leading BMP input does not
  prevent the first supplementary scalar from being excluded. With adjacent
  increasing supplementary scalars at the start, both are excluded. A
  supplementary scalar repeated after a nonadjacent scalar is present in the
  result. The existing mixed receiver's BMP projection remains excluded.
  The inverse of the purely supplementary string receiver instead includes
  every incoming scalar in all the sampled orders. The results use Bitmap
  descriptions and NSBitmap archives.

  `inverted_adjacent_insertion_order` records that both U+1F600 and U+1F601
  are absent after increasing-order insertion. In decreasing order,
  U+1F601 is absent and U+1F600 is present. The recorded plane-one bitmaps
  distinguish increasing and decreasing adjacent inputs.

- Inverted BMP string sets of 2, 64, and 66 UTF-16 units receive longer
  supplementary runs, runs interrupted by a BMP scalar, runs crossing word
  and plane boundaries, and repeated or overlapping pairs. Value insertion
  and mutable reference addition record each incoming scalar's membership
  and the relevant bitmap plane bytes as runs.

- Q29. The two `inverted_supplementary_runs_*` probes report the same
  insertion behavior for receivers built from 2, 64, and 66 BMP UTF-16 units.
  The first increasing supplementary run remains excluded across a bitmap
  word boundary and across intervening BMP input. A plane boundary ends the
  run for membership. A later run restores membership for repeated scalars, including when
  it overlaps only part of the first run. The value and mutable-reference
  probes agree with each other. For the U+1FFFF, U+20000 pair, both report
  U+20000 as a member but serialize plane two with bits for U+20000 and
  U+2FFFF cleared.

  The two `inverted_cross_plane_insertion_*` probes extend this result to
  the adjacent U+2FFFF and U+30000 pair. In both adjacent pairs, the lower
  scalar is absent and the higher scalar and last scalar of the higher
  plane are present. The serialized higher-plane block nevertheless clears
  its first and last bits. For the gapped U+1FFFF and U+20001 pair, both input
  scalars are absent and each block clears only its own input's bit.

  `inverted_cross_plane_followup` records that inserting "a" afterward
  makes it a member while preserving the plane-two bitmap and membership
  of U+20000 and U+2FFFF.

- Cross-plane insertion probes compare an edge pair with a longer run
  starting at U+1FFFC. They record scalar membership and complete plane-one
  and plane-two bitmap blocks after insertion, copying and bridging, coding,
  inversion, set algebra, and edits at the affected scalars. Equality and
  hash comparisons use a bitmap rebuilt from public membership in those
  two planes.

- Q30. In `cross_plane_exclusion_lifecycle_value` and
  `cross_plane_exclusion_lifecycle_mutable`, copying and bridging preserve
  the original membership and serialized exclusions. Codable and keyed
  archive decoding reconstruct membership from the bitmap and compare equal
  to the original. A bitmap rebuilt from membership instead compares unequal
  and hashes alike. Inversion complements membership and the serialized bits
  separately. The sampled union and scalar or string insertion materialize the
  affected plane's serialized exclusions before adding the member. Scalar and
  string removal also materialize the plane before clearing the member.
  Intersection with the inverted supplementary singleton and subtraction of
  the singleton both clear sampled supplementary membership through U+30000,
  and retain zero blocks for planes 1 and 2. `cross_plane_algebra_bmp` records
  unchanged BMP membership and bitmap bytes after both operations. It also
  records that plane three remains serialized. Removing the last scalar
  of plane two restores the first bit for the adjacent pair but not for the
  longer run.

- After cross-plane insertion, value subtraction and intersection and
  mutable reference intersection and removal sample operands within and
  across planes. The set operations compare range, string, and bitmap
  construction. The probes record membership across all supplementary
  planes and preserve every serialized supplementary block as byte runs.

- Q31. The `cross_plane_algebra_operands_*` probes distinguish value subtraction
  and intersection with the inverted operand from direct mutable range and
  string removal. For the sampled range and string operands, subtraction and
  intersection keep supplementary members where the receiver's serialized
  bits intersect the uninverted operand. For the bitmap operand, the result
  keeps the difference within its populated supplementary plane and clears
  the other supplementary planes. The recorded BMP memberships are preserved
  and all sixteen supplementary headers remain. Direct removal within one
  plane materializes that plane and clears the requested members. Direct
  removal of the contiguous cross-plane input clears its serialized bits
  while preserving the sampled membership.

- Additional operands place bitmap blocks in planes 1 and 4, alone
  and in combination, and combine BMP and supplementary membership.
  Mutable removal also samples cross-plane ranges outside the inserted
  run and gapped strings spanning planes. The probes record scalar
  membership, plane headers, and complete serialized blocks as byte runs.

- Q32. In `cross_plane_algebra_operand_shapes_*`, bitmap operands with BMP and
  supplementary members remove the sampled BMP member and still apply the
  supplementary block rule in Q31. A direct range removal covering all of
  planes 1 and 2 clears both blocks and retains their headers. A range
  starting in the BMP and ending in plane 2 can produce different membership
  and serialization in planes 1 and 2. Direct partial range and string removal
  near a later edge can also change membership and serialization independently.

  For the four sampled ranges in `cross_plane_bmp_start_offsets`, both
  algebra operations use the BMP start offset in the intermediate block.
  In each sample the last block's end offset precedes its start offset in
  a different byte. Its recorded bytes fit an ending prefix and the suffix
  of the start byte, intersected with the receiver's serialized bits.
  In `cross_plane_mutable_removal_edges`,
  removing a pair or longer contiguous run across the later edge clears the
  input members in the first plane. In the continuation plane, the range
  preserves sampled membership while its bitmap clears the prefix and the
  copied tail offsets. Gapped string removal omits those copied exclusions, while removal
  by the covering range includes them. Both routes restore the leading bit
  of the prior continuation plane in the sampled later-edge cases.

- The BMP-start range boundary probes add same-byte endpoints, ends at
  or above the start offset, aligned starts, U+FFFF, and ends in planes
  1 through 4. Value subtraction and value and mutable intersection record
  membership around each offset and its byte boundaries together with every
  serialized supplementary block.

  The `cross_plane_bmp_offset_boundaries_*` probes record the same results
  for subtraction, value intersection, and mutable reference intersection.
  They include terminal offsets below, equal to, and above the BMP start
  offset within one byte, as well as endpoints in different bytes and in
  planes 1 through 4. A reversed interval within one byte clears the
  terminal block, while reversal across bytes retains the two endpoint
  masks. For forward offsets the sampled blocks retain the inclusive
  interval wherever the receiver's serialized bits are set.

## Probe coverage

`make conform FILTER=Foundation/CharacterSet` reported 575/575 public probes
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
  The repaired probe's golden records the same reference across all three casts.
  Direct mutation ended the process before another cast or membership observation
  could run, so there is no post-mutation state to record for that receiver.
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

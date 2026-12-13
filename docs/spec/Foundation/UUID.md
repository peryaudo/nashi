<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/UUID

Spec memo for the area `Foundation/UUID` (PROMPT.md §7.6 step 2). It covers the value type
`UUID`, the class `NSUUID`, and the bridge between them. Everything below is a summary in our own
words; pages are cited by URL and not quoted. The pinned oracle is iOS 26.2
(`oracle/ORACLE_ENV.json`). The public goldens record the observations below.

## Sources

| Tag | Source (fetched 2026-12-13) |
|---|---|
| D-type | https://developer.apple.com/documentation/foundation/uuid |
| D-init | https://developer.apple.com/documentation/foundation/uuid/init() |
| D-init-uuid | https://developer.apple.com/documentation/foundation/uuid/init(uuid:) |
| D-init-string | https://developer.apple.com/documentation/foundation/uuid/init(uuidstring:) |
| D-uuid | https://developer.apple.com/documentation/foundation/uuid/uuid |
| D-string | https://developer.apple.com/documentation/foundation/uuid/uuidstring |
| D-random | https://developer.apple.com/documentation/foundation/uuid/random(using:) |
| D-ns | https://developer.apple.com/documentation/foundation/nsuuid |
| D-ns-init | https://developer.apple.com/documentation/foundation/nsuuid/init() |
| D-ns-string | https://developer.apple.com/documentation/foundation/nsuuid/init(uuidstring:)-8t9n3 |
| D-ns-bytes | https://developer.apple.com/documentation/foundation/nsuuid/init(uuidbytes:)-2p4d5 |
| D-ns-getbytes | https://developer.apple.com/documentation/foundation/nsuuid/getbytes(_:) |
| D-ns-uuidstring | https://developer.apple.com/documentation/foundation/nsuuid/uuidstring |
| D-ns-compare | https://developer.apple.com/documentation/foundation/nsuuid/compare(_:) |
| D-ns-coder | https://developer.apple.com/documentation/foundation/nsuuid/init(coder:) |
| D-ns-synth | https://developer.apple.com/documentation/foundation/nsuuid/init(uuidbytes:)-4fntq , https://developer.apple.com/documentation/foundation/nsuuid/init(uuidstring:)-8kcx |
| D-swift | requirement pages of the Swift protocols under https://developer.apple.com/documentation/swift/ (`customstringconvertible/description`, `customdebugstringconvertible/debugdescription`, `customreflectable/custommirror`, `hashable/hash(into:)`, `equatable/==(_:_:)`, `comparable/<(_:_:)`, `encodable/encode(to:)`, `decodable/init(from:)`), and https://developer.apple.com/documentation/foundation/referenceconvertible , https://developer.apple.com/documentation/foundation/nscopying/copy(with:) |
| OSS | swift-foundation at the vendored commit (ADR-0041), https://github.com/swiftlang/swift-foundation/blob/5fa10afe2b806f979c8a888e8bdeef0b321bf33c/Sources/FoundationEssentials/UUID.swift and `Sources/_FoundationCShims/uuid.c` beside it (in the repository under `ThirdParty/swift-foundation`) |
| OSS-bridge | the Swift overlay of Apple's Foundation before swift-foundation, https://github.com/apple/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/UUID.swift (the `_ObjectiveCBridgeable` requirements and `NSUUID`'s custom `AnyHashable` form) |

The pages were read in their JSON form (`https://developer.apple.com/tutorials/data/documentation/<path>.json`).
The Objective-C selectors named below are the `externalID` fields of those pages.

## Scope

- `UUID`: `init()`, `init(uuid:)`, `init?(uuidString:)`, `uuid`, `uuidString`,
  `random(using:)`, and the conformances D-type lists that belong to Foundation or the standard
  library: `Comparable`, `CustomDebugStringConvertible`, `CustomReflectable`,
  `CustomStringConvertible`, `Decodable`, `Encodable`, `Equatable`, `Hashable`,
  `ReferenceConvertible`, `Sendable`. Their requirement members have no page under the type and
  are recorded in `api-docs` with `requirementOf` and the protocol's page.
- `NSUUID`: `init()`, `init?(uuidString:)`, `init(uuidBytes:)`, `getBytes(_:)`, `uuidString`,
  `compare(_:)`, `init?(coder:)`, and the conformances D-ns lists: `NSCopying`, `NSCoding`,
  `NSSecureCoding`, `Sendable`, and those every `NSObject` subclass has (`Equatable`, `Hashable`,
  `CVarArg`, `CustomStringConvertible`, `CustomDebugStringConvertible`, `NSObjectProtocol`).
- The bridge: `UUID.ReferenceType` is `NSUUID` (D-type, "Using Reference Types"; D-ns, overview
  and aside), with the four `_ObjectiveCBridgeable` requirements and `NSUUID`'s
  `_HasCustomAnyHashableRepresentation` conformance as OSS-bridge declares them.
- Not here: `CVAttachmentValueRepresentable` (CoreVideo) and `EntityIdentifierConvertible`
  (AppIntents), which D-type lists but which those modules declare; `CFUUID` (CoreFoundation);
  the C types `uuid_t` and `uuid_string_t`, which Darwin declares on iOS and which the vendored
  swift-foundation declares itself. `Copyable`, `Escapable`, `SendableMetatype` need no entry.

### Decisions taken from the pages

- D-ns-synth are two pages generated for the same Objective-C selectors as `init(uuidBytes:)` and
  `init(uuidString:)` (their `externalID` ends in `SYNTHESIZED`), spelled with capitalised labels
  `UUIDBytes:` and `UUIDString:`. The oracle's compiler refuses both as obsoleted in Swift 3 (K3
  in "Oracle observations"). They are unavailable, not deprecated: their `api-docs` entries carry
  `null` availability for every platform, `"deprecated": false`, and no compile probe, and Nashi
  does not declare them.
- `compare(_:)` takes a `UUID` in Swift although its selector `compare:` names another `NSUUID`
  (D-ns-compare); it is declared with the Swift type the page shows and without `@objc`, since
  the page's abstract states its Swift use only.
- The `Comparable` conformance has no availability on D-type; OSS marks it iOS 17. `api-docs`
  records iOS 17.0 for it from OSS. K2 confirms the operator at the probe app's deployment
  target and does not establish its introduction version.

## Documented behavior

### UUID

- A UUID is a 128-bit value, 16 bytes; as an array of bytes it has no byte order to consider
  (D-ns, overview).
- `init()` makes a UUID from random bytes following RFC 4122 version 4 (D-init).
- `init(uuid:)` makes a UUID from the 16-byte C tuple (D-init-uuid).
- `init?(uuidString:)` parses the text form, example `E621E1F8-C36C-495A-93FC-0C247A3E6E5F`,
  and gives nil when the text is not a valid representation (D-init-string). Which texts are
  valid is not stated beyond the example (P1–P20).
- `uuid` gives the 16 bytes (D-uuid). It is read-only in Swift (`{ get }`); the oracle's
  compiler refuses an assignment to it (see "Answers to the probe change of commit 06c83add4").
- `uuidString` gives the text form, with an upper-case example (D-string).
- `random(using:)` makes a random UUID from the given generator; it is available from iOS 26.4
  (D-random), later than the oracle's 26.2.
- OSS: `description` and `debugDescription` give `uuidString`; `==` compares the 16 bytes;
  `hash(into:)` feeds the 16 bytes to the hasher; `<` orders by the bytes as unsigned values from
  byte 0 to byte 15 (computed without branching); the custom mirror has no children and the
  display style `struct`; `Encodable` writes `uuidString` into a single-value container and
  `Decodable` reads a string from one, throwing `DecodingError.dataCorrupted` with the decoder's
  coding path when `init?(uuidString:)` refuses it; `random(using:)` draws two `UInt64` values,
  then sets the version nibble (high half of byte 6) to 4 and the top two bits of byte 8 to `10`.
- OSS, parsing: on Darwin the vendored shim hands the text to the C library's `uuid_parse`; on
  other systems it reads 16 hexadecimal pairs with `sscanf` in the 8-4-4-4-12 layout and accepts
  only when exactly 36 characters were consumed and the text ends there. `sscanf`'s `%x`
  conversion also accepts leading white space, a sign and a `0x` prefix within a pair, so this
  path can accept texts iOS refuses: P6, P14 and P15 are where the vendored type is most likely
  to need correcting (ADR-0099).

### NSUUID

- The object form of `UUID`; use it for reference semantics (D-ns). Objects made by `NSUUID`
  follow RFC 4122 version 4 and are made from random bytes (D-ns, D-ns-init).
- The text form is hyphen-punctuated hexadecimal (D-ns, example
  `68753A44-4D6F-1226-9C60-0050E4C00067`). `init?(uuidString:)` (selector
  `initWithUUIDString:`) gives nil for invalid text (D-ns-string).
- `init(uuidBytes:)` (selector `initWithUUIDBytes:`) makes an object from raw bytes; the pointer
  is optional and the page does not say what nil gives (B2).
- `getBytes(_:)` (selector `getUUIDBytes:`) writes the 16 bytes to the pointer
  (D-ns-getbytes).
- `uuidString` (selector `UUIDString`) is the formatted text, upper-case example
  (D-ns-uuidstring).
- `compare(_:)` (iOS 15) compares the receiver with another UUID in constant time and gives a
  `ComparisonResult` (D-ns-compare). The order it uses is not stated (O3).
- `NSUUID` is not toll-free bridged with `CFUUID`; two objects are not to be compared by pointer;
  `isEqual(_:)` compares them (D-ns).
- `init?(coder:)` exists (D-ns-coder, no text); the class adopts `NSSecureCoding` (D-ns).

### The bridge

- `UUID` bridges to `NSUUID` (D-ns, aside; D-type). OSS-bridge: converting to the object makes an
  `NSUUID` from the bytes; converting back reads the object's bytes and always succeeds for a
  non-nil object; `NSUUID`'s `AnyHashable` form is the `UUID` with the same bytes, so the two
  are equal as `AnyHashable`.

## Means of observation

Nothing here is a statement about Apple's behavior.

- **No random value is recorded.** A UUID made by `init()`, `NSUUID()`, or any call whose
  result may be random is recorded only through properties: whether byte 6 has high nibble 4,
  whether byte 8's top two bits are `10`, whether two such values differ, the length of
  `uuidString`, and whether `uuidString` consists of upper-case hexadecimal digits and hyphens in
  the 8-4-4-4-12 layout. Never its bytes or text.
- **Fixed inputs** are written as byte tuples or literal strings in the probe: the nil UUID (all
  zero), all `0xFF`, bytes `0x00…0x0F`, and the documentation's two examples.
- Bytes are recorded as an array of 16 `Int`s, or as one upper-case hexadecimal string of 32
  digits. An optional result is recorded as `nil` or its bytes.
- **Hash values** only as equalities within one run, never as numbers (`Hasher` is seeded per
  process).
- **Identity** with `===` on two objects both kept alive to the end of the probe. Class by
  `isMember(of:)`/`isKind(of:)` with `NSUUID`, and by `NSStringFromClass(type(of:))` only in the
  probes K-named for it (O6).
- **Addresses** in text are masked as `0x?`.
- **May end the process.** Such a call is alone in its probe, after every other value is
  recorded; if the process ends, the memo keeps only that fact, the precondition and the
  bounding probes.
- **Availability.** The oracle is iOS 26.2. Its SDK rejects `random(using:)` even inside
  `#available(iOS 26.4, *)` (K5). The public compile probe exercises that declaration on Linux,
  and on Darwin only when built by Swift 6.3 or later.

## Oracle observations

- `compile_type_UUID`, `compile_init`, and `compile_init_uuidString` each record
  `compiles: true` for the value type and its zero-argument and failable string initializers,
  respectively. The `random_uuid_*` and `parse_*` probes record initializer behavior
  separately.
- The public compile probes exercise 46 of the 47 current documentation entries on the
  pinned oracle, including the `ReferenceType` alias. For the remaining entry,
  `UUID.random(using:)`, the golden of `compile_random_using_guarded` records completion
  with the call excluded on Darwin (K5). The same probe compiles the call on the Nashi target.
  `compile_less` compiles `<` without an availability guard for the probe app’s deployment
  target (K2). `compile_conforms_UUID_Comparable` also compiles a use of the conformance at
  that target.
- P1–P20, N1. The `parse_*` probes show that both initializers accept ASCII hexadecimal in
  either case in the 8-4-4-4-12 layout, including all zeros, all ones, and the version and
  variant in `parse_version_1_variant_c`. `parse_nul_then_x` shows that both stop at NUL.
  Both reject malformed inputs, including signs, hexadecimal prefixes and whitespace that
  the vendored non-Darwin parser can accept.
- T1–T4. `string_*` records uppercase text and fixed-value round trips.
  `description_equals_string`, `debug_description` and `interpolation_and_reflecting` record
  the same text. `mirror_children` and `mirror_display_style` record zero children and struct
  style. `dump_text` records one line with a dash, a space and the UUID string.
- R1–R2. The `random_uuid_*` and `random_nsuuid_*` goldens record the version and variant bits
  and canonical layout. The Swift value also round trips and two consecutive values differ.
- O1–O4. `equal_two_ways` and `equal_differs_byte15` show bytewise equality.
  The `less_*` and `nscompare_*` probes show unsigned lexicographic ordering from byte 0.
  `hash_combine_bytes` records hashing the raw bytes. `hash_equal_for_equal` and
  `hash_set_duplicate` record consistent hashes and deduplication.
- O5–O7. `ns_isEqual_*` records equality with an equal NSUUID or UUID in Any and false for
  a string or nil. `ns_hash_equal` records consistent hashes. `ns_class_init` and
  `ns_class_from_string` record the concrete subclass name. `ns_description` records the
  UUID string. `ns_debug_description` prefixes it with the concrete class and address.
- N2–N3, B1–B2. `ns_getBytes_prefilled` records exactly 16 bytes written.
  `ns_uuidBytes_sequence` records the supplied bytes and `ns_uuidBytes_nil` records all
  zeros from a nil pointer. `ns_copy_with` records identity copying.
- C1–C4. `ns_supportsSecureCoding` records true. `ns_archive_keys` records inline data under
  `NS.uuidbytes`. `ns_archive_classname` records NSUUID as the archive class.
  `ns_unarchive_roundtrip` records equal bytes and a concrete subclass on decode.
  `ns_archive_uuid_value_root` records the same archive from a bridged value.
- C5–C9. `codable_json_encode_*` records uppercase strings. `codable_json_decode_lower` and
  `codable_json_decode_upper` accept either case. `codable_json_decode_invalid_error`
  records dataCorrupted at Index 0 with the vendored diagnostic and nil underlying error.
  `codable_json_decode_number_error` records typeMismatch at Index 0.
  `codable_plist_xml_encode` records a string element.
- X1–X4, X6. `bridge_roundtrip`, `bridge_any_*` and `bridge_array_*` record the casts and bytes.
  `bridge_anyhashable_equal`, `bridge_anyhashable_set` and `bridge_dictionary_key` record
  cross-type equality and key behavior. `bridge_same_object_twice` records equal objects
  with separate identities. `bridge_anyhashable_payload` records the dynamic type of
  `AnyHashable(NSUUID).base`, and `bridge_array_foreign_element` the conditional cast to
  `[UUID]` of an `NSArray` that also holds an `NSNumber`.
  `codable_plist_xml_decode` records `PropertyListDecoder` reading `[UUID]` (C5–C9).
- X5. `bridge_subclass` records nil from the inherited string initializer on a subclass
  with no overrides. `bridge_subclass_init_coder` records nil when an NSUUID archive
  is decoded as a subclass using the inherited initializer. `bridge_subclass_init_bytes`
  records a subclass instance with a 16-byte result. `bridge_subclass_override_getBytes`
  records the bytes supplied by the override in the bridged Swift value.
- `ns_init_coder_missing_bytes`, `ns_init_coder_short_bytes` and `ns_init_coder_long_bytes`
  record no decoded object when an NSUUID archive omits the byte entry or stores a short
  or long byte sequence. `ns_init_coder_nil_key` records no NSUUID for an NSString root.
- `compile_NSUUID_init_uuidBytes_label`, `compile_NSUUID_init_uuidString_label` and
  `compile_NSUUID_init_coder_label` compile the lower-case Swift initializer labels.
  `compile_uuid_property_setter` reads `uuid` as a 16-byte tuple.

### Answers to the probe change of commit 06c83add4

The oracle answered two probe texts of that commit; neither answer is a golden (a compile
refusal and an ended process record none), so they are cited by the probe text at 06c83add4 and
the oracle's answer to it as the item record of `Foundation/UUID` states it. Both probes are
repaired under their ids to calls the oracle completes, and no probe asks either question again.

- K4, `UUID.uuid` is get-only. `compile_uuid_property_setter` at 06c83add4 declared
  `var u = UUID()` and assigned a 16-byte tuple to `u.uuid`; the oracle's compiler refused the
  assignment, so the probe did not build. This agrees with D-uuid (`{ get }`). A Nashi `UUID`
  whose `uuid` has a setter accepts code the oracle refuses and must lose the setter (ADR-0099).
  ADR-0135 records the compiler diagnostic: `cannot assign to property: 'uuid' is a get-only property`.
- `NSUUID(coder:)` with a non-keyed coder that yields no bytes ends the process. `ns_init_coder_non_keyed` at
  06c83add4 used an `NSCoder` subclass whose `allowsKeyedCoding` is false and whose
  `decodeBytes(forKey:returnedLength:)` returns nil, recorded `allowsKeyedCoding` (false), then
  called `NSUUID(coder:)`: the process ended with an uncaught `NSInvalidUnarchiveOperationException`
  before the result was recorded. The golden for `ns_init_coder_non_keyed` records only that the
  coder reports `false`. For keyed coders, `ns_init_coder_missing_bytes`,
  `ns_init_coder_short_bytes`, and `ns_init_coder_long_bytes` record no decoded object.
- The discarded `ns_init_coder_non_keyed_bytes` used a non-keyed coder whose
  `decodeBytes(forKey:returnedLength:)` yields 16 bytes. The commit
  `Discard UUID ns_init_coder_non_keyed_bytes` records that the oracle ended with an uncaught `NSInvalidUnarchiveOperationException`.
  The two process exits establish the keyed-coding requirement for the observed cases.
  Nashi enforces that requirement by trapping whenever `allowsKeyedCoding` is false, before
  calling `decodeBytes(forKey:returnedLength:)`.

### What the oracle's build refused

The first texts of three compile probes (commit bbf0849b5) did not build, so none of them has a
golden of that text; each is repaired under its id.

- K3. `NSUUID(UUIDBytes: nil)` and `NSUUID(UUIDString:)` with a string literal are refused:
  `'init(UUIDBytes:)' has been renamed to 'init(uuidBytes:)'` and the like for the string, each
  noted as obsoleted in Swift 3. `compile_NSUUID_init_capital_bytes` and
  `compile_NSUUID_init_capital_string` now compile the renamed spellings.
- K5. `UUID.random(using:)` inside `if #available(iOS 26.4, *)` is refused with
  `type 'UUID' has no member 'random'`: the SDK of iOS 26.2 does not declare it.

## Not probed

- The non-keyed `decodeBytes(withReturnedLength:)` path and other byte lengths with a non-keyed
  coder. The recorded process exits cover a nil pointer and a 16-byte result from
  `decodeBytes(forKey:returnedLength:)`.
- `random(using:)` at run time: the oracle (iOS 26.2) lacks it. Settled by a run on iOS 26.4 or
  later with a deterministic generator (for example one that returns a fixed sequence of
  `UInt64`), recording the bytes. D-random and OSS describe the API pending that observation.
  No such probe is added under the current pin: on the iOS 26.2 simulator it would have to skip
  the call, so its golden would hold no bytes to compare and a target that makes the call would
  record bytes the golden lacks. It is added when the pin reaches iOS 26.4 or later.
- Constant time of `compare(_:)` and `<`: not observable by a probe.
- The unconditional conversion of a nil `NSUUID` to `UUID` (OSS-bridge force-unwraps it): public
  code reaches it only through a cast of `nil`, which the Swift runtime handles before the
  bridge; settled, if at all, by `(nil as NSUUID?) as! UUID`, which may end the process.
- The iOS signature of `random(using:)` requires a public compile probe that calls it on Darwin
  inside `#available(iOS 26.4, *)`, using the iOS 26.4 SDK or later. The pinned oracle is
  Xcode 26.3 with iOS 26.2 (`oracle/ORACLE_ENV.json`, ADR-0003), whose compiler refuses
  the call (K5), and no probe can obtain that answer from it. `compile_random_using_guarded`
  therefore makes the call on Darwin under `compiler(>=6.3)`: Xcode 26.4 is the release with
  Swift 6.3 and the iOS 26.4 SDK
  (https://developer.apple.com/documentation/xcode-release-notes/xcode-26_4-release-notes).
  An oracle pinned to it or later compiles the call when it makes the golden again, with no
  change of the probe. Until then the Apple signature stays unconfirmed by the oracle.
  Both compiler branches record `compiles: true`, so the golden must be read alongside
  the Xcode version used to build it. Confirming runtime behavior also requires an iOS
  26.4 or later simulator and the deterministic generator case above.
  `docs/known-gaps.md` tracks this gap.
  The review finding that asks for this confirmation was checked again on 2026-12-13:
  `oracle/ORACLE_ENV.json` still pins Xcode 26.3 with iOS 26.2, and the golden's
  `source_sha256` is that of the current probe text. No probe or golden changed, and a new
  oracle request under this pin would not observe the call. It stays open until the pin moves.
  Nor can the probe record which branch was built: a golden of Xcode 26.3 would then hold that
  the call was excluded, which a target that compiles the call could not match. Moving the pin
  is not a change of this area's probes or memo.
  The finding was raised again after commits `0085a0261` and `6291ffbbf`; the pin and the probe
  text were unchanged, so the same answer stands and no probe was added, repaired or discarded.

## Declarations

- `UUID` and its conformances are those of the vendored swift-foundation (`FoundationEssentials`);
  `api-docs` lists them under this area with the documentation's URLs.
- The entry of `struct UUID` is in this area (it was in `Foundation/TypeIndex` until ADR-0142),
  with the compile probe `compile_type_UUID`; every member of the type that has a page is listed
  here, so it carries no `membersTranscribed: false`. The probe `Foundation/TypeIndex/compile_UUID`
  stays where it is.
- The area has 55 API entries after moving the struct from TypeIndex. Of those, 47 are
  current entries with Apple documentation URLs, and all 47 name public compile probes
  in this area. Each golden names the linked probe and its source hash matches the Swift file.
  `UUID.init()` names `compile_init`,
  `UUID.init(uuidString:)` names `compile_init_uuidString`, and `NSUUID.init(coder:)` names
  `compile_NSUUID_init_coder_label`. Two additional entries with Apple documentation URLs
  describe the unavailable capitalised initializers below. The four bridging requirements with OSS-bridge
  URLs name `compile_bridge_*` probes with goldens.
- `Foundation/UUID` appears once in `conformance/TARGET_AREAS.txt`.
  At commit `8b91788bf`, `make conform FILTER=Foundation/UUID` exited 0 and reported
  `Foundation/UUID: public 186/186 PASS` against the Nashi target, including the Linux compile
  check for `random(using:)`. Reruns at `768f3b175` and `27d070eec` ended before
  a judge verdict. The long-run harness printed `state=exited` and `exit=killed` for both.
  At `27d070eec`, a separate check confirmed that all 47 current documentation entries
  still linked to public compile probes in this area with matching golden source hashes.
  At `b078ddb92`, all 47 linked documentation
  entries had public compile probes whose goldens matched the probe IDs and source hashes
  and contained a single `compiles: true` record. A diff at `768f3b175` against the passing
  revision was empty for the API index, UUID public probes and goldens, target area list,
  Nashi sources, and vendored swift-foundation. At `da943a6cf`, those inputs still
  matched `8b91788bf`, and all 47 current documentation entries still had matching
  public compile goldens. The target rerun ended with `state=exited` and `exit=killed`
  before reporting a judge verdict.
  At `9a7ac451c`, `tools/api-coverage Foundation` used `conformance/PASSING.txt` and
  reported 53 current UUID symbols, with zero covered in that verdict list.
- `UUID.random(using:)` (iOS 26.4) names `compile_random_using_guarded`. The oracle's SDK does
  not declare the method (K5), so the probe names it on Darwin only under `compiler(>=6.3)`: its
  golden of Xcode 26.3 attests nothing about the signature, which rests on D-random and OSS until
  an oracle run builds it with the iOS 26.4 SDK or later. The Linux build checks the Nashi declaration. The older
  `compile_random_using` only makes a `UUID()`. `tools/api-coverage` counts the entry as current,
  so a passing guarded probe covers it there without any oracle confirmation of the signature.
- `NSUUID.init(UUIDBytes:)` and `NSUUID.init(UUIDString:)` name no compile probe, being
  unavailable to Swift (K3). Their `availability.iOS` is `null`, so `tools/api-coverage` does not
  count them as current; a link to a probe of the renamed spelling would attest a declaration
  the probe never names.
- The two entries whose URL is OSS-bridge, `NSUUID:_HasCustomAnyHashableRepresentation` and
  `NSUUID._toCustomAnyHashable()`, name no compile probe; their behavior is what
  `bridge_anyhashable_equal`, `bridge_anyhashable_set` and `bridge_anyhashable_payload` record.
- `Sources/Foundation/UUID/NSUUID.swift` declares `NSUUID` (Objective-C name `NSUUID`) with the
  documented members; `Sources/Foundation/UUID/UUIDBridging.swift` declares
  `UUID: ReferenceConvertible` with the four bridging requirements. The overrides of `isEqual(_:)`,
  `hash` and `description` are NSObject's members, which D-ns tells to use for comparing.

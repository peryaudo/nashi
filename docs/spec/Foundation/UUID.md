<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/UUID

Spec memo for the area `Foundation/UUID` (PROMPT.md §7.6 step 2). It covers the value type
`UUID`, the class `NSUUID`, and the bridge between them. Everything below is a summary in our own
words; pages are cited by URL and not quoted. The pinned oracle is iOS 26.2
(`oracle/ORACLE_ENV.json`). No oracle run exists yet for this area: every item under
"Unspecified" is open, and where a golden later disagrees with a page or with OSS, the golden
decides (PROMPT.md §3).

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
  `UUIDBytes:` and `UUIDString:`. No page says whether Swift 5/6 code may call them. They are
  recorded in `api-docs` but not declared until K3 is answered (`docs/known-gaps.md`).
- `compare(_:)` takes a `UUID` in Swift although its selector `compare:` names another `NSUUID`
  (D-ns-compare); it is declared with the Swift type the page shows and without `@objc`, since
  the page's abstract states its Swift use only.
- The `Comparable` conformance has no availability on D-type; OSS marks it iOS 17. `api-docs`
  records iOS 17.0 for it from OSS, to be confirmed by K2.

## Documented behavior

### UUID

- A UUID is a 128-bit value, 16 bytes; as an array of bytes it has no byte order to consider
  (D-ns, overview).
- `init()` makes a UUID from random bytes following RFC 4122 version 4 (D-init).
- `init(uuid:)` makes a UUID from the 16-byte C tuple (D-init-uuid).
- `init?(uuidString:)` parses the text form, example `E621E1F8-C36C-495A-93FC-0C247A3E6E5F`,
  and gives nil when the text is not a valid representation (D-init-string). Which texts are
  valid is not stated beyond the example (P1–P20).
- `uuid` gives the 16 bytes (D-uuid). It is read-only in Swift (`{ get }`).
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
- **Availability.** The oracle is iOS 26.2. Code naming `random(using:)` is guarded with
  `#available(iOS 26.4, *)`; on the oracle the guarded branch does not run.

## Unspecified: confirm with a probe

Each item names what distinguishes its open answers.

### K: what the compiler decides

- K1. That every declaration in `api-docs` for the area compiles as transcribed: one compile
  probe per member, the conformances by assigning a `UUID` / `NSUUID` to a variable of each
  protocol's existential or generic constraint.
- K2. The availability of `UUID: Comparable`: whether `UUID() < UUID()` compiles without a guard
  at the project's deployment target, and if not, the diagnostic.
- K3. Whether `NSUUID(UUIDString: "…")` and `NSUUID(UUIDBytes: p)` compile in Swift; answers:
  compile and behave as the lower-case spellings / rejected with a diagnostic (record its text) /
  accepted with a deprecation warning (record it).
- K4. Whether `random(using:)` compiles without an availability guard at deployment target 26.2
  (expected: rejected, record the diagnostic), and with the guard.
- K5. Whether `UUID.ReferenceType.self == NSUUID.self`, and whether `uuid` can be assigned to
  (expected: not, record the diagnostic).

### P: which texts `init?(uuidString:)` accepts

For each text: nil, or the 16 bytes. The same texts are given to `NSUUID(uuidString:)` (N1), so
the two answers can be compared.

- P1. `E621E1F8-C36C-495A-93FC-0C247A3E6E5F` (the page's example).
- P2. The same in lower case. P3. In mixed case (`e621E1f8-…`).
- P4. The 32 digits without hyphens.
- P5. Enclosed in braces `{…}`.
- P6. With one leading space; with one leading tab.
- P7. With one trailing space. P8. With one trailing newline.
- P9. With the prefix `urn:uuid:`.
- P10. Thirty-five characters (the last digit removed).
- P11. Thirty-seven characters (one digit appended).
- P12. Thirty-six characters with hyphens in the wrong places (groups 7-5-4-4-12).
- P13. A non-hexadecimal letter (`G`) in place of one digit.
- P14. A pair that begins with `+` or `-` (`+621E1F8-…`), and a group beginning `0x`
  (`0x21E1F8-…` is too short; use `E621E1F8-0x6C-495A-…` keeping 36 characters).
- P15. A space in place of the first digit of a group after a hyphen (`E621E1F8- 36C-…`).
- P16. Full-width digits in place of ASCII ones.
- P17. The example followed by a NUL character and `X`.
- P18. The empty string.
- P19. `00000000-0000-0000-0000-000000000000` and `FFFFFFFF-FFFF-FFFF-FFFF-FFFFFFFFFFFF`.
- P20. A text whose version nibble is 1 and variant bits are not `10`
  (`E621E1F8-C36C-195A-C3FC-0C247A3E6E5F`): accepted with the bytes as written, or refused.

### T: text forms of a fixed UUID

- T1. `uuidString` of the nil UUID, of all `0xFF`, of bytes `0x00…0x0F`: case of the letters and
  layout.
- T2. Whether `description`, `debugDescription`, `"\(u)"` and `String(reflecting: u)` equal
  `uuidString`, and their text when they do not.
- T3. The custom mirror: the number of children and the display style; the text `dump(u)` writes
  into a string.
- T4. A round trip: `UUID(uuidString: u.uuidString)` equals `u` for the three fixed values.

### R: random values (properties only)

- R1. For `UUID()`: version nibble 4, variant `10`, two consecutive values differ, `uuidString`
  matches the upper-case 8-4-4-4-12 pattern.
- R2. The same for `NSUUID()` and its `uuidString`.

### O: equality, order, hashing

- O1. `==` for equal bytes made in two ways (`init(uuid:)` and `init?(uuidString:)` of P2), and
  for values differing only in byte 15.
- O2. `<` for pairs: differing only at byte 0 (`0x01` vs `0x02`), only at byte 15, `0x7F` vs
  `0x80` at byte 0 (signed or unsigned), byte 0 smaller but byte 15 larger (which byte decides),
  and equal values (`<` false both ways). Answers tell lexicographic from byte 0 apart from
  lexicographic from byte 15, and signed from unsigned.
- O3. `NSUUID.compare(_:)` for the same pairs: `orderedAscending`, `orderedSame` or
  `orderedDescending` (raw values), and whether it agrees with O2 in every pair.
- O4. Whether `hashValue` is equal for equal UUIDs; whether it equals the finalized value of a
  fresh `Hasher` given the 16 bytes by `combine(bytes:)` (as in OSS); whether a `Set` of the
  same UUID inserted twice has count 1.
- O5. `NSUUID.isEqual(_:)`: with another object of equal bytes (true/false); with an object of
  other bytes; with the `UUID` of equal bytes passed as `Any`; with an `NSString` of the same
  text; with nil. Whether `hash` is equal for two equal objects.
- O6. The class of `NSUUID()`, of `NSUUID(uuidString:)`, and of `u as NSUUID`:
  `isMember(of: NSUUID.self)` and `NSStringFromClass(type(of:))` (a private subclass name would
  appear here).
- O7. `NSUUID.description` and `debugDescription` of a fixed object, address masked: whether
  they hold the class name, an address, and `uuidString`, and in which order.

### N: NSUUID members

- N1. `NSUUID(uuidString:)` for P1–P20: nil or the bytes from `getBytes(_:)`.
- N2. `getBytes(_:)` into a 20-byte buffer prefilled with `0xAA`: the 20 bytes after the call
  (whether exactly 16 are written).
- B1. `NSUUID(uuidBytes:)` with a pointer to bytes `0x00…0x0F`: `uuidString` and bytes.
- B2. `NSUUID(uuidBytes: nil)`: whether the result equals the nil UUID; if not, whether it is a
  version-4 value (never record its text). Answers: zeros / random version 4 / other / process
  ends.
- N3. `copy(with:)`: whether the result is the same object (`===`), is an `NSUUID`, and is equal.

### C: coding

- C1. `NSUUID.supportsSecureCoding`.
- C2. `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding: true)` of a fixed
  object: whether it succeeds; the archive read back with `PropertyListSerialization`: the sorted
  keys of the object's dictionary in `$objects`, and for each the type (`Data`, `String`,
  number) and, for `Data`, its bytes; the class name entry (`$classname`, `$classes`).
- C3. Unarchiving that archive with `unarchivedObject(ofClass: NSUUID.self, from:)`: the result's
  bytes and `isMember(of: NSUUID.self)`.
- C4. Archiving the `UUID` value itself as the root object (bridged): whether it succeeds and
  whether the archive equals C2's.
- C5. `JSONEncoder` of `[u]` for a fixed `u`: the text (upper case, quoted string). Of a struct
  holding a `UUID` property.
- C6. `JSONDecoder` of `["e621e1f8-c36c-495a-93fc-0c247a3e6e5f"]` (lower case): the bytes or the
  error.
- C7. `JSONDecoder` of `["not a uuid"]`: the case of `DecodingError`, the coding path as an
  array of strings, and the text of `debugDescription` (one datum; recorded whole), and whether
  `underlyingError` is nil.
- C8. `JSONDecoder` of `[1]`: the case of `DecodingError` (type mismatch expected) and its path.
- C9. `PropertyListEncoder` (XML) of `[u]`: whether the UUID is a `<string>` and its text.

### X: the bridge

- X1. `u as NSUUID` then `as UUID`: bytes equal to `u`.
- X2. An `Any` holding an `NSUUID`: `as? UUID` succeeds or not; an `Any` holding a `UUID`:
  `as? NSUUID` succeeds or not; an `Any` holding an `NSString`: `as? UUID` fails or not.
- X3. `AnyHashable(NSUUID(…)) == AnyHashable(UUID(…))` for equal bytes; the count of a
  `Set<AnyHashable>` holding both; `(AnyHashable(obj).base is UUID)`.
- X4. Whether bridging the same `UUID` twice gives the same object (`===`).
- X5. A program's own subclass of `NSUUID` (no overrides) made with `init(uuidString:)` and
  converted to `UUID`: the bytes, and whether `init(uuidString:)` of the subclass gives an object
  of the subclass (`isMember(of:)`).
- X6. An `NSArray` of two `NSUUID`s cast to `[UUID]`: count and bytes.

## Not probed

- `random(using:)` at run time: the oracle (iOS 26.2) lacks it. Settled by a run on iOS 26.4 or
  later with a deterministic generator (for example one that returns a fixed sequence of
  `UInt64`), recording the bytes; until then only K4 and the OSS statement above describe it.
- Constant time of `compare(_:)` and `<`: not observable by a probe.
- The unconditional conversion of a nil `NSUUID` to `UUID` (OSS-bridge force-unwraps it): public
  code reaches it only through a cast of `nil`, which the Swift runtime handles before the
  bridge; settled, if at all, by `(nil as NSUUID?) as! UUID`, which may end the process.
- Decoding a keyed archive whose UUID bytes have another length than 16: needs a crafted
  archive with the keys C2 reveals; inputs: lengths 0, 15, 17.

## Declarations

- `UUID` and its conformances are those of the vendored swift-foundation (`FoundationEssentials`);
  `api-docs` lists them under this area with the documentation's URLs.
- `Sources/Foundation/UUID/NSUUID.swift` declares `NSUUID` (Objective-C name `NSUUID`) with the
  documented members; `Sources/Foundation/UUID/UUIDBridging.swift` declares
  `UUID: ReferenceConvertible` with the four bridging requirements. Every body is
  `nashiUnimplemented("<Type.member>")` until implemented. The overrides of `isEqual(_:)`,
  `hash` and `description` are NSObject's members, which D-ns tells to use for comparing.

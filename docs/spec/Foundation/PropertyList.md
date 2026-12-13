<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/PropertyList

Spec memo for the class `PropertyListSerialization` (writing a property list to data and to a
stream, reading one from data and from a stream, the validity check, the two obsolete methods),
its nested types `PropertyListFormat`, `MutabilityOptions`, `ReadOptions` and `WriteOptions`,
the seven global error-code constants its page lists, and the three serialized formats as far as
these members read and write them: XML, binary, and the old ASCII format that is only read
(PROMPT.md §7.6 step 2).

Every statement under "Documented behavior" is an own-words summary of the cited page; nothing is
quoted. "What Apple's open source says" summarizes Apple's official open-source CoreFoundation
and Foundation; it is the code of the toolchain's Foundation on Linux and is no statement about
the simulator. "Unspecified" marks what the pages do not say; each item states the inputs that
make the open answers differ and the value that tells them apart (`nashi-probe-author.md` R59). The
oracle's goldens of the public probes were recorded in commit c0e84b787, those of W10's two later
probes in 969b38249 and e8c400a3c, those of R10's probes on 2026-12-12 and the supporting
compile probes and S16–S19 in 2d06dc5c9 and 2e22cb05c. The 15 direct stream probes
were answered in c193122e0. The four additional compile probes and three direct stream
probes for property keys and available space were answered in 8dc153b77. The S18 negative
fraction probe was answered in 321bc87e1. The S6 binary failure and five more direct
stream probes were answered in fb8b23719, N16–N18 in e1303f6e7, N22 in cd637fadd, N24 in f3dc2859d, N25 in 8474fb242, and N26 in 6abc9d6e7.
All these goldens are under
`conformance/goldens/Foundation/PropertyList/`. A statement of this memo is an oracle answer
only where it names the golden it rests on, and every other item stays a question that those
goldens answer probe by probe (`nashi-spec-author.md` R70). Where a page or the open source and a
golden disagree, the golden decides (PROMPT.md §3), and the statement is then marked so.

The baseline was measured with the toolchain module. The listing item adds the area to
`conformance/TARGET_AREAS.txt` for the Nashi build (ADR-0055). The results recorded below for
the toolchain describe that earlier baseline.

The pages say what a property list is, name the three formats and say that the old ASCII one is
only read, say that the write option is unused, that the read options are the mutability options
and what the two of them make mutable, that the stream members need an open stream, that the
stream writer answers the count of bytes and 0 for a failure, and give one line for each of the
seven error codes. The archived guide adds that a root need not be a container, that dictionary
keys must be strings, which XML element stands for which kind, that data is base-64 text, and the
syntax of the old ASCII format. No page gives the bytes of the XML output (prologue, indentation,
key order, escaping, the text of numbers and dates, the line length of data), anything of the
binary layout, which inputs the three parsers accept beyond well-formed ones, how the format of
an input is detected, the domain, code and text of any error, which error a member that is not a
property-list type gives, what an unknown option bit or the format `openStep` does to a write,
what the stream members do with a stream that is not open, or the raw value of any constant.

## Sources

Fetched 2026-12-07, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the archived guide as the HTML pages named;
the open source as the raw files of the repository named. `S/` stands for
`https://developer.apple.com/documentation/foundation/propertylistserialization/`, `F/` for
`https://developer.apple.com/documentation/foundation/`, `G/` for
`https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/PropertyLists/`,
`C/` for `https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/`.

| Tag | Source |
|---|---|
| [PLS] | https://developer.apple.com/documentation/foundation/propertylistserialization |
| [write] | S/data(frompropertylist:format:options:) |
| [wstream] | S/writepropertylist(_:to:format:options:error:) |
| [read] | S/propertylist(from:options:format:) |
| [rstream] | S/propertylist(with:options:format:) |
| [valid] | S/propertylist(_:isvalidfor:) |
| [oldw] | S/datafrompropertylist(_:format:errordescription:) |
| [oldr] | S/propertylistfromdata(_:mutabilityoption:format:errordescription:) |
| [PF] | S/propertylistformat and below it `openstep`, `xml`, `binary`, `init(rawvalue:)` |
| [MO] | S/mutabilityoptions and below it `mutablecontainers`, `mutablecontainersandleaves`, `init(rawvalue:)` |
| [RO] | S/readoptions |
| [WO] | S/writeoptions |
| [EC] | F/nspropertylistreadcorrupterror-swift.var, F/nspropertylistreadunknownversionerror-swift.var, F/nspropertylistreadstreamerror-swift.var, F/nspropertylistwritestreamerror-swift.var, F/nspropertylistwriteinvaliderror-swift.var, F/nspropertylisterrorminimum-swift.var, F/nspropertylisterrormaximum-swift.var |
| [G-A] | G/AboutPropertyLists/AboutPropertyLists.html (what a property list is, the table of kinds, the three representations) |
| [G-X] | G/UnderstandXMLPlist/UnderstandXMLPlist.html (the structure of an XML property list, one example) |
| [G-S] | G/SerializePlist/SerializePlist.html (serializing with the class, the mutability option) |
| [G-O] | G/OldStylePlists/OldStylePLists.html (the syntax of the old ASCII format) |
| [O-S] | C/Foundation/PropertyListSerialization.swift (the class as the toolchain declares it) |
| [O-P] | C/CoreFoundation/CFPropertyList.c (validity check, XML writer, entry points of reading and writing) |
| [O-B] | C/CoreFoundation/CFBinaryPList.c (the comment that lays out the binary format, and the header check) |
| [O-H] | C/CoreFoundation/include/CFPropertyList.h (the numbers of the constants) |

The page of `RawRepresentable.rawValue`
(https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue-swift.property) was
read for the earlier areas that list a `rawValue` requirement; the two entries here point at it
in the same way.

## Scope

- In: the 48 original entries for `Foundation/PropertyList` in `api-docs/Foundation.json`:
  - the class and the six conformances [PLS] lists (`CVarArg`, `CustomDebugStringConvertible`,
    `CustomStringConvertible`, `Equatable`, `Hashable`, `NSObjectProtocol`);
  - the seven type methods: `data(fromPropertyList:format:options:)`,
    `writePropertyList(_:to:format:options:error:)`, `propertyList(from:options:format:)`,
    `propertyList(with:options:format:)`, `propertyList(_:isValidFor:)`, and the deprecated
    `dataFromPropertyList(_:format:errorDescription:)` and
    `propertyListFromData(_:mutabilityOption:format:errorDescription:)`;
  - the type aliases `WriteOptions` and `ReadOptions`;
  - `MutabilityOptions` with its eight conformances, `mutableContainers`,
    `mutableContainersAndLeaves`, `init(rawValue:)` and `rawValue`;
  - `PropertyListFormat` with its six conformances, the cases `openStep`, `xml`, `binary`,
    `init(rawValue:)` and `rawValue`;
  - the seven global constants `NSPropertyListReadCorruptError`,
    `NSPropertyListReadUnknownVersionError`, `NSPropertyListReadStreamError`,
    `NSPropertyListWriteStreamError`, `NSPropertyListWriteInvalidError`,
    `NSPropertyListErrorMinimum`, `NSPropertyListErrorMaximum`.
- Out: an initializer of the class. [PLS] lists none and every member is a type method; no
  entry is made and no probe makes an instance.
- Out: `Copyable` and `Escapable`, which the compiler derives; nothing is declared for them.
- The listing item adds 35 supporting declarations under the same area, each with its own
  compile probe named in `compileProbe` of its `api-docs` entry (`compile_type_Stream`,
  `compile_Stream_Status_notOpen`, `compile_OutputStream_init_toBuffer_capacity`,
  `compile_NSDecimalNumber_init_string`, and so on). Availability is recorded for the stream
  classes and their members, `NSDecimalNumber` members and `NSObject.classForKeyedArchiver`
  (2.0, as the standard row of this module). `NSErrorPointer` and `CocoaError.errorCode`
  have no availability recorded: their pages were not read for it in this item.
- `compile_NSErrorPointer` accepts both `nil` and the address of a variable of type
  `NSError?` as an `NSErrorPointer`.
- `compile_Stream_PropertyKey` constructs a key with `init(rawValue: "x")` and assigns
  it to a nonoptional `Stream.PropertyKey`. The simulator accepts this call.
  `compile_Stream_PropertyKey_init_rawValue` and `compile_Stream_PropertyKey_rawValue`
  exercise the initializer and read the result's raw value as a `String`.
  `compile_Stream_PropertyKey_conforms_rawrepresentable` requires `RawRepresentable`
  with `RawValue == String`. The separate
  `compile_Stream_PropertyKey_dataWrittenToMemoryStreamKey` confirms the static key's type.
  `t_memory_key_raw_and_rebuilt` passes that key's raw value to the initializer and
  uses the result directly as a property key.
- `compile_OutputStream_hasSpaceAvailable` accepts `\.hasSpaceAvailable` as a
  `KeyPath<OutputStream, Bool>`. See “Direct stream calls” for the observed values.
- For `Stream.property(forKey:)`, the oracle rejected the
  inventory's `AnyObject?` return type (commit 19c81d7dd) and accepted
  `Any?` in `compile_Stream_property_forKey`. The target follows the latter signature.
- Out: the members of `CocoaError` and `CocoaError.Code` that name the same codes belong
  to `Foundation/NSError`. The probes compare error codes with the global constants of [EC].
- Out: `PropertyListEncoder` and `PropertyListDecoder` (their own areas; the encoder's memo is
  `docs/spec/Foundation/PropertyListEncoder.md`), the property-list files of `NSArray` and
  `NSDictionary` (`write(to:)`, `init(contentsOf:)`; their areas), `NSKeyedArchiver`
  (`Foundation/NSCoding`), and the Core Foundation functions of the same purpose, which need
  another module.
- Out: stream behavior beyond the property-list calls and the observations in S1–S15,
  S17 and the direct stream calls in T.
- Deprecated: the two obsolete methods, since iOS 8.0 (their entries carry `deprecatedAt`).

## Documented behavior

The class and what a property list is [PLS] [G-A]
- D1. `PropertyListSerialization` is a class, a subclass of `NSObject`, available from iOS 2.0,
  whose type methods convert a property list to and from serialized forms.
- D2. A property-list object is a string, a number, a Boolean, a date, binary data, an array or
  a dictionary [G-A]. [PLS] words it more narrowly: an array or dictionary holding only
  `NSData`, `NSString`, `NSArray`, `NSDictionary`, `NSDate` and `NSNumber` objects. [G-A] says a
  root is nearly always an array or a dictionary but may be a single string, number or date.
  The two pages disagree on a root that is no container (W6, V1).
- D3. Everything a container holds must itself be a property-list object, at every depth;
  a hierarchy with any other object cannot be saved by the property-list methods. A dictionary
  whose keys are not strings is not a property-list object, though the dictionary classes
  allow such keys [G-A].
- D4. Integers and floating-point numbers are distinct kinds with distinct XML elements, and a
  Boolean is a third, although all three are `NSNumber` objects in memory [G-A].

The formats [PF] [G-A] [G-X] [G-S] [G-O]
- D5. `PropertyListFormat` is an enumeration with three cases: `xml`, `binary`, and `openStep`,
  the ASCII format inherited from OpenStep. Its raw type is `UInt` (`init?(rawValue: UInt)`).
  It conforms to `Equatable`, `Hashable`, `RawRepresentable`, `Sendable`, `BitwiseCopyable`.
- D6. `openStep` cannot be written; it serves only to read old property lists [PF] [G-A] [G-S]
  [G-O].
- D7. XML [G-X] [G-A]: a document starts with the usual XML header lines and holds exactly one
  root object inside a `plist` element. The elements are `array`, `dict`, `string`, `data`,
  `date`, `integer`, `real`, and the empty elements `true` and `false`. In a `dict` each entry is
  a `key` element followed by the element of its value. The bytes of a `data` element are
  base-64 text. [G-X] warns that the elements may change between releases.
- D8. Binary [G-A] [G-S]: a more compact form of the same content, faster to read and write.
  Serialization takes care of byte order, so a binary property list written on a machine of one
  byte order is read correctly on another. No page describes its layout.
- D9. Old ASCII [G-O]: it has four kinds only, string, data, array and dictionary; a number
  is read as a string. A string stands between double quotation marks, which may be left out
  when it is made of alphanumeric characters only and has no white space. Data stands between
  angle brackets as hexadecimal digits, spaces ignored. An array stands between parentheses with
  commas between the elements. A dictionary stands between braces, each entry written as key,
  equals sign, value, and ended by a semicolon. Containers nest. Strings are ASCII, and [G-O]
  says some byte sequences stand for Unicode characters without giving the notation.

Writing [write] [wstream] [WO] [G-S]
- D10. `data(fromPropertyList:format:options:)` takes a property-list object, a format and
  options, and returns the property list as `Data` in that format; it throws on failure.
  The options parameter is unused and the caller is told to pass none. `WriteOptions` is an
  alias of `Int`; [WO] has no description.
- D11. `writePropertyList(_:to:format:options:error:)` writes the property list to an
  `OutputStream` that the caller has opened and that is ready to take the data. It returns the
  number of bytes written, and 0 when an error occurred; it may then store an `NSError` through
  the pointer. The options are unused and to be 0. It is not imported as a throwing method: the
  declaration keeps the `NSErrorPointer` parameter and the `Int` result.
- D12. [G-S]: the only valid formats for writing are `xml` and `binary`.

Reading [read] [rstream] [RO] [MO] [G-S]
- D13. `propertyList(from:options:format:)` takes data that holds a serialized property list
  and returns the property-list object; it throws on failure, among them data in no supported
  format. `options` defaults to the empty set. Through `format`, when the pointer is not `nil`,
  it reports the format the input was stored in.
- D14. `propertyList(with:options:format:)` does the same from an `InputStream`, which should
  be open and configured for reading.
- D15. `ReadOptions` is an alias of `MutabilityOptions`, and those are the only read options.
  `MutabilityOptions` is an option set with raw type `UInt`: `mutableContainers` makes the
  containers of the result mutable and leaves its leaves immutable;
  `mutableContainersAndLeaves` makes both mutable. With neither, everything is immutable [G-S].
- D16. [G-S]: the format reported is one of the three constants.

Validating [valid]
- D17. `propertyList(_:isValidFor:)` answers whether the object is a valid property list for the
  given format.

The obsolete methods [oldw] [oldr] [G-S]
- D18. `dataFromPropertyList(_:format:errorDescription:)` returns the data, or `nil`; through
  the string pointer it leaves `nil` on success and a description of the failure otherwise.
  Deprecated since iOS 8.0 in favour of D10.
- D19. `propertyListFromData(_:mutabilityOption:format:errorDescription:)` returns the object,
  or `nil` when the data is in no supported format; the format pointer may be `nil`; the string
  pointer as in D18. The option parameter defaults to the empty set. Deprecated since iOS 8.0
  in favour of D13 (the abstract of [oldr] names the writer instead; its deprecation note names
  the reader).
- D20. [G-O]: the obsolete reader reads the old ASCII format too.

Error codes [EC]
- D21. Seven global `Int` constants: parsing failed (`NSPropertyListReadCorruptError`); the
  version number of the property list cannot be determined
  (`NSPropertyListReadUnknownVersionError`); reading failed (`NSPropertyListReadStreamError`);
  writing failed (`NSPropertyListWriteStreamError`); writing failed because an object is no
  property-list object or the type asked for is invalid (`NSPropertyListWriteInvalidError`, from
  iOS 8.0, the others from iOS 4.0); and the first and the last code of the range kept for
  property-list errors (`NSPropertyListErrorMinimum`, `NSPropertyListErrorMaximum`).
  No page says which member gives which code for which input, or the domain.

## What Apple's open source says

Facts of the open-source CoreFoundation and Foundation ([O-S], [O-P], [O-B], [O-H]), in own
words. They are what the Linux results of the probes are expected to show; whether the simulator
does the same is what the items of "Unspecified" named with each fact ask.

- A1. The toolchain's class [O-S] declares `propertyList(_:isValidFor:)`,
  `data(fromPropertyList:format:options:)`, `propertyList(from:options:format:)` and
  `propertyList(with:options:format:)` only. It has no `writePropertyList(_:to:...)` and
  neither obsolete method, `PropertyListFormat` is there an alias of
  `PropertyListDecoder.PropertyListFormat`, and the two options are `static let`. The compile
  probes of the three missing methods cannot build on Linux.
- A2. Numbers [O-H] [O-S]: the formats are 1 (`openStep`), 100 (`xml`), 200 (`binary`); the
  options are 1 and 2, so neither contains the other; read corrupt is 3840, unknown version
  3841, read stream 3842, write stream 3851. (T1, T3, T5)
- A3. Validity [O-P]: a string and data are valid for every format; a number, a Boolean and a
  date are valid for every format but `openStep`; an array is valid when each element is; a
  dictionary when each key is a string and each value is valid; a container reached again from
  inside itself is invalid; an object of any other kind is invalid. For the formats other than
  binary there is also a bound on how often one container may be shared. (V1 to V7)
- A4. The XML writer [O-P]: an XML declaration naming version 1.0 and UTF-8, a DOCTYPE line
  with a public identifier and an http URL of a DTD, a `plist` start tag with the attribute
  `version="1.0"`, the root, the `plist` end tag; every line ends with a line feed, the last
  one too. Each element starts on its own line, indented by one tab per level of nesting, the
  root at none. An empty array or dictionary is one self-closed tag. Dictionary keys are sorted
  with the plain string comparison before they are written; a key and its value stand at the
  same indentation. In a string and a key only the less-than sign, the greater-than sign and
  the ampersand are replaced, by their named entities. Data is base-64 with padding, on lines
  of its own between the start and the end tag, indented like the element, a line being ended
  once it holds 76 characters less 8 for each level of indentation (at most 8 levels counted).
  A date is written in UTC as year, month, day, `T`, hours, minutes, seconds, `Z`, with fixed
  widths and no fraction, the seconds being cut, not rounded. A number of a floating-point type
  is a `real`, any other an `integer`; a Boolean is `<true/>` or `<false/>`. (X1 to X12)
- A5. The binary layout [O-B]: eight bytes of header, the six letters `bplist` and two
  version characters, written as `00`; an object table; an offset table of big-endian integers
  that give the byte offset of each object; and a trailer that gives the byte size of an
  offset, the byte size of an object reference, the number of objects, the index of the root
  object, and the offset of the offset table. Each object starts with a marker byte whose high
  four bits give the kind and whose low four bits a size or count, the value 15 there meaning
  that an integer object with the count follows: `0000 1000` false, `0000 1001` true,
  `0000 1111` a fill byte; `0001` an integer of 2^n big-endian bytes; `0010` a real of 2^n
  bytes; `0011 0011` a date as an 8-byte float; `0100` data; `0101` a string of ASCII bytes;
  `0110` a string of big-endian 16-bit units; `1000` a UID; `1010` an array of object
  references; `1101` a dictionary as its key references followed by its value references. A
  null object, URLs, a UUID, a UTF-8 string, an ordered set and a set have markers that the
  comment gives to later versions only. The reader takes a file whose first seven bytes are
  `bplist0`, whatever the eighth is. (B1 to B9, Q1 to Q9)
- A6. Writing [O-P]: an object that fails the check of A3 gives an error in the Cocoa domain
  with the write-stream code (3851), not a code of its own; the format `openStep` makes the
  function answer nothing and set no error, which the Swift method of [O-S] cannot turn into a
  thrown error. (W2, W3)
- A7. Reading [O-P]: data of length zero gives the read-corrupt code. The binary parser is
  tried first; when it does not take the input, the text parser decides between XML and the old
  ASCII format, and the format reported follows the parser that succeeded. The text parser
  reads a declared encoding and refuses one it does not know. (R1 to R6)
- A8. Reading from a stream [O-P]: the whole stream is read to its end first; a stream that
  fails gives the read-stream code with the stream's error as the underlying one; fewer than six
  bytes give the read-corrupt code even when they would parse as data. (S9 to S13)
- A9. The old ASCII format and the XML parser [O-P] have one error code for every malformed
  input, read corrupt, and a debug description that differs by the kind of fault and often names
  a line number.

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- **Record Swift values only**: `Bool`, `Int`, `String`, `Double`, and arrays and string-keyed
  dictionaries of them; never an `NSNumber`, an `NSString`, `Data`, or a value of type `Any`.
  Output bytes are recorded as a `String`: XML output decoded as UTF-8 (and a `Bool` that the
  decoding succeeded), binary output as lower-case hexadecimal digits. A double that may be
  NaN or infinite is recorded through `isNaN`, `isInfinite` and `sign`, a signed zero through
  `sign`.
- **Inputs are spelled as bytes in the probe**: XML and old ASCII inputs as string literals
  turned into `Data` with UTF-8 (or the encoding the item names), binary inputs as arrays of
  `UInt8` literals, or as the writer's own output with stated bytes replaced when an item says
  so. No probe reads a file of the repository.
- **A read result** is recorded by casting: `as? [String: Any]`, `as? [Any]`, `as? String`,
  `as? Data` (as hex), `as? Date` (as `timeIntervalSinceReferenceDate`), and for a number
  `as? NSNumber` with `int64Value`, `uint64Value`, `doubleValue` and `String(cString: objCType)`.
  **The kind of a number** (integer, real, Boolean), where an item asks it, is read by writing
  the object back with `data(fromPropertyList:format:.xml, options: 0)` and recording the
  element name that comes out, beside the `objCType`; a control probe does the same with an
  `NSNumber` made in memory of each kind.
- **An error** is recorded as: `Bool` that the call threw (or returned 0 or `nil`), the
  `domain` of the error as `NSError`, the `Bool`s `code == NSPropertyListReadCorruptError` and
  likewise for each of the other four codes, the `code` itself, the sorted keys of `userInfo`,
  the string under `NSDebugDescriptionErrorKey` if there is one, and `localizedDescription`.
  Nothing else of the user info is recorded.
- **Mutability** of a result is read as `docs/spec/Foundation/NSArray.md` ("Means of
  observation", "Class and mutability") establishes, with its control probes: `isKind(of:)` of
  a mutable class does not tell it on the simulator. Where the option documents the level as
  mutable (D15), a probe may also mutate it (add an element, set a key, append to a string,
  append bytes) and record the new count or value. No probe mutates a level the option does
  not document as mutable: on an immutable object that ends the process (N1).
- **Streams**: an output stream is `OutputStream(toMemory:)` or `OutputStream(toBuffer:capacity:)`
  over a buffer the probe owns to the end; what was written is read with
  `property(forKey: .dataWrittenToMemoryStreamKey)` or from the buffer. S6 also uses an
  output subclass that fails writes. Inputs use `InputStream(data:)` or
  `InputStream(fileAtPath:)`. `streamStatus.rawValue` is recorded where an item asks for the state.
- **Identity** is asked with `===` only of arrays and dictionaries, both alive at that point.
- **"May end the process"** marks a call that an item suspects of ending the process; it is
  alone in a public probe and never in the holdout (`nashi-probe-author.md` R64).
- **Cost**: the inputs of the nesting-depth items (P14, B9, V7) are built by loops with the
  stated bound; any script that builds larger ones runs through `harness/limited`.

## Unspecified: confirm with a probe

### T. Types and constants

- T1. `t1_format_raw_values` records the whole domain of named formats. The values of
  `openStep`, `xml` and `binary` are 1, 100 and 200 respectively, agreeing with A2.
- T2. `PropertyListFormat(rawValue:)` returns a non-nil value with the original raw
  number for 0, 1, 2, 99, 100, 101, 200, 201 and `UInt.max` (the nine
  `t2_init_rawValue_*` probes). Only 1, 100 and 200 compare equal to a named format,
  each to the one in T1.
- T3. `t3_option_raw_values` gives 1 for `mutableContainers`, 2 for
  `mutableContainersAndLeaves` and 0 for the empty set. Neither option contains the
  other (`t3_leaves_contains_containers`). Their union is 3 and intersection is 0
  (`t3_union`).
- T4. `MutabilityOptions(rawValue:)` keeps the raw bits in `t4_rawValue_4`,
  `t4_rawValue_8` and `t4_rawValue_max`. Neither 4 nor 8 contains either option.
  `UInt.max` contains both.
- T5. `t5_code_values` records 3840 for corrupt input, 3841 for unknown version, 3842
  for read stream, 3851 for write stream and 3852 for invalid output. All five are in
  range (`t5_codes_in_range`). `t5_range_bounds` completes the seven constants of D21
  with minimum 3840 and maximum 4095.
- T6. All six class conformances listed under Scope compile on the simulator (the six
  `compile_conforms_*` probes). These probes check the instance type through its metatype.

### V. `propertyList(_:isValidFor:)`

Each item is asked for each of the three formats unless it says otherwise; the answer recorded
is the `Bool`.

- V1. A root that is no container: a `String`, `Data`, an `Int`, a `Double`, `true`, a `Date`.
  D2's two pages disagree on whether such a root is a property list at all; D9 gives the old
  format only strings and data. Open per kind and format: `true` or `false`.
- V2. An empty array, an empty dictionary, an array of the six leaf kinds, a string-keyed
  dictionary of the six, and a three-level nesting of both. For `openStep`: `false` as soon as
  a number, Boolean or date is inside (A3), or `true`.
- V3. A root that is no property-list object: `NSNull()`, a `URL`, an `NSURL`, a `UUID`, an
  `NSSet`, an instance of the probe's own `NSObject` subclass, an instance of a Swift struct,
  `Optional<Int>.none as Any`. Documented as invalid by D2 for the Foundation classes; the Swift
  struct and the optional reach the method through bridging, which no page covers: `false`, or
  the process ends (May end the process: the struct and the optional each alone in a probe).
- V4. The same objects as V3's `NSNull()` and `NSURL` as an array element at depth 1, as a
  dictionary value at depth 1, and at depth 3 under valid siblings before and after it. D3 says
  invalid at every depth; open is only whether a check stops at depth 1.
- V5. A dictionary whose keys are not strings: an `NSDictionary` with an `NSNumber` key, one
  with a `Data` key, one with one string key and one number key; a Swift `[Int: String]`.
  D3 says no property list. Open: `false`, or `true` for the binary format alone (a key is an
  object reference there, A5).
- V6. A container inside itself: an `NSMutableArray` that was added to itself; an
  `NSMutableDictionary` that holds an array that holds the dictionary. `false`, or the call never
  returns or ends the process. May end the process; each alone in a probe.
- V7. One container held twice by another (no cycle): an array `c` of three strings, `b` of
  three times `c`, `a` of three times `b`; and the same built 12 levels deep. `true` for every
  format, or `false` for the formats other than binary beyond some amount of sharing (A3 has
  such a bound, with no number in the sources read).
- V8. Numbers at the edges: `NSNumber` of `UInt64.max`, of a `Float`, `Double.nan`,
  `Double.infinity`, an `NSDecimalNumber`. `true` or `false`.
- V9. The method does not change its argument: a mutable array checked for each format has the
  same count and elements afterwards.

### W. Writing, both formats

Each item is asked for `xml` and for `binary` with `options: 0` unless it says otherwise.

- W1. The options (D10 says unused): the output for the options 1, 2, -1 and `Int.max`
  compared with the output for 0 on the same input: equal bytes, other bytes, or a throw.
- W2. The format `openStep` with an input that is valid for it (an array of two strings) and
  with one that is not (an array with a number). D6 says it cannot be written; open: a throw
  (which domain and code, write-invalid or write-stream), data in another format (told apart by
  its first bytes and by reading it back), `Data` of length 0, or the end of the process (A6
  expects that of the toolchain). May end the process; each alone in a probe.
- W3. A root that is no property-list object (`NSNull()`, an `NSURL`, the probe's own
  `NSObject` subclass): the error. Open: the domain; whether the code is
  `NSPropertyListWriteInvalidError`, as D21's wording suggests, or
  `NSPropertyListWriteStreamError`, as A6 has it; the keys of the user info; the debug
  description and whether it names the class of the object.
- W4. The same object as a member: an array element at depth 1, a dictionary value at depth 1,
  an element at depth 3 after valid siblings. The same record as W3, and whether the
  description differs from W3's (it would if it gave a path or a depth).
- W5. A dictionary with a key that is not a string (`NSNumber` 1; `Data`): a throw as W3, or
  output with the key converted (told by reading back: a string key `"1"`, or a number key).
- W6. A root that is no container: a string, an integer, a real, `true`, a date, data. Success
  or throw (D2's pages disagree), and on success what reading it back gives and with which
  kind.
- W7. A container inside itself (V6's array). A throw as W3, no return, or the end of the
  process. May end the process; alone in a probe per format.
- W8. Repetition: the same dictionary of five keys written twice gives equal bytes; two
  dictionaries with the same entries inserted in opposite orders give equal bytes (for XML A4
  says so; for binary the order of entries is open and this item records only the equality).
- W9. Which kind a Swift value is written as (read from the XML element, and for binary from
  the marker byte of B3): `Int` 1, `Double` 1.0 (a real, or an integer because its value is
  whole), `Double` 1.5, `true`, `NSNumber(value: true)`, `NSNumber(value: 1)`, `Float` 1.5,
  `Int8` 1, `UInt64.max`, `NSDecimalNumber` 1.5, `NSNumber(value: Int8(1))` (whose `objCType`
  is the same as a Boolean's: `integer` or `true`).
  `w9_kind_nsnumber_true` records `<true/>` and binary marker `09`.
  `w9_kind_nsnumber_int8_1` records `<integer>1</integer>` and marker `10` followed by `01`.
- W10. Subclass-free inputs of both mutabilities: an `NSMutableDictionary` holding an
  `NSMutableArray`, an `NSMutableString` and `NSMutableData`, against the immutable Swift
  equivalents. For XML the two outputs are compared byte for byte; golden
  `w10_mutable_inputs_xml` records both writes succeeding and the bytes equal. For binary the
  byte comparison is not asked: the former probe `w10_mutable_inputs_binary`, which recorded success and
  byte equality, gave answers that differed between the oracle's three runs and was quarantined
  (`conformance/quarantine.txt`, "3 runs did not agree"). What varied is not known beyond that
  the record set was not the same in each run; the memo draws no conclusion about the order of
  binary entries from it. That probe is discarded with `tools/conform --discard`, never
  repaired in place (ADR-0075), and the binary case is asked as a different record under a new
  name, `w10_mutable_inputs_binary_read_back`: both writes succeed or not, the two lengths are
  equal or not, and each output read back with `propertyList(from:options: [], format: nil)`
  gives a dictionary whose sorted keys, array, string and data bytes are recorded and whose two
  readings are equal or not. The answers it told apart were readings equal with lengths equal,
  readings equal with lengths differing, and readings unequal. Oracle answer (golden
  `w10_mutable_inputs_binary_read_back`, commit 969b38249): both writes succeed, the two lengths
  are equal, the two readings are equal, and the reading is the keys `a`, `s`, `x` with the
  array `["x", "y"]`, the string `text` and the data bytes `[1, 2]`. That golden records one
  answer; whether it is stable across runs is shown only by its staying out of quarantine.
  The byte comparison for binary is asked on an input without dictionary keys, so no key order
  is involved: public `w10_mutable_array_root_binary_bytes` records both writes succeeding and the
  bytes of a mutable array of three mutable strings equal or not to those of the immutable
  equivalent; the holdout probe of the same behavior uses other strings. Oracle answer (golden
  `w10_mutable_array_root_binary_bytes`, commit e8c400a3c): both writes succeed and the bytes
  are equal.

### X. The bytes of XML output

The output of `data(fromPropertyList:format: .xml, options: 0)` as a string. The pages give the
element names (D7) and one example whose DOCTYPE differs from A4's; nothing else.

- X1. The prologue and the ending for the root `[]` and for the root `"a"`: the XML
  declaration (which version and encoding are named, which quotation marks), the DOCTYPE
  (a system identifier with a file URL as in [G-X]'s example, or a public identifier and an
  http URL as in A4), the attribute of the `plist` tag, and whether the output ends with a line
  feed after the end tag. The whole output is recorded.
- X2. Indentation of `["k": [["n": 1]]]`: tabs or spaces, how many per level, whether the root
  is indented, whether a key and its value share a line or an indentation.
- X3. The order of dictionary entries for the keys `b`, `a`, `B`, `10`, `9`, `ä`, `a b`, and
  the empty string, inserted in that order: code-unit order (`""`, `10`, `9`, `B`, `a`, `a b`,
  `b`, `ä`), a case-insensitive or numeric or localized order, or insertion order; each gives
  another sequence.
- X4. Empty values: an empty array and an empty dictionary (a self-closed tag, or a start and an
  end tag, on one line or two), an empty string, empty data, as a root and as a dictionary
  value.
- X5. Characters in a string value, one probe per group: `<`, `>`, `&` (A4: named entities);
  the two quotation marks (entities or raw); tab, line feed, carriage return (raw, or a
  character reference); `é` and U+1F600 (UTF-8 bytes, or character references); leading and
  trailing spaces (kept); the sequence `]]>`.
- X6. Characters XML 1.0 does not allow, in a string value: U+0000, U+0001, U+000B, U+FFFE,
  and an `NSString` holding one unpaired high surrogate. Open: a throw (the record of W3), the
  character written raw, a character reference, or the character dropped; told by the output
  and by what reading the output back gives (P8 asks the reader the same).
- X7. The same characters as X5 and X6's U+0001 in a dictionary key.
- X8. Integers: 0, -1, `Int64.max`, `Int64.min`, `UInt64.max` as `NSNumber`, `Int8.min`,
  `UInt8.max`: the digits, and whether `UInt64.max` comes out unsigned, as -1, or throws.
- X9. Reals: 0.0, -0.0, 1.0, -1.5, 0.1, 100.0, 1e15, 1e16, 1e17, 1e21, 1e-4, 1e-5, 1e-7,
  `Double.pi`, `Double.greatestFiniteMagnitude`, `Double.leastNonzeroMagnitude`,
  `Double.leastNormalMagnitude`, 123456789.123456789, and `Float` 0.1 and `Float` 16777216.
  Open per value: fixed or exponent notation and where it switches, how many significant
  digits (17, 16, or the shortest that reads back), whether a whole value keeps a fraction
  part, the sign of zero, and whether a `Float` shows its own digits or those of the widened
  double. **No rule in the sources generates these texts; every input above is recorded, and
  an implementation is held only to the recorded points and the rule they show**
  (`nashi-implementer.md` R68).
- X10. Non-finite reals: `Double.nan`, `+infinity`, `-infinity`, `-Double.nan`: the text of each
  (three or four points recorded whole, `nashi-probe-author.md` R68), or a throw.
- X11. Dates, `Date(timeIntervalSinceReferenceDate:)` of 0, 0.5, 0.999, 59.999, -0.5 (cut
  toward zero gives the reference instant, a floor gives the second before), -1, 86399,
  252423993600 (the start of year 10000), -63113904000 and -63145526400 (the starts of year 1
  and of year 0 when the Gregorian calendar is carried backwards), -1e11 (a negative year),
  `Date.distantPast`, `Date.distantFuture`: the text, and so the rounding, the width of the
  year, the calendar used before 1582, and whether a fraction is ever written.
- X12. Data of 0, 1, 2, 3, 57, 58 and 200 bytes (each byte its index modulo 256) as the root,
  as a dictionary value at depth 1, and the 200 bytes at depths 3 and 10: where the lines
  break (after how many characters, and whether that depends on the depth, A4), the
  indentation of the lines, the padding, and whether short data shares the line of its tags.
- X13. The output is UTF-8 without a byte order mark for a string with `é` (the first three
  bytes and the decoding are recorded), and every line ending is a single line feed.

### B. The bytes of binary output

The output of `data(fromPropertyList:format: .binary, options: 0)` as hexadecimal digits. No
page gives any of it; A5 is the open source's layout. Each probe records the whole output of an
input small enough that one answer fixes it; inputs with more than one dictionary key are
recorded only through reading back (B8).

- B1. The header and trailer for the root `[]`: the first eight bytes (`bplist00`, or another
  version), the length, the last 32 bytes.
- B2. Roots of one leaf: `"a"`; `""`; 14, 15 and 16 letters `a` (where the count moves out of
  the marker byte); `"é"` and U+1F600 (16-bit units, or UTF-8); a string of ASCII with one
  U+0080.
- B3. Numbers as roots: the integers 0, 127, 128, 255, 256, 65535, 65536, 4294967295,
  4294967296, -1, `Int64.min`, and `UInt64.max` (1, 2, 4, 8 or 16 bytes, signed or not); the
  reals 1.5 as `Double` and as `Float` (8 or 4 bytes), NaN, `-0.0`; `true` and `false`.
- B4. A date at reference time 0 and at 0.5 (the marker and the eight bytes; the fraction kept),
  data of 0, 14, 15 and 16 bytes.
- B5. Containers: `["a"]`, `[1, 2]`, `["k": "v"]`, an array of 15 small integers (the count
  moving out of the marker), `[[], [:]]`.
- B6. Sharing of equal leaves: `["a", "a", "a"]`, `[1, 1, 1]`, `[1.5, 1.5]`, `[true, true]`,
  two equal `Data`, two equal dates, `["k": "k"]`: one object in the table or several (the
  object count of the trailer and the references tell). See N18 under “Oracle answers
  used in the listing item” for the references and payloads of floating-point and
  Swift Decimal pairs.
- B7. Sharing of containers: an array holding the same empty array twice, and holding two
  distinct but equal arrays `["a"]`: one object or two each.
- B8. Sizes of offsets and references: an array of 300 distinct short strings (more than 255
  objects, so references of two bytes) and data of 300 bytes beside one string (offsets beyond
  255): the two size bytes of the trailer and the length are recorded, not the whole output.
- B9. Nesting 1, 16, 512 and 2000 arrays deep (built by a loop, bounded): success and the
  length, or a throw. May end the process at 2000; alone in a probe.
- B10. The top object: the root's index in the trailer and whether the root is the first
  object of the table, for `["k": ["a"]]`.

### R. Reading, all formats

`propertyList(from:options:format:)` with no options unless an item says otherwise.

- R1. `Data()` of length 0: the error record (A7: read corrupt).
- R2. The format reported for a well-formed XML, binary and old ASCII input of the same
  content (`["a", "b"]`), with the pointee preset to another case each time; `format: nil`
  accepted for each.
- R3. The pointee after a failed read: preset to `.openStep`, `.xml` and `.binary` in turn,
  input the four bytes `<<<<` : unchanged, or which case ([O-S] leaves `binary` on Linux).
- R4. Inputs that are no XML and no binary, each as a root (D9 lets an unquoted word be a
  string, so some of these are old-ASCII property lists and some are nothing): `hello`,
  `hello world`, `"a b"`, `12`, a single space, a single line feed, `{`, `(`, `<`, `=`, `;`,
  the bytes `FF FE`, the byte `00`, `bplist`. Per input: the value and the format, or the
  error record.
- R5. The kinds of the values of an XML and of a binary input holding an integer 1, a real 1.0,
  a real 1.5, `true`, `false`, a date, data and a string: what each casts to (`as? Int`,
  `as? Double`, `as? Bool`, `as? String`, `as? Date`, `as? Data`), and the kind of each number
  as "Means of observation" reads it (whether a real with a whole value stays a real and a
  Boolean a Boolean through a read and a write).
- R6. Round trips: every valid input of W9, X8, X9, X10, X11 and B2 to B4 written and read back
  in the same format: equal to the original (`==` on the cast value, `isNaN` for NaN, the
  `sign` of zero), and for dates the interval read back (XML drops the fraction by A4; binary
  keeps it by A5).
- R7. Text before and after an XML document: a byte order mark, spaces and line feeds before
  the declaration; after the `plist` end tag white space, the letter `x`, a comment, a second
  complete `plist` element. Success with the first document, or the error record.
- R8. The reader returns `["é"]` and reports XML for UTF-8 without a declaration
  (`r8_utf8_no_declaration`), UTF-16 with either byte order mark
  (`r8_utf16_big_endian_bom`, `r8_utf16_little_endian_bom`) and byte `E9` declared
  as ISO-8859-1 (`r8_latin1_declared`). Declaring UTF-8 over that same byte
  (`r8_utf8_declared_latin1_byte`) gives a string conversion error and includes
  `kCFPropertyListOldStyleParsingError` in the user info. With `X-NO-SUCH-ENCODING`
  (`r8_unknown_encoding`), the user info contains only the debug description naming
  the unknown encoding. Both failures give Cocoa 3840 and leave the format at its
  preset value of `.binary`. N17 below records how the reader handles UTF-16
  without a byte order mark, including a trailing unpaired byte.
- R9. Bytes after a binary property list's trailer (one byte `00`; ten bytes), and white space
  before `bplist00`: success, or the error record (A5 puts the trailer at the end).

- R10. Declared encodings at the edge of what a name can select: a document of ASCII bytes
  holding `<string>a</string>`, declared `macintosh` or `cp10000` (two names of Mac Roman), and
  `ISO-8859-0` or `ISO-8859-17` (parts of ISO 8859 that do not exist). Reading the bytes as
  ASCII gives the string `a`; a refused name gives the error record. swift-corelibs-foundation's
  `CFPropertyList.c` and `CFStringEncodingDatabase.c` refuse all four: Mac Roman, whose value is
  0 there, with the failure to determine the encoding, and the two parts as unknown encodings.
  Answered: the simulator refuses all four as the open source does, each with code 3840 of the
  Cocoa domain and the format pointee left as preset (`.binary`). The debug description is
  "Could not determine the encoding of the XML data" for `macintosh` and `cp10000`
  (`r10_declared_macintosh`, `r10_declared_cp10000`) and "Encountered unknown encoding (<name>)",
  the name as declared, for the two parts (`r10_declared_iso8859_0`,
  `r10_declared_iso8859_17`).

- R10 (continued). The same document, one declared name to a probe, for the names that N10
  listed before this item: other names of Mac Roman (`windows-10000`, `mac_intosh`, `mac`,
  `csMacintosh`, `macroman`, `x-mac-roman`, `macos-0_2-10.2`, `x-mac-macintosh`), a name joining
  the Mac prefix to a Latin-1 name (`x-mac-iso-8859-1`), an ISO 8859 part whose number fits no
  64-bit integer (`ISO-8859-9223372036854775808`), and aliases of encodings that a name does
  select elsewhere: `ascii7` (US-ASCII), `cp819` (ISO-8859-1), `unicode-1-1-utf-8` (UTF-8),
  `latin2` (ISO-8859-2) and `UTF32LE` (UTF-32 little-endian without separators). The record of
  each is the one of R10: the string read with its kind, or the error record with the format
  pointee (preset `.binary`). The public goldens give these answers.

  - `r10_declared_ascii7`, `r10_declared_cp819`, `r10_declared_unicode_1_1_utf_8` and
    `r10_declared_latin2` return the string `a` and report XML.
  - `r10_declared_windows_10000`, `r10_declared_mac_intosh`, `r10_declared_mac`,
    `r10_declared_csmacintosh`, `r10_declared_macroman`, `r10_declared_x_mac_roman` and
    `r10_declared_macos_0_2_10_2` give the same failure to determine the encoding as
    `r10_declared_macintosh`.
  - `r10_declared_x_mac_macintosh`, `r10_declared_x_mac_iso_8859_1`,
    `r10_declared_iso8859_9223372036854775808` and `r10_declared_utf32le` give the unknown
    encoding error with the original spelling. The two failure groups report Cocoa 3840
    and leave the format at binary.

  S16, N16 and N22 extend the declaration checks to non-ASCII bytes. N16 also
  compares ASCII and non-ASCII input under the same ISO-8859-12 declaration.

### P. The XML parser

Each input is a full document with the prologue of X1 unless the item varies it; the record is
the value read (with its kind) or the error record.

- P1. The prologue in parts: no XML declaration; no DOCTYPE; neither; no `plist` element (the
  root element alone: `<array/>`, `<string>a</string>`); a `plist` tag without the `version`
  attribute, with `version="0.9"`, with `version="2.0"`; a DOCTYPE with the system identifier
  of [G-X]'s example.
- P2. The number of roots: a `plist` element holding nothing, holding white space only, holding
  two strings, holding a `key`.
- P3. `integer`: `42`, `+42`, `-42`, ` 42 ` (spaces around), `042`, `0x1F`, `0X1f`, `-0x10`,
  `1.5`, `1e3`, `abc`, `12a`, an empty element, `<integer/>`, `9223372036854775807`,
  `9223372036854775808`, `18446744073709551615`, `18446744073709551616`,
  `-9223372036854775808`, `-9223372036854775809`, `- 5`. Per input: the `int64Value` and
  `uint64Value` and the `objCType`, or the error record.
- P4. `real`: `1`, `1.5`, `-0`, `1e3`, `1E3`, `.5`, `5.`, ` 1.5 `, `1,5`, `0x1p3`, `nan`, `NaN`,
  `inf`, `+infinity`, `-infinity`, `Infinity`, `1e400`, `abc`, `1.5x`, an empty element.
- P5. Booleans: `<true/>`, `<true></true>`, `<true />`, `<true>x</true>`, `<TRUE/>`,
  `<true/>` with an attribute.
- P6. `date`: `2001-01-01T00:00:00Z`; the same without `Z`; with a fraction `.5`; with an
  offset `+01:00`; date only; a space for `T`; month 13; day 32; hour 24; second 60;
  February 30; year `0000`; year `10000`; a leading `-`; an empty element; surrounding spaces.
  Per input the interval read, or the error record.
- P7. `data`: base-64 with spaces, tabs and line feeds between the characters; without padding
  (2 and 3 characters); with padding in the middle; with the character `!`; with the URL-safe
  characters `-` and `_`; one character alone; an empty element; `<data/>`.
- P8. `string`: the five named entities; decimal and hexadecimal character references of U+0041,
  U+00E9, U+1F600, U+0000, U+D800 and U+110000; an unknown entity `&foo;`; an ampersand
  alone; a CDATA section; text, CDATA and text mixed; a comment inside the element; leading,
  trailing and inner line feeds and tabs (kept or trimmed); `<string/>`; an element nested in
  the string; a raw U+0001 byte.
- P9. `dict`: a key without a value at the end; a value without a key; two keys in a row; the
  same key twice with the values `1` and `2` (the count and which value is read); an empty
  key; a key that holds an element; text between the entries.
- P10. Elements that are no property-list element: `<foo/>` as a root and as an array element,
  `<null/>`, `<set>`, `<uid>`, and the known names in other case (`<String>`, `<DICT>`).
- P11. Between elements: comments, processing instructions, and white space in an array and in
  a dictionary; text that is not white space in an array.
- P12. Faults of form: an end tag that does not match; an element never closed; the input cut
  in the middle of a tag; an attribute on `string`, `array` and `dict`; a tag with a namespace
  prefix.
- P13. Old ASCII syntax inside a document that began as XML, and an XML element inside an old
  ASCII array (`(<string>a</string>)`): the error record, or which parser took it.
- P14. Arrays nested 10, 100, 512 and 5000 deep, built by a loop: the depth read, or the error
  record (A9's parser has a fault of that kind). May end the process at 5000; alone in a probe.

### Q. The binary parser

Inputs are the writer's output of a named value with stated bytes replaced, or bytes laid out
by A5 and spelled in the probe. The record is the value read or the error record; of the error
above all whether the code is read corrupt or unknown version (D21 has a code for an
undeterminable version and no page says when it is given).

- Q1. The version characters, in the output for `["a"]`: `00`, `01`, `0x`, `10`, `15`, `99`,
  and a header cut to `bplist`. A5 has the open source take any eighth byte after `bplist0`.
- Q2. Truncation of the output for `["a": 1]`: the header alone; all but the last byte; all but
  the trailer; the trailer alone after the header.
- Q3. A trailer that lies, one field per probe: a root index equal to the object count; an
  object count of 0; an offset size of 0 and of 9; a reference size of 0; an offset of the
  offset table beyond the end; an object offset beyond the end. Each may end the process; each
  alone in a probe.
- Q4. References that lie: an array element whose reference is the object count; an array that
  holds itself; a dictionary whose key is an integer object; a dictionary whose key is an
  array; a dictionary with the same key object twice. The value (count, kinds), or the error
  record.
- Q5. Markers: an unused kind (`0x90`, `0xE0`, `0xF0`); the null marker `0x00` as an array
  element; a fill byte as an element; a UID (`0x80` and one byte) as a root; the kinds A5 gives
  to later versions under a `00` header: a UTF-8 string (`0x71`), a set (`0xC1`), a UUID
  (`0x0E`). On success the casts of R5 that hold are recorded, and all failing tells an opaque
  object.
- Q6. Integer and real widths on reading: an integer of 1, 2 and 4 bytes with the top bit set
  (255, or -1); of 8 bytes; of 16 bytes holding `UInt64.max` and one holding 2^64; of 32
  bytes; a real of 4 bytes, of 8, of 2 and of 16.
- Q7. Strings on reading: an ASCII-kind string with the byte `E9`; a 16-bit string with an
  unpaired surrogate; a 16-bit string whose count runs past the end.
- Q8. One object referenced twice by an array (an inner array): whether the two elements read
  are the same object (`===`), without options and with `.mutableContainers`; and with the
  option, whether an element added to the first shows in the second.

### O. The old ASCII parser

The pages for this format are D9 alone. The record is the value read, the format reported, or
the error record.

- O1. The four kinds as [G-O] shows them: a dictionary of unquoted words, an array of quoted
  strings, data, and a nesting of all; `birth = 1564` read as the string `1564`, never a number
  (D9).
- O2. Which characters an unquoted string may hold besides letters and digits: each of `a_b`,
  `a.b`, `a/b`, `a-b`, `a$b`, `a:b`, `a+b`, `a@b`, `a%b`, `a*b`, `a,b`, `a=b`, `é` alone, as
  the single element of an array.
- O3. Quoted strings: the escapes `\"`, `\\`, `\n`, `\t`, `\a`, an octal `\101`, `\U00e9`,
  `é`, an unknown `\q`; a line feed inside the quotes; an unterminated string; single
  quotation marks around a string; UTF-8 bytes of `é` inside the quotes; an empty `""`.
- O4. Data: an even number of digits with spaces; [G-O]'s own example, whose two groups hold
  seven and eight digits (an odd count: the error record, or which bytes); `<>`; upper-case
  digits; a letter that is no digit; a line feed inside.
- O5. Arrays: `()`, `(a)`, a comma after the last element, a missing comma, two commas, an
  unclosed array.
- O6. Dictionaries: `{}`, an entry without its semicolon at the end, a key without a value
  (`{a;}`), a value without a key, the same key twice (the count and which value), a quoted
  key, a key that is data or an array, an unclosed dictionary.
- O7. Comments: `/* */` and `//` before the root, between entries, and inside an unquoted
  string.
- O8. Entries without braces (`a = b; c = d;`), the form of a strings file: a dictionary, or the
  error record; and one bare word followed by another root (`a b`).
- O9. Encodings: the UTF-16 forms with a byte order mark of `(a)`; a byte `E9` outside quotes
  and inside.
- O10. `mutableContainers` and `mutableContainersAndLeaves` on an old ASCII input, as M1.

### M. Mutability

For an input that is a dictionary holding an array, a dictionary, a string and data, in each of
the three formats, read with `[]`, `.mutableContainers`, `.mutableContainersAndLeaves`.

- M1. The mutability of each level as "Means of observation" reads it: the root, the nested
  array, the nested dictionary, the string, the data. D15 documents the answer for the two
  options and [G-S] for the empty set; the reading is the probe, since other areas found
  results documented as immutable to be mutable (`docs/spec/Foundation/NSArray.md`, D13).
- M2. With `.mutableContainers`: an element added to the root and to the nested array, a key set
  in the nested dictionary; the counts afterwards. With `.mutableContainersAndLeaves`: also a
  suffix appended to the string (cast to `NSMutableString`) and a byte to the data (cast to
  `NSMutableData`); the values afterwards. Both are documented as allowed (D15).
- M3. The keys of a dictionary under `.mutableContainersAndLeaves`: mutable strings or not,
  read by class only (never mutated).
- M4. Both options together (raw value 3) and a bit no constant names (raw value 4, and 5):
  the read succeeds and the levels are as for one of the three documented settings, the error
  record, or the end of the process. May end the process; each alone in a probe.
- M5. Leaves that have no mutable form (number, Boolean, date) under
  `.mutableContainersAndLeaves`: the same values and kinds as without it.

### S. The stream members

- S1. `writePropertyList` to an open `OutputStream(toMemory:)`, for `xml` and `binary`: the
  count returned equals the length of the written data, the written bytes equal the output of
  `data(fromPropertyList:)` for the same input, and the error pointee stays `nil`.
- S2. A stream that was never opened: 0 and an error (the record), 0 without an error, or the
  end of the process; and the stream's status afterwards. May end the process; alone.
- S3. A stream that was closed after opening: as S2. May end the process; alone.
- S4. `OutputStream(toBuffer:capacity:)` with a capacity of 10 and an XML output that is
  longer: the count returned (0, 10, or the full length), the error record (A6: the write-stream
  code), and how many bytes of the buffer were changed.
- S5. An object that is no property list (W3's inputs and W4's nested one): 0, the error
  record, and that nothing was written to the stream.
- S6. A failing call with `error: nil`: returns 0 and the process goes on.
- S7. The format `openStep`: as W2, with the count returned. May end the process; alone.
- S8. The stream after a successful write: its status (still open), and two property lists
  written one after the other to one stream: the data holds both, the second count is that of
  the second alone.
- S9. `propertyList(with:)` from an opened `InputStream(data:)` for an XML, a binary and an old
  ASCII input: the value and the format equal those of `propertyList(from:)`; the mutability
  options as M2.
- S10. An input stream that was never opened: the error record (A8: the read-stream code with
  an underlying error), a successful read, or the end of the process. May end the process;
  alone. The same for one closed after opening.
- S11. Short inputs that are whole old ASCII property lists, through the stream and through
  data: `(a)` (3 bytes), `(a,b)` (5), `(a, b)` (6). A8 has the open source refuse fewer than
  six bytes from a stream only.
- S12. An empty stream: the error record, and whether the code is read corrupt or read stream.
- S13. The stream after a successful read of an XML document followed by ten more bytes: the
  value or the error (as R7), the stream's status, and `hasBytesAvailable`; whether the member
  closes the stream.
- S14. A stream half read: two bytes read by the probe from a stream over `xx` followed by an
  XML document, then the call: success (reading goes on from the position), or the error.
- S15. `InputStream(fileAtPath:)` of a path that does not exist, opened: the error record and
  whether the user info has `NSUnderlyingErrorKey`.

### T. Direct stream calls

The `t_*` probes call streams directly. Their numbering is independent of the
`t1_*` through `t5_*` probes of types and constants. The status numbers below are
the raw values recorded by the simulator.

- `t_write_partial_short_buffer` returns −1, sets an error and leaves status 7 and the
  entire buffer unchanged. In `t_write_two_into_buffer_then_overflow` the first two
  writes each return 2. The third returns −1 with an error, preserving those four bytes
  and the unused byte.
- `t_write_exact_room_then_one_more` writes all four bytes and leaves status 2. The next
  write returns −1 with status 7 and an error. The buffer still holds the four bytes.
  The probe reads `OutputStream.hasSpaceAvailable` **after the failure** and gets false.
- `t_has_space_buffer_states` reports false before opening, true after opening and
  after writing two of four bytes, false immediately after filling the buffer and
  false after closing it.
- `t_has_space_zero_capacity` reports false before opening, after opening (status 2)
  and after a zero-length write (status 5). The write returns 0 and leaves the byte
  backing the buffer unchanged.
- `t_has_space_overflow_and_memory` attempts to write three bytes with room for two. The write
  returns −1 with status 7, an error and no space available. The memory output reports
  false before opening, true after opening and after a one-byte write, then false
  after closing.
- `t_write_zero_length` on an open memory stream returns 0 with status 5, no error and
  zero bytes of data. `t_write_after_close` returns −1 with status 6, no error and zero
  bytes of data.
- In `t_write_zero_after_write_memory` and `t_write_zero_after_write_buffer`, a one-byte
  write returns 1 with status 2. A zero-length write then returns 0 with status 5,
  no error and no space available. Both outputs retain the first byte and the
  remaining bytes of the fixed buffer are unchanged.
- `t_output_open_twice_and_status` records 0 initially, 2 after each open, a one-byte
  write returning 1 and 6 after each close. `t_input_open_twice_and_status` also records
  0, 2, 2, then a read of one byte leaving status 5 and a close leaving status 6.
- `t_read_empty_stream` reports no bytes available even at status 2. Reading returns 0,
  leaves the destination intact and changes the status to 5 without an error.
  `t_read_partly` reads [1, 2], [3, 4], [5], then no bytes. The first two reads leave
  status 2 with bytes available, the last two status 5 without bytes available.
- `t_read_maxlength_zero` and `t_read_negative_length` (−1) both return 0 with status 2.
  The next read returns 3 in each case. The zero-length probe also records an unchanged
  destination and bytes available. The negative-length probe records no error.
- After reading one byte from a data stream, `t_read_zero_after_partial` reads with
  lengths 0, −1 and `Int.min`. Each returns 0 with status 2. There is no error after
  the three reads and the next read returns the remaining two bytes.
- After reading one byte from a file, `t_read_nonpositive_file_input` reads with
  length 0 and gets 0 with status 5. Reads of length −1 and `Int.min` both return 0.
  The status is still 5 after `Int.min` and the next positive-length read returns 0.
- `t_read_unopened` and `t_read_after_close` return −1 with no bytes available and
  status 0 and 6 respectively. The latter also records no error.
- `t_file_stream_missing_read` gets a non-nil stream at status 0. Opening it gives status
  7 with an error. Reading returns −1 and no bytes are available.
- `t_property_unset_keys` gets nil for a custom key on an open input and the memory key
  on an open buffer output. The memory key gives a non-nil result on an unopened memory
  output. The probe constructs the custom key with `Stream.PropertyKey.init(rawValue:)`.
- `t_memory_key_raw_and_rebuilt` records `kCFStreamPropertyDataWritten` as the raw
  value of `.dataWrittenToMemoryStreamKey`. A key rebuilt from that string compares
  equal to the static key. After a direct write, both lookups return bytes [1, 2, 3].
  An unrelated key and the empty key both return nil.

### E. Errors

- E1. The domain of every error of this area (D21 does not name it; A6 to A9: the Cocoa
  domain), and whether a thrown error cast to `NSError` keeps code and user info.
- E2. Which of the five codes each failing item gives: asked inside W2 to W7, R1, R3, R4, R7 to
  R10, P1 to P14, Q1 to Q7, O2 to O9, S2 to S15 through the error record. Whether
  `NSPropertyListReadUnknownVersionError` and `NSPropertyListWriteInvalidError` are given by
  any of them is decided by those records together.
- E3. The debug description and `localizedDescription` of each failure. **The texts are one
  datum per kind of fault and no rule generates them: every failing input of the items named
  in E2 has its texts recorded, and the set is recorded whole, not sampled**
  (`nashi-probe-author.md` R68). Where a text holds a line number, the inputs of P9 and P12 are also
  given with two leading line feeds inside the document, so that the number is seen to move.
- E4. The keys of the user info of a read error and of a write error (the debug description
  key alone, or others), and for the stream errors the underlying error's domain.

### L. The obsolete methods

- L1. `dataFromPropertyList(_:format:errorDescription:)` on valid input, `xml` and `binary`:
  the same bytes as D10's method; the string pointee stays `nil` (D18).
- L2. On W3's and W4's inputs: `nil` returned, the pointee not `nil`, and its text (recorded
  whole per input, as E3); with a `nil` pointer: `nil` returned and the process goes on.
- L3. With the format `openStep`: as W2, with the text of the pointee. May end the process;
  alone.
- L4. `propertyListFromData(_:mutabilityOption:format:errorDescription:)` on the inputs of R2:
  the value, the format, a `nil` string pointee; with the option omitted (the default) and with
  each option, as M1.
- L5. On the failing inputs of R1, R4, P9 and Q2: `nil` returned, the text of the pointee, and
  the format pointee after the failure (as R3); with both pointers `nil`.
- L6. That both build with a deprecation warning and not an error is what their compile probes
  show; the oracle's diagnostics are recorded with them.

### Oracle answers used in the listing item

- V6, V7. `v6_array_contains_itself` and `v6_dictionary_cycle` reject cycles in
  all three formats. `v7_shared_three_levels` succeeds in all three, while
  `v7_shared_twelve_levels` succeeds only in binary. The binary validator can reuse
  a completed check of a shared subtree after checking for a cycle.
- B3, B6, R6. `b3_number_float_1_5` and `b3_number_real_1_5` write four and eight
  bytes respectively after the marker. `b3_number_minus0` preserves the sign bit
  and `b3_number_nan` writes the double bits 7ff8000000000000.
  `b6_equal_reals` writes two objects for two 1.5 values. In
  `r6_round_trip_non_finite_binary` both NaNs come back with a positive sign.
- O9. `o9_utf16_big_endian` and `o9_utf16_little_endian` both read the marked
  input as the array [`"a"`] and report OpenStep. See R8 for marked XML.
- V3, V4, W3. `v3_root_nsurl`, `v4_nsurl_array_depth1`, `v4_nsurl_dictionary_depth1` and
  `v4_nsurl_depth3` reject the URL in all three formats. The write errors in
  `w3_root_nsurl_xml` and `w3_root_nsurl_binary` identify CFURL.
- V8, W9, R6. `v8_decimal` accepts the decimal in XML and binary only.
  `w9_kind_decimal_1_5` writes 1.5 as a real and a binary double. The real survives
  `r6_round_trip_w9_values_xml` and `r6_round_trip_w9_values_binary`.
- M1, M4, L4. In `m1_levels_control_immutable` and `m1_levels_control_mutable` the
  string and data report their respective immutable or mutable archiver classes. The data
  after unarchiving tests as mutable in **both** controls. This also holds for the binary
  and XML reads (`m1_levels_binary_none`, `m1_levels_xml_none`), for `m1_levels_openstep_none`,
  for `m4_options_raw_3`, `m4_options_raw_4`, `m4_options_raw_5` and for
  `l4_obsolete_read_levels_none`. In the XML reads just named the containers come back
  mutable despite the default immutability described in D15. The binary read without
  options gives immutable containers. These measurements do not establish whether a
  direct mutation of an unarchived data object would succeed.
- S1, S8. `s1_write_xml` and `s1_write_binary` match the direct bytes and counts with no
  error. `s8_status_after_write` records status 2. `s8_two_writes` records the concatenation
  and the individual byte counts.
- S2–S4. `s2_stream_never_opened` and `s3_stream_closed` return zero without an error and
  leave status 0 and 6 respectively. `s4_buffer_capacity_10` returns zero, changes no bytes
  and leaves status 7 with Cocoa 3851 and an underlying error.
- S5–S6. `s5_root_not_property_list` and `s5_member_not_property_list` return zero with
  Cocoa 3851 naming CFNull and leave the output empty. `s6_failure_nil_error_pointer`
  returns zero and continues. In `s6_binary_stream_failure_without_error`, the output
  subclass returns −1 from `write` with nil `streamError`. The binary writer returns
  zero and sets the error to `NSCocoaErrorDomain` code 3851 (`NSPropertyListWriteStreamError`).
- S9, S13, S14. `s9_read_xml`, `s9_read_binary` and `s9_read_openstep` agree with data reads.
  `s9_read_mutable_containers` records counts 5 and 2 after mutation. `s13_trailing_bytes`
  returns the XML value with status 5 and no bytes available. `s14_half_read_stream`
  succeeds after the caller reads two bytes.
- S10, S15, E4. `s10_input_never_opened` and `s10_input_closed` throw Cocoa 3842 with
  the debug description alone and retain status 0 and 6. `s15_missing_file` gives the same
  code with an underlying error, POSIX 2 in `e4_stream_underlying_error`.
- S11–S12. `s11_short_3_bytes`, `s11_short_5_bytes` and `s12_empty_stream` give Cocoa 3840
  for too few bytes. `s11_short_6_bytes` succeeds, consistent with A8.
- S16. All five reads report XML. With ISO-8859-2, bytes 41, A1 and FF decode to U+0041,
  U+0104 and U+02D9 respectively (`s16_latin2_byte_41`, `s16_latin2_byte_a1`,
  `s16_latin2_byte_ff`). The alias `latin2` decodes B1 to U+0105 (`s16_latin2_byte_b1`).
  ISO-8859-1 instead decodes A1 to U+00A1 (`s16_latin1_byte_a1`). Nashi uses ICU for Latin-2
  selected by the names in [swift-foundation's charset list](https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/String/IANACharsetNames.swift).
- S17. The binary write of `["a"]` at capacity 0 or 45 returns zero with POSIX 12
  (`s17_buffer_capacity_0`, `s17_buffer_binary_capacity_45`). The XML write at capacity 1
  returns zero with Cocoa 3851 (`s17_buffer_xml_capacity_1`). All three leave status 7 and
  change no bytes. At capacities 46 and 47 the binary write returns 46, changes 46 bytes,
  leaves status 2 and sets no error (`s17_buffer_binary_capacity_46`, `s17_buffer_binary_capacity_47`).
- S18. `s18_decimal_string_valid` reports 12.5 as both description and double.
  `s18_decimal_string_38_digits` preserves all 38 nines in the description and reports
  1e38 as the double. In `s18_decimal_string_40_digits_fraction` the description keeps
  the first 39 digits and drops the final zero. All three have a non-NaN decimal value.
  For the input `"-0.125"`, `s18_decimal_string_negative_fraction` records the description
  `"-0.125"`, the double -0.125 and `false` for `decimalValue.isNaN`.
  Empty text, `abc` and nil give a NaN decimal described as `NaN` (`s18_decimal_string_empty`,
  `s18_decimal_string_invalid`, `s18_decimal_string_nil`). In an array, decimal 0.1 writes
  as `<real>0.10000000000000001</real>` (`s18_decimal_in_array_xml`). The binary read
  gives double 0.1 and integer 0 (`s18_decimal_in_array_binary_read_back`).
- S19. With only `NSData` allowed, `s19_unarchive_standalone_nsdata` recovers the data
  bytes 1, 2, 3 and `s19_unarchive_standalone_nsdata_empty` records length zero. With only
  `NSString` allowed, `s19_unarchive_standalone_nsdata_wrong_class` returns a non-nil
  value without throwing. That probe does not record the returned class.
- E1. `e1_read_error_bridging` and `e1_write_error_bridging` catch CocoaError with codes
  3840 and 3851 respectively. Each NSError has the same code and both views have one
  user info entry.
- N16 (R10, S16). These successful reads all report XML. ISO-8859-3 byte A1
  gives Ħ (`n16_iso8859_3_a1`) and ISO-8859-12 byte 61 gives `a`
  (`n16_iso8859_12_ascii`). Byte 80 gives € with both windows-1252 and cp1252
  (`n16_windows1252_80`, `n16_cp1252_80`). Shift_JIS bytes 82 A0 and EUC-JP
  bytes A4 A2 both give あ (`n16_shift_jis_82_a0`, `n16_eucjp_a4_a2`). The
  latter differs from the pinned Linux reader [O-P], which rejected A4 A2.
  The failures in `n16_iso8859_3_a5`, `n16_iso8859_12_a1`, `n16_shift_jis_isolated_82`,
  `n16_cp1252_81`, `n16_windows1252_81`, `n16_windows1252_8d`,
  `n16_windows1252_8f`, `n16_windows1252_90` and `n16_windows1252_9d` give Cocoa
  3840 and leave the format at binary. The sole user info key is NSDebugDescription
  with “Could not determine the encoding of the XML data (string creation failed)”.
- N17 (R8, O9). Without a byte-order mark, UTF-16LE ` <string>ab</string>`
  yields `ab` and XML with or without a trailing byte 41
  (`n17_utf16le_odd_trailing_byte`, `n17_utf16le_no_bom_leading_space`).
  UTF-16LE ` (a,b)` yields the strings `a` and `b` in an OpenStep array
  (`n17_utf16le_no_bom_array`). Removing the leading space from the XML
  gives “Unexpected character s at line 1” (`n17_utf16le_no_bom_no_space`).
  The same diagnostic names `ã` for big-endian XML with the space
  (`n17_utf16be_no_bom_leading_space`) and `ï` for 20 00 FF FE 41 00
  (`n17_space_then_fffe`). These three failures leave the format at binary
  and give Cocoa 3840 with NSDebugDescription and kCFPropertyListOldStyleParsingError.
  This agrees with [O-P] consuming the first pair and reading whole native units.
- N18 (B6). Each binary array of two equal positive zeros or ones references
  object 1 twice, with marker 0x22 for Float and 0x23 for Double
  (`n18_equal_float_zeros`, `n18_equal_float_ones`, `n18_equal_double_zeros`,
  `n18_equal_double_ones`). Mixing widths gives references 1 and 2 with
  markers 0x22 and 0x23 (`n18_mixed_zeros`, `n18_mixed_ones`). Two negative
  Double zeros and the pair +0 and −0 also give distinct references, preserving
  both sign bits (`n18_negative_zeros`, `n18_zero_and_negative_zero`).
  `n18_decimal_ones` writes `Decimal(1)` and `Decimal(string: "1")!` as two
  separate double reals. Positive infinities share a single double
  (`n18_infinities_double`, `n18_infinities_mixed`). The NaN pairs share
  one double with bits 7ff8000000000000, including when the second double
  has payload 1 (`n18_nans_double`, `n18_nans_mixed`, `n18_nan_payload`).
- N22 (R10, S16, N16). The 79 public `n22_*` probes read XML with a declared
  encoding. Each success reports XML and the Unicode scalar below. Each failure
  throws NSCocoaErrorDomain 3840 and leaves the format at binary. These probes
  do not record the debug description. The table uses hexadecimal. Append the
  input suffix to the probe prefix, as in `n22_windows1253_aa`. A dash means
  the probes have no example of that outcome.

  | Probe prefix | Input suffix → scalar | Failure suffix |
  |---|---|---|
  | `n22_windows1250_`, `n22_windows1254_`, `n22_windows1258_` | 80 → 20AC | 81 |
  | `n22_windows1251_` | 80 → 0402 | 98 |
  | `n22_windows1253_` | 80 → 20AC | aa |
  | `n22_windows1255_` | 80 → 20AC | d9 |
  | `n22_windows1256_` | 80 → 20AC, c1 → 0621 | — |
  | `n22_windows1257_` | 80 → 20AC, 81 → 0081 | — |
  | `n22_tis620_` | a1 → 0E01 | db |
  | `n22_iso8859_4_`, `n22_iso8859_10_` | 80 → 0080, a1 → 0104 | — |
  | `n22_iso8859_5_` | a1 → 0401, ad → 00AD | — |
  | `n22_iso8859_6_` | c1 → 0621 | a1 |
  | `n22_iso8859_7_` | a1 → 2018 | ae |
  | `n22_iso8859_8_` | e0 → 05D0 | bf |
  | `n22_iso8859_9_` | 80 → 0080, d0 → 011E | — |
  | `n22_iso8859_11_` | a1 → 0E01 | dc |
  | `n22_iso8859_13_` | 80 → 0080, a1 → 201D | — |
  | `n22_iso8859_14_` | 80 → 0080, a1 → 1E02 | — |
  | `n22_iso8859_15_`, `n22_iso8859_16_` | 80 → 0080, a4 → 20AC | — |
  | `n22_cp437_` | 80 → 00C7, e1 → 00DF | — |
  | `n22_cp850_` | 80 → 00C7 | — |
  | `n22_cp866_` | 80 → 0410, f0 → 0401 | — |
  | `n22_koi8r_` | 80 → 2500, c1 → 0430 | — |
  | `n22_koi8u_` | 80 → 2500, a4 → 0454 | — |
  | `n22_macroman_`, `n22_xmacroman_` | — | 80 |
  | `n22_xmaccentraleurroman_` | 80 → 00C4 | — |
  | `n22_xmaccyrillic_` | 80 → 0410, ff → 20AC | — |
  | `n22_xmacgreek_` | 80 → 00C4, ff → 00AD | — |
  | `n22_xmacturkish_` | 80 → 00C4, f5 → F8A0 | — |
  | `n22_usascii_` | 41 → 0041, 80 → 0080 | — |
  | `n22_utf7_` | plus_agedash → 0061 | plus_alone |
  | `n22_utf8_` | c3_a9 → 00E9 | c3_alone |
  | `n22_big5_` | a4_40 → 4E00 | a4_alone |
  | `n22_euckr_` | b0_a1 → AC00 | b0_alone |
  | `n22_gb18030_` | b0_a1 → 554A, 81_30_81_30 → 0080 | 81_alone |
  | `n22_gbk_` | b0_a1 → 554A | 81_alone |
  | `n22_iso2022jp_` | esc_dollar_b → 3042 | truncated |
  | `n22_iso2022kr_` | esc → AC00 | truncated |

  The pinned Linux reader [O-P] accepts six inputs that fail here. It returns
  U+0081 for byte 81 on Windows-1250, 1254 and 1258, U+0098 for 98 on
  Windows-1251, U+00AA for AA on Windows-1253 and U+F8C1 for DB on TIS-620.
  The toolchain ICU converter with its stop callback gives the same six scalars.

- N24 (N22). The public DOS probes with prefix `n22_` record these additional
  outcomes for XML declarations.

  | Probe prefix | Input suffix → scalar | Failure suffix |
  |---|---|---|
  | `n22_cp437_` | 1a → 001A, 1c → 001C, 7f → 007F, e6 → 00B5 | — |
  | `n22_cp851_` | 1a → 001A, b7 → 039C, b8 → 039D | — |
  | `n22_cp852_` | 7f → 007F, aa → 00AC | — |
  | `n22_cp864_` | 25 → 0025, d7 → FEC3, f1 → FE7C | — |
  | `n22_cp869_` | 88 → 0387 | 80 (`NSCocoaErrorDomain`, 3840) |

  The pinned ICU CP437 converter maps E6 to U+03BC and its CP852 converter
  rejects AA. N25 records the full mappings for those pages.

- N25 (N22, N24). Each public `n25_sweep_<page>` probe declares one of cp437,
  cp850, cp851, cp852, cp864, cp866, cp869, windows-1250, windows-1251, or
  windows-1253 through windows-1258 in an XML header. For each byte from 00
  through FF, it records the scalars read from a string containing just that
  byte, or the error domain and code. On every page, bytes below 80 read as
  their ASCII scalar except for 26 and 3C, which give Cocoa 3840 in XML text.
  Every successful read of a high byte gives one scalar. Nashi preserves the
  low half as ASCII and leaves entity references and markup to the XML parser.
  For the high half it uses the complete per-page mapping and rejects bytes
  whose records give Cocoa 3840.
  For example, `n25_sweep_windows1256` rejects 8A and FF, and
  `n25_sweep_windows1257` rejects A1 and A5 while preserving 81 as U+0081.

- N26 (N25). Ten more `n25_sweep_*` probes run the same 256-byte
  sweep for CP855, CP857, CP860, CP861, CP862, CP863, CP865, Windows-1252,
  Windows-874, and TIS-620. All ten give the same low-byte outcomes as
  N25. Every high byte gives one scalar or Cocoa 3840.
  `n25_sweep_cp861` gives U+0106 at 80 and U+0141 at AD, where the
  pinned ICU IBM-861 converter gives U+00C7 and U+00A1. Nashi uses the
  full high-byte mapping from that sweep for declarations resolving to
  code page 861. The other DOS sweeps agree with the existing decoder.
  `n25_sweep_cp857` rejects D5, E7, and F2, and the other six DOS sweeps
  decode all high bytes.
  `n25_sweep_windows1252` rejects 81, 8D, 8F, 90, and 9D.
  `n25_sweep_windows874` and `n25_sweep_tis620` have identical results,
  including U+20AC at 80, U+0E01 at A1, and Cocoa 3840 at DB. The
  existing ICU decoding and rejection rules match all three sweeps.

## Boundaries and interactions of each symbol

The cases the probe stage covers for each entry beyond its compile probe (PROMPT.md §7.6 step
3). "Normal" is the documented use; the items named hold the inputs.

| Symbol | Normal | Boundary | Interaction |
|---|---|---|---|
| `data(fromPropertyList:format:options:)` | W9, X1 to X5, B1 to B5 | W1 to W7, X6 to X13, B6 to B10, N18, V8's numbers | R6 and S18 with both readers; S1 with the stream writer; L1 |
| `writePropertyList(_:to:format:options:error:)` | S1 | S2 to S7, S17 | S8; S1 against D10's method; its output read by S9 |
| `propertyList(from:options:format:)` | R2, R5, O1 | R1, R3, R4, R7 to R10, S16, N16, N17, N22, N24, N25, N26, P, Q, O2 to O9 | M1 to M5 with the options; R6 with the writer |
| `propertyList(with:options:format:)` | S9 | S10 to S15 | S9 against the data form; S11 |
| `propertyList(_:isValidFor:)` | V1, V2 | V3 to V8 | V9; each `false` of V3 to V7 against the throw of W3 to W7 for the same object |
| `dataFromPropertyList(_:format:errorDescription:)` | L1 | L2, L3 | L1 against D10's method |
| `propertyListFromData(_:mutabilityOption:format:errorDescription:)` | L4 | L5 | L4 against R2 and M1 |
| `PropertyListFormat`, its cases, `init(rawValue:)`, `rawValue` | T1 | T2 | R2 (reported), W2, V1 (as an argument) |
| `MutabilityOptions`, its members, `ReadOptions` | T3 | T4, M4 | M1 to M5, O10, S9, L4 |
| `WriteOptions` | W1 with 0 | W1's other values | S1 |
| the seven constants | T5 | T5's range | E2 (each code against a thrown error) |

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named
(`nashi-spec-author.md` R70). An item of "Unspecified" whose probe has no golden (the holdout
probes, and a probe that is quarantined) is also unobserved until the oracle answers it.

- N1. Mutating a level of a result that the option does not document as mutable (adding to the
  root of a read with `[]`): the pages promise immutability, so the call is a misuse whose
  outcome on an immutable object is the end of the process. M1 reads the mutability instead.
- N2. Inputs beyond a few thousand elements or bytes: the memory and time of a large
  serialization. A probe with a 100 MB data object would settle whether a size limit exists.
- N3. Calls from several threads at once on the same object.
- N4. The exact nesting depth at which a reader or a writer gives up, between the depths that
  P14 and B9 name; a bisection between the last depth that succeeds and the first that does
  not would settle it, each depth alone in a probe.
- N5. A UID object written (it can be made only with a private class or by reading, Q5): a
  binary input with a UID read and written back would settle it once Q5 shows the read
  succeeds.
- N6. Property lists passed through the Core Foundation types (toll-free bridging, [PLS]): it
  needs another module.
- N7. A user-made subclass of `NSString`, `NSArray` or `NSDictionary` as a member, and an
  `OutputStream` or `InputStream` subclass that accepts only part of each transfer.
- N8. The stream members with file and socket streams other than S15's missing file.
- N9. An instance of the class and its inherited `NSObject` members; no initializer is
  documented.
- N11. S4 records the presence of an underlying error. Record its domain and code on the
  XML write to compare it with S17's binary result.
- N12. Replace the final zero in `s18_decimal_string_40_digits_fraction` with 9 to
  distinguish rounding from truncation. Nashi uses swift-foundation's Decimal parser
  and description.
- N13. Repeat the rebuilt and empty key lookups from `t_memory_key_raw_and_rebuilt`
  after an S1 property-list write. Nashi uses the same memory storage and key lookup
  for direct and property-list writes.
- N14. Read `hasSpaceAvailable` immediately after the zero-length write on the
  initially empty memory output in `t_write_zero_length`. Nashi reports false at end.
- N15. On separate open file inputs with unread bytes, try −1 and `Int.min` before
  any zero-length read, then record the status and next ordinary read.
  `t_read_nonpositive_file_input` tries negative lengths only at end. Nashi returns
  0 for a negative length on an open file and leaves the stream open.
- N19. Repeat the N26 Windows-1252 sweep under cp1252 and try an ASCII
  document declared as x-nextstep. N16 covers cp1252 at 80 and 81.
  A recognized name without a converter such as x-nextstep reaches the
  unimplemented reader.
- N20. Try Swift `Decimal` as an XML root, a dictionary value and a dictionary key,
  and write `Decimal.nan`, `leastNonzeroMagnitude` and `greatestFiniteMagnitude` in
  binary. Nashi follows the [swift-foundation framework bridge](https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/Decimal/Decimal+Compatibility.swift)
  to NSDecimalNumber and uses the [decimal conversion to Double](https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/Decimal/Decimal+Math.swift)
  for the real payload, as for S18. N18 records only two Swift decimal ones.
- N21. Repeat N18 with negative Float zeros, negative infinity and a negative NaN.
  Nashi follows the pinned [CFNumber](https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/CoreFoundation/CFNumber.c)
  and binary writer [O-B] for sharing constants.
- N23. Repeat the N25 and N26 sweeps under other declarations resolving
  to the same code pages. On a rejected high byte, record the debug
  description to distinguish decoding from XML parsing. Try 61 EC on
  Windows-1258 to distinguish separate marks from composition. Nashi
  decodes the single-byte tables one byte at a time.

## Ended the process

S7: `PropertyListSerialization.writePropertyList(_:to:format:options:error:)` with format
`.openStep`, on an opened `OutputStream(toMemory:)` and the array `["a", "b"]`, produced no
golden: the oracle recorded no answer and did not quarantine it, so the probe is taken to have
ended the process and is removed. Precondition, as far as it can be stated: the format is
`.openStep` (a format the stream writer does not write); that the stream or the value matters
is not known, and no precondition narrower than the format can be given. The probes that bound
it: S1 (`writePropertyList` with `xml` and `binary` on the same kind of stream, answered), W2
(`data(fromPropertyList:format:.openStep)`, answered with an error record), and S5 and S6
(`writePropertyList` failing without ending the process). The other calls marked "May end the
process" were answered.

## Probes

The public probes are under `conformance/probes/Foundation/PropertyList/`. The 83 compile
probes (prefix `compile_`) cover the 48 original entries and 35 supporting declarations.
Behavioral probe names begin with the item in lower case (`x3_`, `p14_`).
Each independent case has its own probe.

No two probe file names of the area, public and holdout together, may differ only in letter
case: the oracle's checkout is on a case-insensitive file system, keeps one file of such a pair,
and the request for the area is refused. An input that differs from another only in case is
named by a descriptor in lower case, never by its own spelling: of P4, `1e3` and `1E3` become
`p4_real_exp_lower` and `p4_real_exp_upper`, `nan` and `NaN` become `p4_real_nan_lower` and
`p4_real_nan_mixed`; the same holds for P5's `<TRUE/>`, P10's `<String>` and `<DICT>`, the
upper-case hexadecimal digits of P7 and O-items, and any other pair. A check before the oracle
request lowers every name of the area and finds no repeat.

The original table counted 701 public probes after S7 was removed, the quarantined
`w10_mutable_inputs_binary` was discarded and W10's read-back and array-root probes and the first
four R10 probes were added. The continuation of R10 brought the public total to 716.
The 31 additional compile probes and 21 S16–S19 probes brought it to 768.
The first 15 direct stream probes brought the public total to 783. Four more compile
probes and three direct stream probes brought it to 790. The S18 negative fraction
probe brought the public total to 791. The S6 binary failure and five more direct
stream probes brought it to 797. The 35 probes of N16–N18 brought it to 832.
N22 adds 79 public probes for a total of 911. N24 adds 14 for a total of 925.
N25 adds 15 for a total of 940. N26 adds 10 for a total of 950.
The holdout column retains the earlier counts.

| Group | Public | Holdout | Items |
|---|---|---|---|
| `compile_*` | 83 | 0 | one per `api-docs` entry (T6, L6) |
| `t*` | 42 | 5 | T1 to T5 and direct stream calls |
| `v*` | 46 | 16 | V1 to V9 |
| `w*` | 58 | 17 | W1 to W10 |
| `x*` | 88 | 25 | X1 to X13 |
| `b*` | 54 | 18 | B1 to B10 |
| `r*` | 76 | 22 | R1 to R10 |
| `p*` | 148 | 31 | P1 to P14 |
| `q*` | 49 | 12 | Q1 to Q8 |
| `o*` | 64 | 15 | O1 to O10 |
| `m*` | 23 | 5 | M1 to M5, with two control probes of the mutability reading |
| `s*` | 46 | 8 | S1 to S19 |
| `e*` | 3 | 1 | E1, E4; E2 and E3 are the error records of the failing probes of every group |
| `l*` | 17 | 4 | L1 to L5 |
| `n*` | 153 | 6 | N16 to N18, N22, N24, N25, N26 |

- Every holdout probe repeats the behavior of a public probe of the same item with other inputs
  (other values, keys, widths, depths, encodings or option bits); the holdout has no probe of the
  calls marked "May end the process" and none of T1, V6, W2, W7, Q3, M4, S2, S3, S7, S10,
  S12, S15, L3.
- The original error probes use one helper per file to record the domain, code, the five comparisons with the
  codes of D21, the sorted user-info keys, the debug description and `localizedDescription`,
  each text with every run of hexadecimal digits after `0x` replaced by `?`, so that no address
  is recorded (`nashi-probe-author.md` R67).
- The original read probes record tagged values. They record strings directly, data as
  hexadecimal digits, dates as intervals, and arrays and dictionaries with their nesting.
  For numbers they record the XML element the writer gives them with their `int64Value`
  and `doubleValue` ("Means of observation").
- Binary inputs are spelled as hexadecimal digits laid out by A5 with one-byte offsets and
  references; the trailer and offset faults of Q3 change one field of such an input.
- On Linux (toolchain 6.4.3, a local run outside the runner, for the author only): the probes
  that name `writePropertyList`, the two obsolete methods, `NSErrorPointer`,
  `NSPropertyListErrorMinimum` or `NSPropertyListErrorMaximum`, and the two `BitwiseCopyable`
  compile probes, do not build; 14 public probes end the process (W1 with -1, W2, V6's
  dictionary, Q5's set, S10 to S12, S15, E4). The runner's results decide.
- Linux results (`make conform FILTER=Foundation/PropertyList` in the item's worktree, on the
  goldens of e8c400a3c): 449 of 697 public probes PASS, 248 FAIL or TRAP, by the first letter of
  the memo item: compile 7, b 4, e 3, l 17, m 21, o 23, p 70, q 30, r 23, s 17, t 8, v 1, w 23,
  x 1. The three W10 probes pass; 133 of the failures differ from the golden only in the
  `localizedDescription` of the error. They are listed in `docs/known-gaps.md`.
- With `Foundation/PropertyList` listed in `conformance/TARGET_AREAS.txt`, the flow ran
  `make conform FILTER=Foundation/PropertyList` on the Nashi target at `0ec27fabb` and
  reported `Foundation/PropertyList: public 716/716 PASS`. This includes all 19 R10
  declarations and the 58 probes that failed to build at the earlier codec stage.
- After the supporting probes were added, the flow at `c0b58e588` reported
  `Foundation/PropertyList: public 767/768 PASS (1 FAIL)`. Only
  `compile_Stream_PropertyKey` failed to build on the target, at the call to
  `init(rawValue:)`. All S16–S19 probes passed.
- With the direct stream probes at `2d8910883`, the flow reported
  `Foundation/PropertyList: public 780/783 PASS (3 FAIL)` on the Nashi target.
  All three failures were build errors. `compile_Stream_PropertyKey` and
  `t_property_unset_keys` need `Stream.PropertyKey.init(rawValue:)`.
  `t_write_exact_room_then_one_more` needs `OutputStream.hasSpaceAvailable`.
  After the key lookup and archiver changes in `f0bd7f495`, the flow again
  reported `Foundation/PropertyList: public 780/783 PASS (3 FAIL)` with
  the same three build errors.
  The simulator results for those calls are recorded under Scope and T.
- At `265901228`, the flow ran `make conform FILTER=Foundation/PropertyList` on the
  Nashi target and reported `Foundation/PropertyList: public 790/790 PASS`.
  All three probes that previously failed to build now pass, along with the seven
  new probes for stream property keys and output space and all 19 R10 encoding probes.
- After the oracle answered `s18_decimal_string_negative_fraction`, the flow ran
  `make conform FILTER=Foundation/PropertyList` on the Nashi target and reported
  `Foundation/PropertyList: public 791/791 PASS`.
- At `d04e53120`, the flow ran `make conform FILTER=Foundation/PropertyList` on the
  Nashi target and reported `Foundation/PropertyList: public 797/797 PASS`. This
  includes the S6 binary write failure and the five new direct stream probes.
- After the legacy XML conversion change in `02caf06f8`, the flow again reported
  `Foundation/PropertyList: public 797/797 PASS` on the Nashi target.
- At `758830534`, the flow ran `make conform FILTER=Foundation/PropertyList` on the
  Nashi target and reported `Foundation/PropertyList: public 832/832 PASS`. The
  35 new probes cover legacy XML encodings (N16), unmarked UTF-16 (N17) and
  binary object references for floating-point and Swift Decimal values (N18).
- At `10a850caa`, the flow ran `make conform FILTER=Foundation/PropertyList` on the
  Nashi target and reported `Foundation/PropertyList: public 911/911 PASS`.
  The 79 N22 probes cover 58 successful XML reads and 21 errors. The target
  rejects all six inputs that the simulator rejects and the pinned Linux reader accepts.
- After `6ae3e353a` routed DOS and Windows aliases through the same decoder as
  their numeric code pages, the flow reran `make conform FILTER=Foundation/PropertyList`
  on the Nashi target and reported `Foundation/PropertyList: public 911/911 PASS`.
  N22 includes both rejection of byte 81 on Windows-1250 and its decoding
  to U+0081 on Windows-1257.
- At `e75949c96`, `make conform FILTER=Foundation/PropertyList` reported
  `Foundation/PropertyList: public 940/940 PASS` on the Nashi target,
  including the 14 N24 probes and all 15 N25 byte sweeps.

## For the implementer

Not a statement about Apple's behavior.

- Section "What Apple's open source says" may guide an implementation only where a golden
  agrees with it; where they differ the golden decides (PROMPT.md §3).
- A call that ended the oracle's process becomes a trap on its stated precondition, never on a
  probe's inputs (`nashi-implementer.md` R64).

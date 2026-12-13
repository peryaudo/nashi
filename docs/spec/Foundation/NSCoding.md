<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSCoding

Spec memo for the two protocols `NSCoding` and `NSSecureCoding` (their requirements
`init(coder:)`, `encode(with:)` and `supportsSecureCoding`), for the abstract class `NSCoder`
(keyed and sequential encoding and decoding, secure coding, the decoding failure policy and the
error it records, the default implementations a subclass inherits), for the enumeration
`NSCoder.DecodingFailurePolicy`, for the concrete classes `NSKeyedArchiver` and
`NSKeyedUnarchiver` (creating archives and reading them back, the one-call class methods, output
formats, class-name translation, `Codable` values inside an archive), for the five coder error
code constants, four exception names, `NSStringFromClass(_:)`, the root object key and the `init(coder:)`
initializers of `NSString`, `NSNumber`, `NSValue` and `NSError` (PROMPT.md §7.6 step 2). It also
takes the archiving round trips that earlier areas handed to this one (`Foundation/NSString`
N7, `Foundation/NSNumber`, `Foundation/NSError` N5, `Foundation/NotificationCenter` X5).

Every statement under "Documented behavior" is an own-words summary of the cited source; nothing
is quoted. "Unspecified" marks what the sources do not say; each such item states the inputs that
make the open answers differ and the value that tells them apart. The statements under "What
the oracle's build refused" and "Ended the process" rest on the oracle's first run of this area
(its build diagnostics and the probes it reported as ending the process), and those under "Where
the goldens contradict the pages" on the goldens of the public probes named there. The answers
under "Unspecified" also cite public goldens. Coder error numbers there refer to
`NSCocoaErrorDomain` unless a different domain is named. Where a documented statement and
a golden disagree, the golden decides (PROMPT.md §3), and the statement says so.

This is a baseline area (PROMPT.md §7.6): `Foundation` has no target in
`Package.swift` and the area is not listed in `conformance/TARGET_AREAS.txt` (PROMPT.md §6.3), so
the unit is this memo, the `api-docs` entries, the probes, and their goldens, and nothing under
`Sources/` at baseline. The subsequent carrier is described at the end of this memo.

The reference pages say which coding methods a subclass must override, what a keyed unarchiver
returns for a missing key, which numeric coercions it allows and which raise, that secure coding
checks the decoded class against the classes asked for (and their subclasses), that
`init(forReadingFrom:)` turns secure coding on and sets the error-returning failure policy, after
which every later decode answers zero or `nil`, how the two class-name translation maps take
precedence, that `encodedData` finishes the encoding when it has not finished, which two output
formats an archiver offers, and which methods of the base class only forward to `encode(_:)`. The
archived "Archives and Serializations Programming Guide" adds that an archive keeps object
identity, shared references and cycles, how conditional objects resolve, that keys starting with
`$` are reserved and are mangled when a caller uses them, and that the keyed classes implement
the sequential methods too. No source gives the numeric values of the error codes, the strings of
the exception names and of the root object key, the raw values of the failure policy, the
default output format and failure policy of each initializer, the value of `systemVersion`, the
layout of the property list an archive is, the error (domain and code) of each kind of failure,
what the class methods do when the root object has the wrong class, what an archive keeps of the
classes of the earlier areas (mutability, the stored type of a number, a lone surrogate), or what
a coercion that the pages say raises does under the error-returning policy.

## Sources

Fetched 2026-12-04, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the archived guide was read as the HTML
pages named. The exact URL of each symbol is in `api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [Cg] | https://developer.apple.com/documentation/foundation/nscoding (overview, conforming types) and its two member pages `init(coder:)`, `encode(with:)` |
| [SC] | https://developer.apple.com/documentation/foundation/nssecurecoding (overview, conforming types) and its member page `supportssecurecoding` |
| [Co] | https://developer.apple.com/documentation/foundation/nscoder (the lists of members and conformances, inherited by) |
| [Com] | the member pages under [Co] that `api-docs` lists for `NSCoder`, among them `allowskeyedcoding`, `containsvalue(forkey:)`, `decodingfailurepolicy-swift.property`, `requiressecurecoding`, `allowedclasses`, `decodeobject(of:forkey:)` (both), `decodetoplevelobject(of:forkey:)` (both), `failwitherror(_:)`, `error`, `systemversion`, `version(forclassname:)`, `encode(_:)` (object and data), `encoderootobject(_:)`, `encodeconditionalobject(_:)`, `encodebycopyobject(_:)`, `encodebyrefobject(_:)`, `encodearray(ofobjctype:count:at:)`, `decodearray(ofobjctype:count:at:)`, `decodebytes(withreturnedlength:)`, `decodedata()`, `decodevalue(ofobjctype:at:size:)`, `decodepropertylist(forkey:)`, `decodebytes(forkey:minimumlength:)`, `decodebytes(withminimumlength:)` |
| [Pol] | https://developer.apple.com/documentation/foundation/nscoder/decodingfailurepolicy-swift.enum and its pages `raiseexception`, `seterrorandreturn`, `init(rawvalue:)` |
| [Names] | The additional entries in `api-docs/Foundation.json` cite https://developer.apple.com/documentation/foundation/nsexceptionname/invalidargumentexception, https://developer.apple.com/documentation/foundation/nsexceptionname/rangeexception and https://developer.apple.com/documentation/foundation/nsstringfromclass(_:) |
| [KA] | https://developer.apple.com/documentation/foundation/nskeyedarchiver (overview, lists of members and conformances) |
| [KAm] | the member pages under [KA] that `api-docs` lists for `NSKeyedArchiver`, among them `init(requiringsecurecoding:)`, `init(forwritingwith:)`, `archiveddata(withrootobject:requiringsecurecoding:)`, `archiveddata(withrootobject:)`, `archiverootobject(_:tofile:)`, `finishencoding()`, `encodeddata`, `outputformat`, `requiressecurecoding`, `encodeencodable(_:forkey:)`, `encodeconditionalobject(_:forkey:)`, the two `setclassname(_:for:)` and the two `classname(for:)` |
| [KU] | https://developer.apple.com/documentation/foundation/nskeyedunarchiver (overview: scope, missing keys, coercions; lists of members and conformances) |
| [KUm] | the member pages under [KU] that `api-docs` lists for `NSKeyedUnarchiver`, among them `init(forreadingfrom:)`, `init(forreadingwith:)`, `unarchivedobject(ofclass:from:)`, both `unarchivedobject(ofclasses:from:)`, `unarchivetoplevelobjectwithdata(_:)`, `unarchiveobject(with:)`, `unarchiveobject(withfile:)`, `requiressecurecoding`, `decodingfailurepolicy`, `containsvalue(forkey:)`, the seven keyed decode pages, `finishdecoding()`, `decodedecodable(_:forkey:)`, `decodetopleveldecodable(_:forkey:)`, the two `setclass(_:forclassname:)` and the two `class(forclassname:)`; the pages of `unarchivedarrayofobjects` and `unarchiveddictionary` hold a declaration and no text |
| [Cst] | https://developer.apple.com/documentation/foundation/keyed-archiving-exception-names, https://developer.apple.com/documentation/foundation/keyed-unarchiving-exception-names, https://developer.apple.com/documentation/foundation/keyed-archiver-root-object-key and the pages they list (`nsexceptionname/invalidarchiveoperationexception`, `nsexceptionname/invalidunarchiveoperationexception`, `nskeyedarchiverootobjectkey`); the five pages `nscodererrorminimum-swift.var`, `nscodererrormaximum-swift.var`, `nscoderreadcorrupterror-swift.var`, `nscodervaluenotfounderror-swift.var`, `nscoderinvalidvalueerror-swift.var` |
| [Cls] | the pages `init(coder:)` of `nsstring`, `nsnumber`, `nsvalue`, `nserror` and `nsnotification` under https://developer.apple.com/documentation/foundation/ (declaration only, except a one-line abstract for `NSNotification`) |
| [Dl] | https://developer.apple.com/documentation/foundation/nskeyedarchiverdelegate and https://developer.apple.com/documentation/foundation/nskeyedunarchiverdelegate (read to decide the scope) |
| [G-Ar] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Archiving/Articles/archives.html (archived "Archives and Serializations Programming Guide", chapter "Archives": root and conditional objects, naming values, missing keys, coercions, non-keyed methods) |
| [G-Ob] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Archiving/Articles/codingobjects.html (chapter "Encoding and Decoding Objects": `$` keys, substitution, restricting coder support) |
| [G-Ct] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Archiving/Articles/codingctypes.html (chapter "Encoding and Decoding C Data Types") |
| [G-Cr] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Archiving/Articles/creating.html (chapter "Creating and Extracting Archives") |
| [G-Gr] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Archiving/Articles/objectgraphs.html (chapter "Object Graphs") |
| [G-Cp] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Archiving/Articles/compatibility.html (chapter "Forward and Backward Compatibility for Keyed Archives") |
| [G-Sb] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Archiving/Articles/subclassing.html (chapter "Subclassing NSCoder") |

The guide [G-*] was last updated in 2012 and written for Objective-C and OS X; it names the
methods by their Objective-C selectors (`encodeObject:forKey:` is `encode(_:forKey:)` with an
object, `containsValueForKey:` is `containsValue(forKey:)`, `initForWritingWithMutableData:` is
`init(forWritingWith:)`). What it says is taken to hold on iOS only where an Unspecified item
repeats it for the oracle. Several pages name exceptions by their Objective-C names
(`NSRangeException`, `NSInvalidUnarchiveOperationException`, `NSInvalidArgumentException`); in
Swift none of them can be caught.

## Scope

### The declarations

164 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSCoding"`:

- `NSCoding.init(coder:)`, `NSCoding.encode(with:)` [Cg] and
  `NSSecureCoding.supportsSecureCoding` [SC]: the requirements of the two protocols, whose
  entries (`NSCoding`, `NSSecureCoding`) belong to `Foundation/NSNumber`, which declared them as
  names without members (`"membersTranscribed": false`). That flag is removed from the two entries
  now that their members are entries; their area and compile probes stay as they are.
- `NSCoder`, kind `class` [Co]; 56 members: `allowsKeyedCoding`, `containsValue(forKey:)`,
  `decodingFailurePolicy`, `requiresSecureCoding`, `allowedClasses`; the sequential encoders
  `encode(_:)` with an object and with `Data`, `encodeRootObject(_:)`,
  `encodeConditionalObject(_:)`, `encodeBycopyObject(_:)`, `encodeByrefObject(_:)`,
  `encodeBytes(_:length:)`, `encodeValue(ofObjCType:at:)`, `encodeArray(ofObjCType:count:at:)`;
  the keyed encoders `encode(_:forKey:)` with `Bool`, `Double`, `Float`, `Int`, `Int32`, `Int64`
  and an object (seven entries of one name, told apart by declaration), `encodeCInt(_:forKey:)`,
  `encodeBytes(_:length:forKey:)`, `encodeConditionalObject(_:forKey:)`; the sequential decoders
  `decodeObject()`, `decodeData()`, `decodeBytes(withReturnedLength:)`,
  `decodeBytes(withMinimumLength:)`, `decodeValue(ofObjCType:at:)`,
  `decodeValue(ofObjCType:at:size:)`, `decodeArray(ofObjCType:count:at:)`; the keyed decoders
  `decodeBool(forKey:)`, `decodeInteger(forKey:)`, `decodeCInt(forKey:)`, `decodeInt32(forKey:)`,
  `decodeInt64(forKey:)`, `decodeFloat(forKey:)`, `decodeDouble(forKey:)`,
  `decodeObject(forKey:)`, `decodeBytes(forKey:returnedLength:)`,
  `decodeBytes(forKey:minimumLength:)`, `decodePropertyList(forKey:)`; the typed decoders
  `decodeObject(of:forKey:)` (a generic one with one class and one with an array of classes),
  `decodeTopLevelObject()`, `decodeTopLevelObject(forKey:)`, `decodeTopLevelObject(of:forKey:)`
  (two, as for `decodeObject(of:forKey:)`), `decodeArrayOfObjects(ofClass:forKey:)`,
  `decodeArrayOfObjects(ofClasses:forKey:)`, `decodeDictionary(withKeyClass:objectClass:forKey:)`,
  `decodeDictionary(withKeysOfClasses:objectsOfClasses:forKey:)`; `failWithError(_:)`, `error`,
  `systemVersion`, `version(forClassName:)`; and 6 conformances: `CVarArg`,
  `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`,
  `NSObjectProtocol`.
- `NSCoder.DecodingFailurePolicy`, kind `enum` [Pol]; the 2 cases `raiseException`,
  `setErrorAndReturn`; `init(rawValue:)`; `rawValue` recorded as the requirement of
  `RawRepresentable`; and 6 conformances: `BitwiseCopyable`, `Equatable`, `Hashable`,
  `RawRepresentable`, `Sendable`, `SendableMetatype`.
- The five global constants `NSCoderErrorMinimum`, `NSCoderErrorMaximum`,
  `NSCoderReadCorruptError`, `NSCoderValueNotFoundError`, `NSCoderInvalidValueError` (kind
  `property`, `var ...: Int { get }`) [Cst].
- `NSKeyedArchiver`, kind `class` [KA]; 24 members: `init(requiringSecureCoding:)`, `init()`,
  `init(forWritingWith:)`, `init(forWritingWithMutableData:)`,
  `archivedData(withRootObject:requiringSecureCoding:)`, `archivedData(withRootObject:)`,
  `archiveRootObject(_:toFile:)`, `finishEncoding()`, `encodedData`, `outputFormat`,
  `requiresSecureCoding` (with a setter), `encodeEncodable(_:forKey:)`, the overrides
  `encode(_:forKey:)` with `Bool`, `Double`, `Float`, `Int32`, `Int64` and an object,
  `encodeBytes(_:length:forKey:)`, `encodeConditionalObject(_:forKey:)`, and the class and
  instance forms of `setClassName(_:for:)` and `className(for:)` (two entries of each name, told
  apart by `class func`); and 7 conformances: the 6 of `NSCoder` and `SendableMetatype`.
- `NSKeyedUnarchiver`, kind `class` [KU]; 32 members: `init(forReadingFrom:)`,
  `init(forReadingFromData:)`, `init()`, `init(forReadingWith:)`, `init(forReadingWithData:)`,
  `unarchivedObject(ofClass:from:)`, `unarchivedObject(ofClasses:from:)` (one taking
  `Set<AnyHashable>` and returning `Any`, one taking `[AnyClass]` and returning `Any?`),
  `unarchivedArrayOfObjects(ofClass:from:)`, `unarchivedArrayOfObjects(ofClasses:from:)`,
  `unarchivedDictionary(ofKeyClass:objectClass:from:)`,
  `unarchivedDictionary(keysOfClasses:objectsOfClasses:from:)`,
  `unarchiveTopLevelObjectWithData(_:)`, `unarchiveObject(with:)`, `unarchiveObject(withFile:)`,
  `requiresSecureCoding` (with a setter), `decodingFailurePolicy` (with a setter),
  `containsValue(forKey:)`, the overrides `decodeBool(forKey:)`,
  `decodeBytes(forKey:returnedLength:)`, `decodeDouble(forKey:)`, `decodeFloat(forKey:)`,
  `decodeInt32(forKey:)`, `decodeInt64(forKey:)`, `decodeObject(forKey:)`, `finishDecoding()`,
  `decodeDecodable(_:forKey:)`, `decodeTopLevelDecodable(_:forKey:)`, and the class and instance
  forms of `setClass(_:forClassName:)` and `class(forClassName:)`; and the same 7 conformances
  as `NSKeyedArchiver`.
- `NSExceptionName.invalidArchiveOperationException`,
  `NSExceptionName.invalidUnarchiveOperationException` and `NSKeyedArchiveRootObjectKey` [Cst].
- `NSExceptionName.invalidArgumentException`, `NSExceptionName.rangeException` and
  `NSStringFromClass(_:)` [Names]. The oracle accepted the two properties as `NSExceptionName`
  in `compile_NSExceptionName_invalidArgumentException` and `compile_NSExceptionName_rangeException`.
  It accepted the function as `(AnyClass) -> String` in `compile_func_NSStringFromClass`.
- `NSString.init(coder:)`, `NSNumber.init(coder:)`, `NSValue.init(coder:)`,
  `NSError.init(coder:)` [Cls]. `NSNotification.init(coder:)` already has an entry of
  `Foundation/NotificationCenter`; its behavior is taken here (group R).

Each entry names a compile probe under `compileProbe`, as the entries of the earlier areas do;
the probes themselves are the probe author's stage.

### Decisions taken from the pages

- Availability is as each page gives it. From iOS 2.0: the three classes and most of their
  members, the two protocols and their requirements, the exception names and `NSStringFromClass(_:)`. Later:
  `requiresSecureCoding` and `allowedClasses` of `NSCoder` and `requiresSecureCoding` of both
  subclasses and `decodePropertyList(forKey:)` from 6.0; `NSKeyedArchiveRootObjectKey` from 7.0;
  the two generic `decodeObject(of:forKey:)` from 8.0; `decodingFailurePolicy`, the enumeration,
  `failWithError(_:)`, `error`, the four `decodeTopLevelObject` methods, `encodeEncodable`,
  `decodeDecodable`, `decodeTopLevelDecodable`, `unarchiveTopLevelObjectWithData(_:)` and four of
  the five error constants from 9.0; `NSKeyedArchiver.init()` and `encodedData` from 10.0;
  `init(requiringSecureCoding:)`, `archivedData(withRootObject:requiringSecureCoding:)`,
  `init(forReadingFrom:)`, `init(forReadingFromData:)`, the three `unarchivedObject` methods,
  `decodeValue(ofObjCType:at:size:)` and `NSCoderInvalidValueError` from 11.0; the
  `decodeArrayOfObjects`, `decodeDictionary`, `unarchivedArrayOfObjects` and
  `unarchivedDictionary` methods from 14.0; the two `decodeBytes(...minimumLength:)` from 18.4.
- Deprecated as of iOS 12.0: `NSKeyedArchiver.init()`, `init(forWritingWith:)`,
  `init(forWritingWithMutableData:)`, `archivedData(withRootObject:)`,
  `archiveRootObject(_:toFile:)`; `NSKeyedUnarchiver.init()`, `init(forReadingWith:)`,
  `init(forReadingWithData:)`, `unarchiveTopLevelObjectWithData(_:)`, `unarchiveObject(with:)`,
  `unarchiveObject(withFile:)`. Deprecated as of iOS 27.3, later than the oracle's runtime (iOS
  26.2), so not deprecated there: `decodeTopLevelObject()`, `decodeTopLevelObject(forKey:)`,
  `decodeValue(ofObjCType:at:)`. The entries carry `deprecated: true` and `deprecatedAt` as the
  pages give them, as `Foundation/Threading` does for the members deprecated in 27.3.
  `init(forReadingFromData:)` is not marked deprecated.
- The declarations are kept as the pages spell them: `class(forClassName:)` is declared with the
  name in backquotes (K2); the methods the pages mark `@nonobjc` keep the attribute; the three
  generic class-checking decoders constrain their type to `NSObject` and `NSCoding`, and the
  four array and dictionary forms to `NSObject` and `NSSecureCoding` (with `NSCopying` for a key);
  `allowedClasses` is `Set<AnyHashable>?`; `error` is `(any Error)?`; `outputFormat` is
  `PropertyListSerialization.PropertyListFormat`.
- `NSCoder.decodingFailurePolicy` and `requiresSecureCoding` have a getter only on [Com]; the
  two subclasses override them, `NSKeyedUnarchiver` with a setter for both and
  `NSKeyedArchiver` with a setter for `requiresSecureCoding` [KAm], [KUm].
- The declaration of `rawValue` of the enumeration is on no page. The entry records
  `var rawValue: Int { get }` with `requirementOf: RawRepresentable`, the raw type that
  `init?(rawValue: Int)` gives (K4).
- [Co] lists no conformance to `Sendable` for `NSCoder`; [KA] and [KU] list `Sendable` and
  `SendableMetatype` for both subclasses. The oracle's compiler refused both subclasses where
  `Sendable` is required, because the conformance of `NSCoder` to `Sendable` is marked
  unavailable; the entries `NSKeyedArchiver:Sendable` and `NSKeyedUnarchiver:Sendable` are
  therefore removed, as `Foundation/NSString` did for `NSMutableString` (see "What the oracle's
  build refused").
- [Cg] lists `NSNotification`, `DateFormatter` and `NumberFormatter` among the types that conform
  to `NSCoding`, and [SC] does not list them among those that conform to `NSSecureCoding`; it
  lists `NSString`, `NSMutableString`, `NSNumber`, `NSValue`, `NSError`, `NSData`, `NSDate`,
  `NSURL`, `NSArray`, `NSDictionary`, `NSIndexSet`, `NSLocale`, `NSCalendar`, `NSMeasurement`,
  `Unit` and `ISO8601DateFormatter`.

### Not in this area

- The members of [Co] that take a CoreGraphics, UIKit or CoreMedia type: `encode(_:forKey:)` with
  `CGAffineTransform`, `CGPoint`, `CGRect`, `CGSize`, `CGVector`, `NSDirectionalEdgeInsets`,
  `UIEdgeInsets`, `UIOffset`, `CMTime`, `CMTimeRange`, `CMTimeMapping`; the eleven
  `decodeCG...`, `decodeUIEdgeInsets(forKey:)`, `decodeUIOffset(forKey:)`,
  `decodeDirectionalEdgeInsets(forKey:)`, `decodeTime...` methods; and the class methods
  `string(for:)` (eight) and `cgPoint(for:)`, `cgRect(for:)`, `cgSize(for:)`, `cgVector(for:)`,
  `cgAffineTransform(for:)`, `uiEdgeInsets(for:)`, `uiOffset(for:)`,
  `nsDirectionalEdgeInsets(for:)`. They belong to an area of the module that owns the type they
  take (UIKit geometry, CoreMedia); none is an entry.
- The members of [Co] that the pages give for macOS only (no iOS availability): `encode(_:)` and
  `encode(_:forKey:)` with `NSPoint`, `NSRect`, `NSSize`, `decodePoint()`, `decodeRect()`,
  `decodeSize()` and their keyed forms, `encodePropertyList(_:)`, `decodePropertyList()`.
- The delegates: `NSKeyedArchiver.delegate`, `NSKeyedUnarchiver.delegate` and the protocols
  `NSKeyedArchiverDelegate`, `NSKeyedUnarchiverDelegate` [Dl], with the substitutions they allow;
  and the substitution methods of `NSObject` (`classForCoder`, `replacementObject(for:)`,
  `awakeAfter(using:)`) [G-Ob]. They are an area of their own (object substitution during
  coding).
- `NSArchiver`, `NSUnarchiver` (macOS only) and `NSXPCCoder` (XPC), which [Co] lists as
  subclasses.
- `PropertyListSerialization` and its `PropertyListFormat`: used here as a tool, to read the
  property list an archive is and to build malformed archives, and as the type of `outputFormat`.
- The archiving behavior of `DateFormatter`, `NumberFormatter` and `ISO8601DateFormatter`, which
  their own areas probe; here they appear only as classes that do or do not support secure coding.

## Documented behavior

### The protocols

- D1. A class whose instances can be archived adopts `NSCoding`: `encode(with:)` writes the
  object's state to the coder it is given and may be called any number of times;
  `init(coder:)` builds the object from a coder, takes the place of any other initializer, and
  is called once per object [Cg], [G-Ob]. A subclass of a class that adopts `NSCoding` calls the
  superclass's `encode(with:)` first and starts its `init(coder:)` from the superclass's
  `init(coder:)` [G-Ob].
- D2. `NSSecureCoding` refines `NSCoding` for decoding that checks the class of what it decodes
  before it is built [SC]. A class that adopts it returns `true` from the class property
  `supportsSecureCoding` [SC]; a class that overrides `init(coder:)` decodes the objects it holds
  with the class-checking decoders [SC].
- D3. Only objects of classes that conform to `NSCoding` can be written to an archive [G-Ar]. A
  class that conforms but does not support a kind of coder may raise from its coding methods
  [G-Ob].

### The coder

- D4. `NSCoder` is abstract; concrete subclasses implement the parts of its interface for one
  format [G-Sb], [G-Ar]. `allowsKeyedCoding` is `false` for the base class, and a subclass that
  supports keys returns `true`, `NSKeyedArchiver` among them [Com].
- D5. In the base class, `encodeRootObject(_:)`, `encodeConditionalObject(_:)`,
  `encodeBycopyObject(_:)` and `encodeByrefObject(_:)` only call `encode(_:)` with the object
  [Com], [G-Sb]; `encodeConditionalObject(_:forKey:)` only calls `encode(_:forKey:)` [G-Ar].
  `encode(_:)` with an object and `decodeObject()` are defined to call
  `encodeValue(ofObjCType:at:)` and `decodeValue(ofObjCType:at:)` with the type code `@` [Com],
  [G-Sb]. `encodeArray(ofObjCType:count:at:)` and `decodeArray(ofObjCType:count:at:)` call the
  value methods for the whole array [Com]; `decodeBytes(withReturnedLength:)` calls
  `decodeValue(ofObjCType:at:)` [Com]. A subclass that does not support keys must override at
  least the two value methods, `encode(_:)` with data, `decodeData()` and
  `version(forClassName:)`; one that supports keys must also override `allowsKeyedCoding` and
  every keyed method [G-Sb].
- D6. The sequential methods must be decoded in the order they were encoded, each encoder
  matched by its decoder (`encode(_:)` with data by `decodeData()`, `encodeBytes(_:length:)` by
  `decodeBytes(withReturnedLength:)`, the object encoders by `decodeObject()`, the value and array
  methods by theirs) [Com], [KA]. The value and array methods take a type code of exactly one
  type, and must not be used for objects [Com].
- D7. The keyed decoders return what was encoded under the key with the matching encoder:
  `decodeBool(forKey:)` a `Bool`; `decodeInteger(forKey:)`, `decodeCInt(forKey:)`,
  `decodeInt32(forKey:)` and `decodeInt64(forKey:)` a value encoded with `encodeCInt`, or with
  `encode(_:forKey:)` with `Int`, `Int32` or `Int64`; `decodeFloat(forKey:)` and
  `decodeDouble(forKey:)` one encoded with `Float` or `Double`; `decodeObject(forKey:)` an object
  encoded with `encode(_:forKey:)` or `encodeConditionalObject(_:forKey:)`;
  `decodeBytes(forKey:returnedLength:)` the bytes of `encodeBytes(_:length:forKey:)` [Com].
- D8. `decodeObject(of:forKey:)` with one class, on a coder that requires secure coding, fails
  through `failWithError(_:)` when that class does not adopt `NSSecureCoding`, or when the class
  of the archived object is neither it nor one of its subclasses; it returns `nil` when decoding
  fails. On a coder that does not require secure coding it ignores the class and checks nothing
  [Com]. The form with an array of classes accepts an object of any class listed or a subclass of
  one [Com]. The two `decodeTopLevelObject(of:forKey:)` behave the same and throw [Com].
  `decodePropertyList(forKey:)` decodes with the property list classes as the allowed classes
  [Com]. The goldens contradict part of this; see "Where the goldens contradict the pages".
- D9. `requiresSecureCoding` says whether the coder checks the allowed classes and requires every
  object to adopt `NSSecureCoding`; `allowedClasses` is the set it checks against [Com].
- D10. A decode fails when the archive is corrupt or the value missing, when the types do not
  match (an object asked for where a number is stored, an integer decoder on a floating-point
  value or the reverse), or when secure coding is violated (a class that does not adopt
  `NSSecureCoding`, or an archived class that matches none of the classes asked for)
  [Com `decodingfailurepolicy`], [KUm `decodingfailurepolicy`]. The goldens contradict part of this; see "Where the goldens contradict the pages".
- D11. With the policy `raiseException`, a failure raises an exception, which Swift cannot catch
  [Pol], [Com `failwitherror(_:)`]. With `setErrorAndReturn`, the failure is kept as an error,
  and decoding stops: the decode that failed and every later one answer zero or `nil` [Pol],
  [KUm `init(forreadingfrom:)`]. `failWithError(_:)` is meant for `init(coder:)` and for decoding
  only; under `setErrorAndReturn` it sets `error` once per call of a decode method, and calls
  made before the stack returns to that method change nothing [Com]. `error` is always `nil`
  under `raiseException`, and under `setErrorAndReturn` is the first error the decoding met
  [Com]. The goldens contradict part of this; see "Where the goldens contradict the pages".
- D12. `systemVersion` is, while encoding, the current version, and while decoding, the version
  that was current when the archive was made [Com]. `version(forClassName:)` is kept for history
  and gives `NSNotFound` for a class that does not exist; keyed archives do not store class
  versions [Com], [G-Ar].
- D13. `decodeBytes(forKey:minimumLength:)` and `decodeBytes(withMinimumLength:)` fail the whole
  decode through `failWithError(_:)` when the bytes exist but are shorter than the length asked
  for [Com].

### The keyed archiver

- D14. An archiver writes, for each object, its class and its state, into a format that does not
  depend on the architecture; values are named by keys, which need to be unique only within the
  object being encoded, though a subclass's keys can collide with its superclass's [KA], [G-Ar].
  Keys starting with `$` are used by the archiver for itself; a caller's key with that prefix is
  detected and mangled, which only costs time [G-Ar], [G-Ob]. The goldens contradict part of this; see "Where the goldens contradict the pages".
- D15. `init(requiringSecureCoding:)` makes an archiver that requires secure coding or not
  [KAm]. Enabling secure coding does not change the format of the archive: an archive written
  with it can be read without it [KAm]. With `requiresSecureCoding` set, encoding an object of a
  class that does not adopt `NSSecureCoding` raises [KAm `requiressecurecoding`].
- D16. `finishEncoding()` builds the final data; nothing more can be encoded after it [KAm]. The
  guide requires it before the data is read [G-Cr]. Reading `encodedData` before the encoding has
  finished calls `finishEncoding()` and gives the data; an archiver made with
  `init(forWritingWith:)` and a mutable data object has that object as `encodedData` [KAm].
- D17. `outputFormat` offers the XML and the binary property list formats [KAm]; the deprecated
  `init(forWritingWith:)` and `archivedData(withRootObject:)` write the binary format [KAm].
- D18. `archivedData(withRootObject:requiringSecureCoding:)` encodes one object graph into data
  and throws on failure [KAm]. The deprecated `archivedData(withRootObject:)` and
  `archiveRootObject(_:toFile:)` store the root under `NSKeyedArchiveRootObjectKey`, which the
  deprecated `unarchiveObject(with:)` reads back [Cst], [G-Cr]. An archive may hold no object at
  all, only keyed values [G-Cr]; any number of object graphs and values may be encoded at the top
  level [G-Ar].
- D19. An archive keeps the identity of every object in the graph and its relationships: an
  object encoded several times is written once and the other encodings refer to it; references
  that form a cycle are encoded without looping [G-Ar], [G-Gr], [KA `encode(_:forkey:)`]. A
  conditional object (`encodeConditionalObject(_:forKey:)`) is written only if it is also encoded
  unconditionally somewhere in the archive; otherwise every conditional reference decodes to
  `nil`, and if it is, every conditional reference decodes to that one object. The unconditional
  encoding may come after any number of conditional ones [G-Ar], [G-Sb], [Com].
- D20. The class method `setClassName(_:for:)` sets a mapping, for every archiver, from a class
  to the name its instances are written under; the instance method sets one for that archiver,
  which wins over the class's mapping [KAm]. `className(for:)` of the class gives the class's
  mapping, `nil` without one; that of the instance gives only the instance's own mapping, `nil`
  without one, and does not look at the class's [KAm].
- D21. `encodeEncodable(_:forKey:)` stores an `Encodable` value under a key; it throws the error
  of the value when the value fails to encode, and `EncodingError.invalidValue` when the value
  cannot be represented as a property list [KAm].
- D22. The keyed archiver and unarchiver also implement the sequential methods they inherit;
  using them in keyed coding is discouraged [G-Ar].

### The keyed unarchiver

- D23. An unarchiver reads an archive that `NSKeyedArchiver` made [KU]. Each object is a scope of
  its own: inside an object's `init(coder:)`, only the values that object encoded are visible
  [KU], and `containsValue(forKey:)` says whether a value is present for the key in the current
  scope [KUm].
- D24. For a key that is not in the archive, `decodeBool(forKey:)` returns `false`, the integer
  decoders `0`, `decodeFloat(forKey:)` and `decodeDouble(forKey:)` `0.0`,
  `decodeObject(forKey:)` `nil` (also for a key whose value is `nil`), and
  `decodeBytes(forKey:returnedLength:)` a null pointer [KU], [KUm], [G-Ar].
- D25. Every integer decoder reads a value encoded as any integer type, and `decodeFloat` and
  `decodeDouble` read a value encoded as `Float` or `Double`; a `Double` read as `Float` loses
  precision [KU], [KUm], [G-Ar]. A value too large for the type asked for raises a range
  exception (`decodeInt32(forKey:)`, `decodeFloat(forKey:)`, and every coercing decoder), and a
  coercion between incompatible types (an integer read with a floating-point decoder) raises
  `invalidUnarchiveOperationException` [KU], [KUm], [G-Ar].
- D26. The bytes `decodeBytes(forKey:returnedLength:)` returns belong to the unarchiver and live
  as long as it does [KUm].
- D27. `init(forReadingFrom:)` turns on `requiresSecureCoding`, sets `decodingFailurePolicy` to
  `setErrorAndReturn`, and throws when the data is not a valid keyed archive [KUm]. The
  deprecated `init(forReadingWith:)` raises for data that is not an archive, and the deprecated
  `unarchiveObject(with:)` raises `NSInvalidArgumentException` for it [KUm].
  `unarchiveObject(withFile:)` returns `nil` when no file is at the path [KUm].
- D28. Once secure coding is on for an unarchiver, setting `requiresSecureCoding` to `false`
  raises; with it on, decoding a class that does not adopt `NSSecureCoding` raises (under the
  policy that raises) [KUm `requiressecurecoding`].
- D29. `finishDecoding()` ends the decoding; after it nothing more can be decoded [KUm]. The guide
  calls it before the unarchiver is released [G-Cr].
- D30. `unarchivedObject(ofClass:from:)` and both `unarchivedObject(ofClasses:from:)` decode the
  root of an archive as one of the classes given; they report an error for data that is not a
  valid keyed archive, and use the error-returning policy, under which a failed decode answers
  `nil` [KUm]. `unarchiveTopLevelObjectWithData(_:)` decodes the root without a class check and
  throws for data that is not a valid keyed archive [KUm]. The goldens contradict part of this; see "Where the goldens contradict the pages".
- D31. The class method `setClass(_:forClassName:)` sets a mapping, for every unarchiver, from an
  archived class name to the class to build; the instance method sets one for that unarchiver,
  which wins over the class's mapping [KUm]. `class(forClassName:)` of the class gives the class's
  mapping and of the instance only the instance's own, `nil` without one [KUm].
- D32. `decodeTopLevelDecodable(_:forKey:)` throws `DecodingError.dataCorrupted` when the stored
  value is not a valid property list, and the value's own error when the value fails to decode
  [KUm].

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- **Archives as values.** An archive is `Data`. A probe never records its bytes whole. It reads
  the archive with `PropertyListSerialization.propertyList(from:options:format:)` and records,
  as the item says: the format it reports (as the name of the case, found with a `switch`), the
  keys of the top-level dictionary sorted, the values under `$archiver` and `$version`, the keys
  of the dictionary under `$top` sorted, the number of elements of `$objects`, and the elements
  of `$objects` that are strings, in order. It never records an element that is not a string, a
  number, a boolean, or an array or dictionary of these: the references inside an archive come
  out of `PropertyListSerialization` as objects of a class no page documents, and are read only
  as "not one of the recorded kinds". The first bytes of an archive are recorded only as a
  string decoded from at most the first eight bytes, where the item asks about the format.
- **Malformed archives.** A probe builds bad input from constants: an empty `Data`, the bytes of
  a short ASCII string, a property list that is not an archive (from
  `PropertyListSerialization.data(fromPropertyList:format:options:)` of a dictionary of its own),
  a real archive with one top-level value replaced (`$archiver`, `$version`, `$top`), and a real
  archive cut to half its length. The archive it alters is one it made in the same probe.
- **Errors.** An error is recorded as the `domain` and `code` of `error as NSError`, never its
  description or `localizedDescription`, except where an item asks for its text ("Error text"
  under S10); where an item asks for the keys of `userInfo`, they are recorded sorted. Whether a call threw is recorded as a `Bool` under its own key, before anything
  that depends on the result.
- **Numbers.** `Int`, `Int32`, `Int64` and `UInt32` are recorded as integers, except values
  beyond 2^53 in magnitude (`Int64.max`, `Int64.min`), which are recorded as their decimal text.
  `Float` is recorded as `Double(value)`. A value that may be NaN, infinite or negative zero is
  recorded as a string the probe builds (`"nan"`, `"inf"`, `"-inf"`, `"-0"`, otherwise the
  decimal text of `Double(value)`), or with the default kind, which writes it as a string.
- **Bytes.** Bytes returned through a pointer are copied at once into a `[UInt8]` (with the length
  returned by reference) and the array is recorded; a null pointer is recorded as `nil`. Every
  buffer passed to an encoder is the probe's own array, alive for the call.
- **Objects.** Decoded objects are recorded through public properties only: a string as its
  `String` and, where the item says, its UTF-16 code units; a number as the value and its
  `objCType` (as a `String` made with `String(cString:)`); an error as domain, code and the
  `userInfo` entries the item names; a date as `timeIntervalSinceReferenceDate`; data as its
  bytes; a URL as `absoluteString`, `relativeString` and whether `baseURL` is `nil`. The class of
  a decoded object is recorded only through `isKind(of:)` or `is` with a public class the probe
  names, never through its name or `type(of:)`, which give private class names.
- **Identity.** Objects are compared with `===` on `AnyObject`. Every object whose identity
  matters is kept in a constant until the end of the probe (`nashi-probe-author.md` R67). Identity
  is asked of objects of the probe's own classes and of `NSMutableString` and `NSMutableArray` only;
  the identity of decoded immutable strings and numbers is not recorded, except where an item asks
  for it by name.
- **The probe's own classes.** A probe that needs a class of its own declares a `final class`
  that inherits from `NSObject` and adopts `NSSecureCoding` (with `static var
  supportsSecureCoding: Bool { true }`) or only `NSCoding`, as the item says, whose
  `init?(coder:)` and `encode(with:)` use only the documented coder methods. Its name in an
  archive contains the name of the module it was built in, which differs between the two
  platforms: a probe never records the name under which such a class is archived, nor any
  `$classname` of it, and where an archive must carry a fixed name for it, the item sets one
  with the instance method `setClassName(_:for:)` of its archiver.
- **Process-wide state.** The class methods `NSKeyedArchiver.setClassName(_:for:)` and
  `NSKeyedUnarchiver.setClass(_:forClassName:)` change every archiver and unarchiver of the
  process. A probe that calls them uses names made from its own id, maps only classes of its
  own, and sets each mapping back to `nil` before it returns; no other probe records what
  `className(for:)` or `class(forClassName:)` of the class answers except for a name or a class
  of its own.
- **Bridged Swift values.** A Swift value passed where the API takes `Any` (`String`, `Int`,
  `Double`, `Bool`, `[Int]`, `[String: Int]`, `Date`, `Data`, `URL`, `IndexSet`) is converted to
  its Foundation class by the language. Items that use them say so; items about a class pass an
  instance of that class made with its initializer.
- **Errors of the probe's own type.** A Swift error type of the probe adopts `CustomNSError` with
  a constant `errorDomain` and `errorCode`, so that its domain does not contain the module name.
- **May end the process.** Items so marked can raise an Objective-C exception, which Swift cannot
  catch, or trap. Each is alone in its probe, records every other value before the call in
  question, and is handled by `nashi-probe-author.md` R64 if it ends the process. A probe that sets
  the policy `setErrorAndReturn` on an unarchiver made with a deprecated initializer sets it before
  its first decode.
- **Building on Linux.** A baseline probe is built on Linux against the toolchain's Foundation.
  Members that module may lack or spell differently (the `@nonobjc` decoders, the two
  `...minimumLength:` decoders, `NSCoder.DecodingFailurePolicy`, the CoreGraphics forms) are found
  with `harness/build-request`, not from this memo. `@objc(Name)` is not available there, so no
  probe uses it.

## What the oracle's build refused

The oracle's first build of this area (PROMPT.md §7.2 step 1) refused these spellings. Each is a
fact of the compiler, not of the pages, and the compiler decides what source can use
(PROMPT.md §7.5).

- `init(forWritingWithMutableData:)` of `NSKeyedArchiver` and `init(forReadingFromData:)` and
  `init(forReadingWithData:)` of `NSKeyedUnarchiver`: each is refused as obsoleted in Swift 3 and
  renamed to `init(forWritingWith:)`, `init(forReadingFrom:)` and `init(forReadingWith:)`, which
  have entries of their own. The three entries carry `null` availability for every platform,
  `"deprecated": false`, and no compile probe, the form `Foundation/NSNumber` uses for its 13
  labelled initializers; no probe calls them.
- `NSKeyedArchiver` and `NSKeyedUnarchiver` where `Sendable` is required: refused, the
  conformance of `NSCoder` to `Sendable` being unavailable. The two entries are removed and no
  probe requires the conformance; `SendableMetatype` builds for both.
- A call of `encodeCInt(_:forKey:)` or `decodeCInt(forKey:)` on a receiver whose static type is
  `NSKeyedArchiver` or `NSKeyedUnarchiver`: refused as unavailable in Swift, naming
  `encodeInt32(_:forKey:)` and `decodeInt32(forKey:)` instead. The unbound references
  `NSCoder.encodeCInt(_:forKey:)` and `NSCoder.decodeCInt(forKey:)` assigned to a function type
  build (the goldens of their compile probes), so the entries keep their declarations. A call
  through a receiver whose static type is `NSCoder` was not tried; item P12 asks for it, and P1,
  P3 and P5 no longer name the two methods.

## Unspecified by the pages and answers from public probes

### K: what the compiler decides

- K1. Whether `NSCoder()` builds and creates an instance (no page lists an initializer; `NSObject`
  gives `init()`); if it does, `allowsKeyedCoding` of it (`false` by D4) is read in item X1.
  Observed in `k1_nscoder_init`. The instance is an NSCoder and is not a keyed archiver.
- K2. Whether `NSKeyedUnarchiver.class(forClassName:)` and the instance method build with the
  name written bare after the dot, or need backquotes (`` u.`class`(forClassName:) ``); the
  compile probe uses the spelling that builds, and the diagnostic of the other is not a value.
  Observed in `k2_class_for_classname_backquoted`, `k2_class_for_classname_bare`. Both spellings
  build. Both lookups give nil before a mapping is set.
- K3. Whether `NSKeyedArchiver()` (deprecated in 12.0) still builds against the oracle's SDK, and
  whether the deprecated methods of both classes and the three members deprecated in 27.3 build;
  a warning does not stop a build, so the item is kept for a diagnostic that says otherwise.
  Observed in `k3_deprecated_ios12`, `k3_deprecated_ios27_3`. The nine older references and the
  three references deprecated in 27.3 all build.
- K4. Whether `NSCoder.DecodingFailurePolicy.raiseException.rawValue` is accepted as `Int`.
  Observed in `k4_rawvalue_int`. Int is accepted and the value is 0.
- K5. Whether `NSNotification.self is NSSecureCoding.Type`, `DateFormatter.self is
  NSSecureCoding.Type` and `NumberFormatter.self is NSSecureCoding.Type` (each a `Bool`) build
  and are `false`, and the same test is `true` for `NSString`, `NSMutableString`, `NSNumber`,
  `NSValue`, `NSError`, `NSData`, `NSDate`, `NSURL`, `NSArray`, `NSDictionary`, `NSLocale`,
  `NSCalendar`, `NSMeasurement` and `ISO8601DateFormatter`; and for each of the latter,
  `supportsSecureCoding` read through the cast (`(cls as! NSSecureCoding.Type)
  .supportsSecureCoding`), which the pages do not give: `true`, or `false` for some class.
  Observed in `k5_not_secure_coding`, `k5_secure_coding_types`, `k5_supports_secure_coding`. The
  three former tests are false. All the latter classes pass the type test and report true.

### C: constants

- C1. The values of `NSCoderErrorMinimum`, `NSCoderErrorMaximum`, `NSCoderReadCorruptError`,
  `NSCoderValueNotFoundError` and `NSCoderInvalidValueError` (five integers), and whether each of
  the last three lies between the first two (three `Bool`s).
  Observed in `c1_error_code_ranges`, `c1_error_code_values`. The bounds are 4864 and 4991
  inclusive. Corrupt, missing and invalid are 4864, 4865 and 4866 respectively.
- C2. `rawValue` of `invalidArchiveOperationException` and of
  `invalidUnarchiveOperationException` (two strings), and the value of
  `NSKeyedArchiveRootObjectKey` (a string).
  Observed in `c2_exception_name_rawvalue`, `c2_exception_names`, `c2_exception_names_differ`,
  `c2_root_object_key`. The strings are `NSInvalidArchiveOperationException`,
  `NSInvalidUnarchiveOperationException` and `root`, respectively. Both names round-trip by raw
  value. In `c2_exception_names_differ` the two archiving names compare unequal. The archive
  name also differs from `invalidArgumentException` and the unarchive name from `rangeException`.
- C3. `rawValue` of `raiseException` and of `setErrorAndReturn`; `init(rawValue:)` with each of
  them (the case it gives, by name), and with `2` and with `-1` (`nil`, or a case).
  Observed in `c3_init_rawvalue_cases`, `c3_init_rawvalue_outside`, `c3_raw_values`. Raise is 0 and
  return is 1. Both reconstruct their cases. Raw values 2 and −1 survive.

### A: archivers and the archive

- A1. A new archiver from `init(requiringSecureCoding: true)` and one from `false`: for each,
  `requiresSecureCoding`, `allowsKeyedCoding`, `outputFormat` (by case name),
  `decodingFailurePolicy` (by case name), `allowedClasses` (`nil`, or the sorted names of the
  public classes in it, by `NSStringFromClass` of each element that is a class), `error` (`nil`
  or not), `systemVersion` (a number), and `className(for: NSString.self)` of the instance (`nil`
  by D20).
  Observed in `a1_secure_false_coder_state`, `a1_secure_false_settings`,
  `a1_secure_true_coder_state`, `a1_secure_true_settings`. Both accept keys, respect the requested
  security setting and default to binary, raiseException and version 2000. The allowed classes,
  error and string class mapping are nil.
- A2. The same readings for a deprecated `NSKeyedArchiver()` and for
  `init(forWritingWith: NSMutableData())` (the defaults the pages do not give for them), and
  after `requiresSecureCoding = true` on the one from `init()`, the value read back. And an
  archiver from `init(forWritingWith:)` of a new `NSMutableData`, after `encode(1, forKey: "n")`
  and `finishEncoding()`: whether the mutable data was written (length greater than zero), whether
  it equals `encodedData` (D16), and the format `PropertyListSerialization` reports of it (D17).
  Observed in `a2_forwritingwith_coder_state`, `a2_forwritingwith_encodes`,
  `a2_forwritingwith_settings`, `a2_init_coder_state`, `a2_init_set_secure`, `a2_init_settings`.
  Both match A1 with security off. It can be enabled. The mutable destination receives the same
  nonempty binary data as encodedData.
- A3. `encodedData` of an archiver from `init(requiringSecureCoding: false)` to which nothing was
  encoded: its property list (format, sorted top-level keys, `$archiver`, `$version`, sorted
  `$top` keys, the count of `$objects`, its string elements), recorded as "Archives as values"
  says; and whether an unarchiver from `init(forReadingFrom:)` accepts it (no throw) and
  `containsValue(forKey: "a")` of it (`false`).
  Observed in `a3_empty_archive_plist`, `a3_empty_archive_readable`. The empty binary archive opens.
  Its four fields are `$archiver` (NSKeyedArchiver), `$version` (100000), `$objects` (one string,
  `$null`) and `$top` (no keys).
- A4. An archiver with `encode(7, forKey: "n")` (as `Int`) and `encode("s" as NSString, forKey:
  "o")`, then `finishEncoding()`, then `encodedData`: the property list as in A3, which shows
  where a keyed integer and a keyed object are put (whether `$top` has the keys `n` and `o`,
  whether the integer is stored in `$top` itself, what `$objects` holds).
  Observed in `a4_int_and_object_plist`. The top contains keys n and o. The integer is inline. The
  object field casts to neither number nor string. The string s follows $null in the two-element
  object table.
- A5. The archive of A4 made with `outputFormat = .xml` set before the first encode: the first
  five bytes as text (`<?xml` or another prefix), the format `PropertyListSerialization` reports,
  and whether an unarchiver reads `n` back as 7. The binary archive of A4: its first eight bytes
  as text.
  Observed in `a5_binary_prefix`, `a5_xml_prefix_format`, `a5_xml_readback`. The prefixes are
  `bplist00` and `<?xml`. The XML archive reads as XML and its integer is 7.
- A6. `outputFormat = .openStep` set on an archiver, then the value read back (by case name),
  then `encode(1, forKey: "n")` and `encodedData`: whether data is produced (its length greater
  than zero) and the format `PropertyListSerialization` reports. May end the process.
  Observed in `a6_set_binary`. Switching back to binary writes binary. See “Ended the process” for
  OpenStep.
- A7. `encodedData` read twice from the archiver of A4 without `finishEncoding()` (D16): whether
  the two values are equal, and whether the second read and an explicit `finishEncoding()` after
  it change the data (equal or not).
  Observed in `a7_encodeddata_twice`. Both reads agree with the nonempty data after finishing.
- A8. `archivedData(withRootObject: "abc" as NSString, requiringSecureCoding: true)`: the
  property list as in A3, which shows the key of the root (whether `$top` holds exactly the key
  `root`, and whether that equals `NSKeyedArchiveRootObjectKey`), and the string elements of
  `$objects`. The same for the deprecated `archivedData(withRootObject:)` with the same object,
  and whether the two archives are equal bytes.
  Observed in `a8_deprecated_root_key_plist`, `a8_root_key_plist`, `a8_unarchive_object_with`. The
  root string follows $null. The sole top key is root. Both writers agree byte for byte and the
  legacy reader returns the string.
- A9. An archiver from `init(requiringSecureCoding: true)` and one from `false`, each encoding
  the same `NSString` under the same key: whether the two archives are equal bytes (D15 says the
  format is the same).
  Observed in `a9_secure_same_bytes`. The two archives have equal bytes.
- A10. The archiver of A4 after `finishEncoding()`: `systemVersion`, and `encodedData` read again
  equals the data of the first read (a `Bool`).
  Observed in `a10_after_finish`. The version stays 2000 and rereading returns equal data.

### P: keyed primitives

- P1. Round trips through an archiver from `init(requiringSecureCoding: true)` and an unarchiver
  from `init(forReadingFrom:)`, each value under its own key, read back with the decoder of its
  own type: `Bool` `true` and `false`; `Int` 0, 1, -1, `Int.max`, `Int.min`; `Int32` `Int32.max`,
  `Int32.min`; `Int64` `Int64.max`, `Int64.min`; `Float` 1.5, -0.0,
  `Float.greatestFiniteMagnitude`, `Float.leastNonzeroMagnitude`; `Double` 0.1, -0.0,
  `Double.greatestFiniteMagnitude`, `Double.leastNonzeroMagnitude`. The answers: every value
  exactly, or a value changed by the format.
  Observed in `p1_bool`, `p1_double`, `p1_float`, `p1_int`, `p1_int32`, `p1_int64`. All the values
  in this item round-trip, including both integer bounds, negative floating zero and the least
  positive subnormals.
- P2. Non-finite values: `Double.nan`, `Double.infinity`, `-Double.infinity`, `Float.nan`,
  `Float.infinity`, each encoded with its own type and read back with the same decoder (as the
  strings of "Numbers"): kept, or turned into another value.
  Observed in `p2_double_nonfinite`, `p2_float_nonfinite`. NaN and both signs of double infinity
  survive, as do float NaN and positive infinity.
- P3. Integer coercions (D25): `Int64(5)` read with `decodeInteger`, `decodeInt32` and
  `decodeInt64`; `Int32(-5)` read with `decodeInt64` and `decodeInteger`; `Int.max` read with
  `decodeInt64` (as text). The `decodeCInt` and `encodeCInt` cases are item P12.
  Observed in `p3_int64_narrower`, `p3_wider`. Narrowing 5 succeeds. The wider reads preserve −5 and
  Int.max.
- P4. Floating coercions: `Float(0.1)` read with `decodeDouble` (the `Double` recorded, which
  shows whether it is `Double(Float(0.1))` or `0.1`); `Double(0.1)` read with `decodeFloat`
  (recorded as `Double(Float)`); `Double(1e30)` read with `decodeFloat`.
  Observed in `p4_double_as_float`, `p4_float_as_double`. The wider read gives the exact widened
  float. Both narrower reads agree with conversion to Float.
- P5. Missing keys (D24), on an unarchiver whose archive holds only `encode(1, forKey: "x")`: the
  six keyed value decoders other than `decodeCInt` with key `"absent"` (values), `decodeObject(forKey: "absent")` (`nil`),
  `decodeBytes(forKey: "absent", returnedLength:)` (`nil`, and the length written, which the page
  does not give: recorded after the length variable was set to 99 before the call), and
  `containsValue(forKey:)` for `"x"` and `"absent"`.
  Observed in `p5_contains_value`, `p5_missing_object_bytes`, `p5_missing_values`. The present key
  is found and an absent one is not. Missing values give false, zero, nil objects and nil bytes with
  length zero and no error.
- P6. `Bool` against integers, which the coercion rules do not name: `encode(true, forKey: "b")`
  read with `decodeInteger(forKey:)`, and `encode(2, forKey: "i")` (an `Int`) read with
  `decodeBool(forKey:)`, on an unarchiver from `init(forReadingFrom:)`: each value, and `error`
  afterwards (`nil`, or domain and code). May end the process.
  Observed in `p6_bool_as_integer`, `p6_integer_as_bool`. Both directions fail with 4864, answering
  zero or false.
- P7. Incompatible coercions under the error-returning policy: on an unarchiver from
  `init(forReadingFrom:)` (policy `setErrorAndReturn`, D27), `decodeDouble(forKey:)` of a key
  encoded as `Int` 3, then `decodeInteger(forKey:)` of a second key encoded as `Int` 4: the two
  values, and `error` after each (`nil`, or domain and code). D25 says the first raises and D10
  lists it as a decode failure, which D11 turns into an error under this policy. May end the
  process.
  Observed in `p7_integer_as_double`. The incompatible read returns zero with 4864. The next read is
  zero with the same error.
- P8. Out of range under the error-returning policy: as P7, with `Int64(Int64(Int32.max) + 1)`
  read with `decodeInt32(forKey:)` and `Double(1e300)` read with `decodeFloat(forKey:)`, each in
  a probe of its own: the value, `error` (domain and code), and a following `decodeInteger` of a
  key holding 4. May end the process.
  Observed in `p8_double_as_float`, `p8_int64_as_int32`. Contrary to D11, the overflowing read
  itself returns the converted value (Int32.min or positive infinity). Error 4864 then stops later
  reads.
- P9. The same key encoded twice in one scope (`encode(1, forKey: "k")`, then `encode(2, forKey:
  "k")`): `decodeInteger(forKey: "k")` (1, 2, or another answer), and the count of keys of `$top`.
  The same with an `Int` and then a `Bool` under one key: `decodeBool` and `decodeInteger` of it.
  Observed in `p9_duplicate_int`, `p9_int_then_bool`. The last value wins in one field. Reading the
  replacement boolean as an integer gives zero and 4864.
- P10. Keys of unusual form, each encoding an `Int` and read back: the empty string, `"$x"`,
  `"$"`, `"$version"`, `"root"`, `"a.b"`, `"é"` (one precomposed scalar) and `"e\u{301}"`
  (decomposed): the value read back with the same key, `containsValue` for it, and, for the
  first four, the sorted keys of `$top` (which show how a `$` key is mangled, D14). Also
  `decodeInteger(forKey: "é")` of the archive that holds only the decomposed key (0 or the
  value: whether keys are compared by scalars or by canonical equivalence).
  Observed in `p10_decomposed_lookup`, `p10_dollar_keys_top`, `p10_unusual_keys`. Empty, dotted,
  root and accented keys read back. Canonically equivalent spellings do not match. See the
  dollar-key results under “Where the goldens contradict the pages”.
- P11. `containsValue(forKey:)` for a key encoded with `encode(nil as Any?, forKey:)`: `true` or
  `false`; `decodeObject(forKey:)` of it (`nil` by D24).
  Observed in `p11_nil_object`. The key exists. Its value is nil with no error.
- P12. `encodeCInt(_:forKey:)` and `decodeCInt(forKey:)` called through a receiver whose static
  type is `NSCoder` (`let c: NSCoder = archiver`, as inside `encode(with:)` and `init(coder:)`),
  which the oracle's build has not been asked to accept (see "What the oracle's build refused"):
  whether the call builds (a build refusal is the answer, PROMPT.md §7.2 step 1), and if it does,
  `c.encodeCInt(123, forKey: "c")` on an archiver from `init(requiringSecureCoding: true)` read
  back by `(unarchiver as NSCoder).decodeCInt(forKey: "c")` (123), `c.encodeCInt(-7, forKey:
  "n")` read with `decodeInt64(forKey:)` (-7 by D25), `Int64(5)` read with `decodeCInt` (5 by
  D25), and `decodeCInt(forKey: "absent")` (0 by D24), each in a probe of its own.
  Unspecified: confirm with a probe. No golden records any of these calls. The open answers
  differ as follows: a build refusal naming the `Int32` methods, as the concrete receivers get
  (the probe then records nothing and the diagnostic is the answer); a build whose calls give
  exactly 123, -7, 5 and 0; or a build where some call gives another value or ends the process.
  For a holdout twin, use other values with the same signs, for example 77, -3 and `Int64(9)`.
  The carrier's choice until then: through the base type the two methods behave as
  `encodeInt32(_:forKey:)` and `decodeInt32(forKey:)`.

### B: bytes

- B1. `encodeBytes(_:length:forKey:)` of the bytes `[0, 1, 255]` and then
  `decodeBytes(forKey:returnedLength:)`: the bytes and the length.
  Observed in `b1_bytes_round_trip`. The length is 3 and all three bytes survive.
- B2. `encodeBytes(nil, length: 0, forKey: "e")` and `encodeBytes(p, length: 0, forKey: "z")`
  with `p` pointing to a one-byte array: `containsValue` for both, and what
  `decodeBytes(forKey:returnedLength:)` returns for each (`nil`, or a pointer with length 0).
  Observed in `b2_empty_bytes`. Both keys exist and have length zero. Only the nil input gives a nil
  pointer.
- B3. `decodeBytes(forKey:minimumLength:)` (iOS 18.4) on the bytes of B1 with minimum 3 (the
  bytes), with minimum 4 (`nil` by D13, and `error`: domain and code), and, on another
  unarchiver, with minimum 0 for the missing key (`nil`), then `error` (`nil` or not: whether a
  missing key is a failure). On an unarchiver from `init(forReadingFrom:)`.
  Observed in `b3_minimum_length_enough`, `b3_minimum_length_missing`, `b3_minimum_length_short`.
  The equal minimum succeeds. Absence gives nil without error. A short buffer gives nil and 4864.
- B4. After the failure of B3 (minimum 4), `decodeInteger(forKey:)` of a key holding 5 and
  `decodeBytes(forKey:returnedLength:)` of B1's key: 0 and `nil` by D11, or the values.
  Observed in `b4_after_minimum_failure`. Subsequent reads give zero and nil.
- B5. `decodeBytes(forKey:returnedLength:)` with a `nil` length pointer: whether the call returns
  a non-null pointer, and its first byte.
  Observed in `b5_nil_length_pointer`. A nil length pointer still returns the bytes.
- B6. The same bytes read twice with `decodeBytes(forKey:returnedLength:)`: whether the two
  pointers are equal (a `Bool`).
  Observed in `b6_pointer_stable`. Both pointers are nonnull and equal.

### O: objects and graphs

- O1. A root `NSMutableArray` holding the same `NSMutableString` twice, archived with
  `archivedData(withRootObject:requiringSecureCoding: true)` and read with
  `unarchivedObject(ofClasses: [NSArray.self, NSString.self], from:)`: whether the two decoded
  elements are `===` (D19), whether each is a `NSMutableString`, and the string elements of
  `$objects` (the string once or twice).
  Observed in `o1_classes_set_form`, `o1_shared_string_identity`, `o1_shared_string_objects`. Both
  references are identical and mutable. The set-of-classes overload also preserves identity. Five
  objects include only one top-level string, $null.
- O2. A root `NSMutableArray` holding two distinct `NSMutableString`s of equal contents: whether
  the decoded elements are `===` (whether the archiver merges equal objects), and the count of
  string elements of `$objects`.
  Observed in `o2_equal_distinct_strings`. Equal distinct mutable strings remain distinct. The table
  contains six objects.
- O3. A class of the probe's own, `Node`, adopting `NSSecureCoding`, with a `name: String` and an
  optional `next: Node?` encoded under `"next"` with `encode(_:forKey:)`: a node whose `next` is
  itself, round-tripped with `unarchivedObject(ofClass: Node.self, from:)`: whether the result is
  non-`nil`, its name, and whether `result.next === result` (D19). Two nodes pointing at each
  other: whether `a.next!.next === a`.
  Observed in `o3_self_cycle`, `o3_two_cycle`. Both a self-reference and a two-node cycle return to
  the same root.
- O4. Conditional objects (D19), on `Holder`, a class of the probe's own whose `encode(with:)`
  writes `strong` with `encode(_:forKey:)` and `weak` with `encodeConditionalObject(_:forKey:)`:
  (a) `weak` set to a `Node` not encoded elsewhere: `weak` decodes to `nil`; (b) `weak` and
  `strong` the same `Node`: both decode non-`nil` and `===`; (c) as (b) with `encode(with:)`
  writing the conditional reference before the unconditional one: the same answers.
  Observed in `o4_conditional_absent`, `o4_conditional_first`, `o4_conditional_present`. The
  conditional link is nil if it has no unconditional encoding. Otherwise both links are identical in
  either order.
- O5. `init(coder:)` of a probe class that returns `nil` (a failable initializer that fails when
  a key is missing), as the root of `unarchivedObject(ofClass:from:)`: whether the call threw
  (and the error's domain and code) or returned `nil`; and, as an element of an array root read
  with `unarchivedObject(ofClasses:from:)`, whether the array decodes with one element fewer,
  with `NSNull`, or fails.
  Observed in `o5_failing_element`, `o5_failing_root`. A nil initializer throws 4865 for both a root
  and an array element.
- O6. Scope (D23): inside `init(coder:)` of a `Node` that is the value of the top-level key
  `"node"`, `containsValue(forKey: "top")` for the top-level key `"top"` encoded beside it
  (`false` by D23) and `containsValue(forKey: "name")` (`true`); each recorded through a static
  log of the probe, reset at its start.
  Observed in `o6_scope`. The initializer sees its own name field and cannot see the outer key.
- O7. `encode(with:)` counts (D1 says it may be called any number of times): for a `Node`
  encoded under two keys of one archiver, the number of times its `encode(with:)` ran (1 or 2),
  and for one root decoded, the number of times `init(coder:)` ran (1), each counted in a static
  of the probe reset at its start.
  Observed in `o7_encode_count`, `o7_init_count`. Shared references cause one encode and one
  initialization. Both reads are identical.
- O8. A root that is an object of a class not conforming to `NSCoding` (a plain `NSObject()`),
  through `archivedData(withRootObject:requiringSecureCoding: false)`: whether it threw (with
  domain and code) or returned data. May end the process.
  Observed in `o8_non_coding_root`. The one-call writer throws 4866 for the noncoding root.
- O9. A root `Node` that adopts only `NSCoding` (a second probe class, `PlainNode`), through
  `archivedData(withRootObject:requiringSecureCoding: true)`: whether it threw (domain and code)
  or returned data (D15 says an archiver that requires secure coding raises for such a class; the
  class method throws). May end the process.
  Observed in `o9_plain_node_secure`. The secure one-call writer throws 4866 for the plain coding
  class.

### U: the sequential methods on keyed coders

- U1. On an archiver from `init(requiringSecureCoding: false)`: `encode("x" as NSString)`
  (sequential), `encode(Data([1, 2]))`, then `encode(9, forKey: "k")`; the sorted keys of `$top`
  (which show the keys the sequential values got, D22); then, on an unarchiver from
  `init(forReadingFrom:)` with `requiresSecureCoding` left on, `decodeObject()` (as `String`),
  `decodeData()` (its bytes) and `decodeInteger(forKey: "k")`. May end the process.
  Observed in `u1_data_two_values`, `u1_sequential_decode`, `u1_sequential_top_keys`. Sequential
  keys are $0 and $1 beside k. The string, both data values (including empty data) and the keyed
  integer survive.
- U2. `encodeValue(ofObjCType: "i", at:)` of an `Int32` 42 and `encodeValue(ofObjCType: "d",
  at:)` of a `Double` 2.5, then `decodeValue(ofObjCType:at:size:)` of each in order: the values
  read back, and the sorted keys of `$top`. May end the process.
  Observed in `u2_value_decode`, `u2_value_top_keys`. The keys are $0 and $1. The sized reads return
  42 and 2.5.
- U3. `encodeArray(ofObjCType: "i", count: 3, at:)` of `[1, 2, 3]` as `Int32` and
  `decodeArray(ofObjCType: "i", count: 3, at:)`: the three values; and the same with the type
  code `d` and two `Double`s (`[1.5, 2.5]`, read back as the two values), in a probe of its own
  and a holdout sibling with other values, since the pair that ran first was quarantined and
  discarded with no golden. The count passed is never larger than the array the probe
  supplies. May end the process.
  Observed in `u3_array_count_one`, `u3_array_round_trip`. Integer arrays of lengths one and three
  round-trip. A following object is readable. The double array remains unobserved.
  Unspecified: confirm with a probe. For `d` with `[1.5, 2.5]` and count 2, the possible
  answers are both values exactly, values changed by the format, or an ended process (see
  "Ended the process", U3, for the bound that count 1 and count 3 of `i` give). Record each value
  as a `Double`, and record whether it equals the input bit for bit. The holdout twin uses
  values of its own, for example `[-0.25, 1e300]`.
- U4. `encodeBytes(_:length:)` of `[7, 8, 9]` and `decodeBytes(withReturnedLength:)`: the bytes
  and the length; and `decodeBytes(withMinimumLength: 4)` (iOS 18.4) of the same encoding in a
  second archive: `nil` and `error` by D13, or the bytes. May end the process.
  Observed in `u4_bytes_round_trip`, `u4_minimum_length`. Three bytes survive with length three. A
  minimum of four gives nil and 4864.
- U5. `encodeRootObject(_:)`, `encodeBycopyObject(_:)`, `encodeByrefObject(_:)` and
  `encodeConditionalObject(_:)`, each with its own `NSString`, the last also encoded
  unconditionally before it, then `decodeObject()` four times: the four strings (or `nil` for
  any), read by an unarchiver from the deprecated `init(forReadingWith:)` (secure coding off,
  S6) with `setErrorAndReturn` set before the first decode, and `error` afterwards, so that a
  secure-coding failure of the first decode does not hide what the forwarders wrote (D11). And a
  sequential conditional object not encoded elsewhere: `nil` or the object.
  In `u5_object_encoders` all five sequential reads preserve the strings in order. In
  `u5_forwarders_identity` the root, by-copy and by-reference calls on the same mutable string
  produce three references to one decoded object with no error. In `u5_conditional_absent` an
  unresolved conditional reads as nil and the next read returns the following string.
- U6. `decodeObject()` past the last sequential value (one value encoded, two decoded): the
  second result (`nil` or not) and `error` (`nil`, or domain and code). May end the process.
  Observed in `u6_data_past_end`, `u6_past_end`. Past the end both object and data return nil
  without error.
- U7. `decodeTopLevelObject()` (the sequential form, which throws): on an archiver from
  `init(requiringSecureCoding: false)`, `encode("x" as NSString as Any?)` (sequential), read by an
  unarchiver from the deprecated `init(forReadingWith:)` (secure coding off, S6) with
  `setErrorAndReturn` set before the first decode: the first `decodeTopLevelObject()` (the string
  `"x"`, or `nil`, or a throw with domain and code); a second `decodeTopLevelObject()` past the
  last value (`nil` without a throw, or a throw with domain and code) and `error` afterwards; and
  the first call on an unarchiver from `init(forReadingFrom:)` with secure coding left on (the
  string, or a throw: whether the keyless form is allowed under secure coding, S5). Each case in a
  probe of its own. May end the process.
  Unspecified: confirm with a probe. No golden records the keyless form, and no public probe of
  the area calls it. The probes record three things for each case: whether the call threw, the
  domain and code of the throw, and the value as a `String` or `nil`. The first case tells the
  string apart from `nil` and from a throw. The second separates `nil` with no throw and no
  `error` from a throw or a recorded `error`, and it records the code. The third tells whether
  secure coding refuses the keyless form, by a throw, `nil` or an ended process. The holdout twin
  encodes a string of its own, for example `"q"`.

### R: round trips of the classes of the earlier areas

Each through `archivedData(withRootObject:requiringSecureCoding: true)` and
`unarchivedObject(ofClass:from:)` with the class named, unless the item says otherwise.

- R1. `NSString`: `""`, `"abc"`, `"é"`, `"😀"`, and a string holding the lone high surrogate
  0xD800 between two letters (built with `NSString(characters:length:)`): the decoded UTF-16 code
  units of each (the lone surrogate kept, replaced, or the decode failing: whether it threw,
  domain and code).
  Observed in `r1_lone_surrogate`, `r1_strings`. All recorded UTF-16 units survive, including the
  unpaired high surrogate.
- R2. `NSMutableString("abc")` read with `ofClass: NSString.self` (D8: a subclass passes): the
  string, `isKind(of: NSMutableString.self)` of the result, and whether `append("d")` on it as
  `NSMutableString` is possible (checked by the cast `as? NSMutableString` only, never by
  mutating an object the cast does not give). The same for an immutable `NSString("abc")`: the
  same two readings (whether an immutable string decodes as mutable).
  Observed in `r2_immutable_string`, `r2_mutable_string`. The two decoded strings retain their
  respective mutability in the class and cast tests.
- R3. `NSString` read with `ofClass: NSNumber.self`: whether it threw, domain and code, or `nil`
  (D30 says an error for invalid data and `nil` for a failed decode; the class check is neither).
  The same for a root `Node` read with `ofClass: Node2.self` (two probe classes, neither a
  property-list type), with the number of times each `init(coder:)` ran.
  Observed in `r3_probe_class_as_other`, `r3_string_as_number`. The string as number gives nil. The
  mismatched application classes throw 4864 without running either initializer.
- R4. `NSNumber` round trips: `NSNumber(value: true)`, `NSNumber(value: Int8(-3))`,
  `NSNumber(value: Int16(300))`, `NSNumber(value: Int32(-70000))`, `NSNumber(value: Int64.max)`,
  `NSNumber(value: UInt8(200))`, `NSNumber(value: UInt64.max)`, `NSNumber(value: Float(1.5))`,
  `NSNumber(value: 0.1)`, `NSNumber(value: Double.nan)`: for each, the decoded `objCType`, the
  `stringValue`, and whether the decoded object `==` the original; and for the `Bool`, whether
  the decoded object is `===` `NSNumber(value: true)` (the identity of the boolean number is
  asked by name).
  Observed in `r4_number_bool`, `r4_number_floating`, `r4_number_signed`, `r4_number_unsigned`. The
  Boolean is the same singleton (type c). Signed values and the small unsigned value return as q,
  UInt64.max as Q, the float as f and the double and NaN as d. All compare equal to their inputs.
- R5. `NSValue(range: NSRange(location: 3, length: 4))`: whether it archives with
  `requiringSecureCoding: true` (threw or not) and, if so, `rangeValue` of the decoded value with
  `ofClass: NSValue.self`. May end the process.
  Observed in `r5_value_range`. The range retains location 3 and length 4.
- R6. `NSError(domain: "probe.domain", code: 7, userInfo: ["k": "v", "n": 3])`: domain, code,
  and the two `userInfo` values after the round trip. The same with a `userInfo` value of a probe
  class that adopts only `NSCoding`: whether the archive is made with `requiringSecureCoding: true`
  (threw or not); and, from an archive of the same error made with `requiringSecureCoding: false`
  in a probe of its own, whether it decodes with `ofClass: NSError.self` (threw, `nil`, or an
  error whose `userInfo` lacks the key).
  Observed in `r6_error_nscoding_userinfo`, `r6_error_nscoding_userinfo_decode`,
  `r6_error_userinfo`. Domain, code and both ordinary entries survive. A plain coding value prevents
  secure encoding (4866) and secure reading of a nonsecure archive (4864).
- R7. A Swift error of the probe's own adopting `CustomNSError` (domain `"probe.custom"`, code 5,
  `errorUserInfo` `["k": "v"]`), passed as the root (`as NSError` first, and, in a second probe,
  as `Any`): whether it archives, and the domain, code and `userInfo["k"]` of the decoded
  `NSError` (`Foundation/NSError` N5).
  Observed in `r7_custom_error_any`, `r7_custom_error_nserror`. Both forms give an NSError with the
  custom domain, code and user info entry.
- R8. `NSNotification(name: .init("probe.n"), object: nil, userInfo: ["k": 1])` with
  `requiringSecureCoding: false`, read with `unarchiveTopLevelObjectWithData(_:)` (no secure
  coding, since [SC] does not list the class): whether it archives (threw or not), and the name,
  whether `object` is `nil`, and `userInfo["k"]` of the result; the same without `userInfo`
  (whether `userInfo` decodes as `nil`) (`Foundation/NotificationCenter` X5). With
  `requiringSecureCoding: true`: whether it throws (domain and code). May end the process.
  Observed in `r8_notification_no_userinfo`, `r8_notification_secure`, `r8_notification_userinfo`.
  The secure writer throws 4866. The unchecked round trips preserve name, nil object and the
  distinction between nil user info and the dictionary.
- R9. Values bridged from Swift, each read with the class named: `Date(timeIntervalSinceReference
  Date: 12345.5)` (`NSDate`, the interval), `Date(timeIntervalSinceReferenceDate: -0.25)`,
  `Data([1, 2, 3])` and `Data()` (`NSData`, the bytes), `URL(string: "b/c",
  relativeTo: URL(string: "https://example.com/a/")!)!` (`NSURL`, `absoluteString`,
  `relativeString`, `baseURL` `nil` or not: whether the base is kept), `IndexSet([1, 2, 5])`
  (`NSIndexSet` through `unarchivedObject(ofClasses: [NSIndexSet.self], ...)`: the indexes),
  `NSLocale(localeIdentifier: "fr_FR")` (its `localeIdentifier`), and `NSCalendar(calendar
  Identifier: .gregorian)!` with `firstWeekday = 2` (`calendarIdentifier` and `firstWeekday` of
  the result).
  In `r9_date` and `r9_date_negative` the intervals 12345.5 and −0.25 survive exactly. Both byte
  arrays survive in `r9_data`. In `r9_indexset`, `r9_locale`, `r9_calendar` and
  `r9_url_relative` the reads give indexes 1, 2 and 5, locale fr_FR, a Gregorian calendar with
  first weekday 2 and a relative URL with its base.
- R10. `NSMeasurement(doubleValue: 2.5, unit: UnitLength.meters)` round-tripped with
  `ofClasses: [NSMeasurement.self, UnitLength.self]`: `doubleValue`, `unit.symbol`, and whether
  `unit === UnitLength.meters` (identity of the unit after decoding). With `ofClass:
  NSMeasurement.self` alone: whether it threw (the unit's class not allowed), domain and code.
  Observed in `r10_measurement_class_only`, `r10_measurement_classes`. Both reads succeed. The
  multiple-class read gives 2.5 m with a distinct unit instance.
- R11. Collections: `[1, 2, 3]` bridged (as `NSArray`) and `["a": 1, "b": 2]` bridged (as
  `NSDictionary`), read with `unarchivedArrayOfObjects(ofClass: NSNumber.self, from:)` and
  `unarchivedDictionary(ofKeyClass: NSString.self, objectClass: NSNumber.self, from:)` (iOS 14):
  the values, the dictionary's keys sorted. The same array read with `unarchivedObject(ofClass:
  NSArray.self, from:)`: whether it fails because `NSNumber` was not named (threw, `nil`, domain
  and code), or succeeds.
  Observed in `r11_array_of_objects`, `r11_array_without_number`, `r11_dictionary`,
  `r11_dictionary_classes`. Both array reads preserve the numbers. The dictionary reads preserve
  keys and values, including a mixture of strings and numbers.
- R12. A nested array `[[1], [2, 3]]` read with `unarchivedArrayOfObjects(ofClass:
  NSNumber.self, from:)` (whose elements are arrays, not numbers): threw or `nil`, domain and
  code. And `unarchivedArrayOfObjects(ofClasses: [NSArray.self, NSNumber.self], from:)`: the
  nested values.
  Observed in `r12_nested_as_numbers`, `r12_nested_classes`. Both typed array readers throw 4864 for
  the nested array, including when NSArray is in the element list.
  Unspecified: confirm with a probe. The goldens above settle only an `NSArray` element one level
  deep, read by the array readers. The remaining cases each go in a probe of their own, archived
  with `archivedData(withRootObject:requiringSecureCoding: true)`. For each case, record whether
  the reader threw, the domain and code, whether the result is `nil`, and the values the result
  holds.
  (a) `[["a": 1]]`, an `NSDictionary` element one level deep, read with
  `unarchivedArrayOfObjects(ofClasses: [NSDictionary.self, NSString.self, NSNumber.self],
  from:)`.
  (b) `[[["a": 1]]]`, an `NSDictionary` two levels deep inside an `NSArray` element, read with
  `unarchivedArrayOfObjects(ofClasses: [NSArray.self, NSDictionary.self, NSString.self,
  NSNumber.self], from:)`.
  (c) `[[[1]]]`, an `NSArray` two levels deep, read with the same class list.
  (d) `["k": [1]]`, an `NSArray` value one level deep, read with
  `unarchivedDictionary(keysOfClasses: [NSString.self], objectsOfClasses: [NSArray.self,
  NSNumber.self], from:)`.
  (e) `["k": ["j": 1]]`, an `NSDictionary` value one level deep, read with the object classes
  `[NSDictionary.self, NSString.self, NSNumber.self]`.
  (f) `["k": [[1]]]` and (g) `["k": ["j": ["i": 1]]]`, two levels deep, read with the same
  readers.
  Each case tells apart three answers: the nested containers are refused at every depth (a
  throw of 4864, as R12 found for arrays); the containers are accepted at one level only; or the
  containers are accepted at any depth, so the nested values come back. Each holdout twin uses
  keys and numbers of its own. The carrier's choice until then: the typed readers accept containers
  to one level only (Y12).
- R13. An `NSArray` root read with `unarchivedDictionary(ofKeyClass: NSString.self, objectClass:
  NSNumber.self, from:)`: threw or `nil`, domain and code.
  Observed in `r13_array_as_dictionary`, `r13_dictionary_wrong_value`. An array as dictionary throws
  4864. The wrong dictionary value type gives nil without throwing.

### S: secure coding

- S1. `decodeObject(of: NSString.self, forKey:)` inside `init(coder:)` of a probe class decoded
  by `unarchivedObject(ofClass:from:)`, where the key holds an `NSNumber`: the value (`nil` by
  D8), and, after the top-level call returns, whether it threw or returned `nil`, domain and code.
  The same where the key holds a `Node` (a probe class, not a property-list type), with the
  number of times `Node`'s `init(coder:)` ran (whether the class is checked before the object is
  built, D2).
  Observed in `s1_probe_class_in_init`, `s1_wrong_class_in_init`. The number as string gives nil
  without error. The unrequested application class fails before initialization with 4864.
- S2. `decodeObject(of: [NSString.self, NSNumber.self], forKey:)` of a key holding an `NSNumber`
  (the number), of a key holding an `NSData` (`nil`), and of a key holding a `Node` (a probe
  class, not a property-list type; `nil`, and the number of times its `init(coder:)` ran), each
  in its own probe class decode.
  Observed in `s2_classes_data`, `s2_classes_number`, `s2_classes_probe_class`. Number and data are
  returned. The unrequested application class fails before initialization with 4864.
- S3. `allowedClasses` read inside `init(coder:)` of a probe class decoded by
  `unarchivedObject(ofClass:from:)`, and inside the `init(coder:)` of a probe class that is the
  value read by `decodeObject(of: [ProbeClass.self, NSString.self], forKey:)`: whether it is
  `nil`, its count, and whether it holds `NSString.self` (recorded as whether some element,
  cast with `as? AnyClass`, is `=== NSString.self`), each read logged in a static of the probe.
  Observed in `s3_allowed_classes_nested`, `s3_allowed_classes_top`. The outer set has one class and
  excludes NSString. The nested read has two classes including NSString.
- S4. `decodeObject(of:forKey:)` on an unarchiver with `requiresSecureCoding` off (an unarchiver
  from `init(forReadingFrom:)` on which it cannot be turned off: one from the deprecated
  `init(forReadingWith:)`, whose default is read first): the class asked for does not match, and
  by D8 the object comes back unchecked (the object, or `nil`).
  Observed in `s4_unchecked_classes_form`, `s4_unchecked_type_form`. With security off the classes
  form returns the string. The typed number result is nil.
- S5. `decodeObject(forKey:)` (unchecked) on an unarchiver from `init(forReadingFrom:)` (secure
  coding on) of a key holding an `NSString`: the string, or `nil` and `error` (whether the
  unchecked decoder is allowed under secure coding).
  Observed in `s5_unchecked_decode_secure`. The unchecked read returns the string without error.
- S6. `requiresSecureCoding` of an unarchiver from `init(forReadingFrom:)` (`true` by D27) and
  from `init(forReadingWith:)`; setting it from `false` to `true` on the latter, read back.
  Observed in `s6_secure_defaults`, `s6_set_secure`. Security starts on for forReadingFrom and off
  for forReadingWith. The latter can enable it.
- S7. `decodePropertyList(forKey:)` of a key holding `["a": [1, "x"]]` (a dictionary of property
  list types) and of a key holding a `Node` (the probe class): the first value, and for the
  second `nil` and `error` (domain and code) under the policy of `init(forReadingFrom:)`.
  Observed in `s7_plist_dictionary`, `s7_plist_object`, `s7_plist_string`. Property-list string and
  dictionary succeed. The application object gives nil with 4864.
- S8. A probe class adopting `NSSecureCoding` whose `supportsSecureCoding` returns `false`, as the
  root of `archivedData(withRootObject:requiringSecureCoding: true)`: whether it threw (domain and
  code). May end the process.
  Observed in `s8_supports_false`. A class reporting false makes the secure writer throw 4866.
- S9. `decodeArrayOfObjects(ofClass: NSString.self, forKey:)` and
  `decodeDictionary(withKeyClass: NSString.self, objectClass: NSNumber.self, forKey:)` (iOS 14)
  inside `init(coder:)`, of keys holding `["a", "b"]` and `["x": 1]`: the values; and of a key
  holding `[1]` with `ofClass: NSString.self`: `nil` and `error` (domain and code).
  Observed in `s9_array_dictionary`, `s9_array_empty`, `s9_array_of_classes`,
  `s9_dictionary_classes`, `s9_dictionary_wrong_object`, `s9_wrong_class`. The typed and
  multiple-class successes include empty and mixed arrays and mixed dictionaries. A number in a
  string array or a wrong dictionary value type gives nil without error.

- S10. The four typed collection readers given an element their lists do not name. The readers
  are `decodeArrayOfObjects(ofClasses:forKey:)` and
  `decodeDictionary(withKeysOfClasses:objectsOfClasses:forKey:)` inside `init(coder:)` of a probe
  class decoded by `unarchivedObject(ofClass:from:)`, and the one-call
  `unarchivedArrayOfObjects(ofClasses:from:)` and
  `unarchivedDictionary(keysOfClasses:objectsOfClasses:from:)` of an archive from
  `archivedData(withRootObject:requiringSecureCoding: true)`. Each case is a probe of its own:
  (a) an array `["a", 1]` read with the list `[NSString.self]` (a property-list leaf outside the
  list); (b) an array holding one `Node` (a probe class adopting `NSSecureCoding`) beside a
  string, read with `[NSString.self]`, with the number of times `Node.init(coder:)` ran;
  (c) a dictionary `[1: "v"]` (an `NSNumber` key) read with keys `[NSString.self]` and objects
  `[NSString.self]`; (d) a dictionary whose key is a `Node` (copyable through `NSCopying`, which
  the probe class adopts for this case) read with keys `[NSString.self]`; (e) a dictionary
  `["k": 1]` read with keys `[NSString.self]` and objects `[NSString.self]` (a leaf value outside
  the list); (f) a dictionary `["k": Node]` read with objects `[NSString.self]`, with the count of
  initializations; (g) a dictionary `["k": 1]` read with keys `[NSString.self, NSNumber.self]`
  and objects `[NSString.self]` (the value's class is only on the key list). For each, record
  whether the reader threw, `nil` or not, the values when one comes back, the domain and code of
  the throw or of `error` afterwards (inside `init(coder:)` read as `coder.error` after the call),
  and the text of the error as under "Error text" below.
  Unspecified: confirm with a probe. The goldens settle only a leaf value outside the list read by
  the in-initializer readers (S9: `nil` without `error`) and by the one-call dictionary reader
  (R13: `nil` without a throw). The answers each case tells apart: the result, `nil` with no
  error, `nil` with `error` 4864, or a throw of 4864 (or another code); for (b), (d) and (f)
  whether the refused object was built (0 or 1 initializations); for (g) whether the two lists
  are checked separately (a refusal) or as one union (the value comes back). The holdout twins use
  other keys, strings and numbers and a node value of their own.
  Error text: where an item asks for the text of an error, the probe records
  `userInfo[NSDebugDescriptionErrorKey]` as a string (or `nil`) and `localizedDescription`, after
  replacing in both the probe module's name (the text before the first `.` of
  `String(reflecting:)` of a probe class) by `<module>` and every run of `0x` and hexadecimal
  digits by `0x?`. Each text is a datum of its own that no rule generates, so every case whose
  text is asked for is recorded whole, one probe per case (`nashi-spec-author.md` R68).

### F: failures, the policy, and the error

- F1. `init(forReadingFrom:)` with each malformed input of "Malformed archives" (empty, ASCII
  bytes `"hello"`, a property list that is not an archive, an archive whose `$archiver` is
  `"Other"`, one whose `$version` is `1`, one without `$top`, one cut to half its length): for
  each, whether it threw, and domain and code; and, where it did not throw,
  `decodeObject(forKey: "root")` (`nil` or not) and `error` afterwards.
  Observed in `f1_archiver_other`, `f1_ascii`, `f1_empty`, `f1_no_top`, `f1_plain_plist`,
  `f1_truncated`, `f1_version_1`. Empty, ASCII, truncated, plain plist, missing top and version 1
  inputs throw 4864. Changing only the archiver name still allows the root to be read.
- F2. `unarchivedObject(ofClass: NSString.self, from:)` with the empty input and with the ASCII
  input: threw or returned `nil`, domain and code, and for one of them the keys of `userInfo`
  sorted.
  Observed in `f2_ascii`, `f2_empty`, `f2_error_code_names`. Both inputs throw 4864. The empty case
  has the single user info key NSDebugDescription.
- F3. `unarchiveTopLevelObjectWithData(_:)` (deprecated) with the empty and the ASCII input:
  threw, domain and code, or `nil`.
  Observed in `f3_ascii`, `f3_empty`. Both return nil without throwing, contrary to D30.
- F4. `failWithError(_:)` called in `init(coder:)` of a probe class with
  `NSError(domain: "probe.f", code: 42)`, the class then returning `nil`, decoded with
  `unarchivedObject(ofClass:from:)`: whether the call threw, and whether the thrown error is the
  probe's error (domain `"probe.f"`, code 42) or another.
  Observed in `f4_fail_with_error`. The one-call reader throws the supplied error in probe.f with
  code 42.
- F5. The same with `failWithError(_:)` called twice in one `init(coder:)` with two errors (codes
  42 and 43), on an unarchiver from `init(forReadingFrom:)` whose top-level
  `decodeObject(of: ProbeClass.self, forKey:)` the probe calls itself: `error` afterwards (the
  first error by D11, or the second), and `decodeInteger(forKey:)` of another key holding 5 (0 by
  D11, or 5).
  Observed in `f5_fail_twice`. The last supplied error wins (probe.f, 43). The later integer is
  zero.
- F6. `failWithError(_:)` called once in `init(coder:)` of a probe class that does not return
  `nil` but goes on to decode `decodeInteger(forKey: "v")` of its own key holding 3: the value it
  read (0 or 3), and whether the top-level decode returned the object or `nil`.
  Observed in `f6_fail_continue`. The initializer reads zero after failure and returns a nonnil
  object. Error probe.f, 42 remains.
- F7. `decodeTopLevelObject(of: NSString.self, forKey:)` on an unarchiver from
  `init(forReadingFrom:)`, of a key holding an `NSNumber`: whether it threw (domain and code) and
  `error` of the unarchiver afterwards (`nil`, or the same domain and code); the same of a key
  holding a `Node` (a probe class, not a property-list type), with the number of times its
  `init(coder:)` ran; and
  `decodeTopLevelObject(forKey:)` (deprecated in 27.3) of a key holding a string: the string;
  the same of a key that is not in the archive (`nil` without a throw by D24, or a throw with
  domain and code) and of a key holding a `Node` (a probe class) under the secure coding of
  `init(forReadingFrom:)` (the node, `nil`, or a throw with domain and code), each in a probe of
  its own.
  Observed in `f7_top_level_wrong_class`, `f7_top_level_probe_class`, `f7_top_level_classes`,
  `f7_top_level_forkey`. Reading a number as `NSString` gives `nil` with no throw and no error.
  The probe class throws 4864, its `init(coder:)` does not run, and `error` is `nil` afterwards. The class-array form returns
  the `NSData` it was given. `decodeTopLevelObject(forKey:)` of a key that holds a string returns
  the string `"top"` without a throw.
  Unspecified: confirm with a probe. Two cases of `decodeTopLevelObject(forKey:)` remain, each
  under `init(forReadingFrom:)`. (a) A key that is not in the archive: `nil` with no throw and a
  `nil` `error`, `nil` with a recorded `error`, or a throw with domain and code. (b) A key that
  holds a `Node`, which the keyless-class form does not name: the node with its value, `nil`, or a
  throw with domain and code, plus the number of times `Node.init(coder:)` ran (0 or 1).
  Each holdout twin uses its own key, and its own node value for (b).
  Observed in `f7_top_level_classes`, `f7_top_level_forkey`, `f7_top_level_probe_class`,
  `f7_top_level_wrong_class`. The unchecked string read returns top. A wrong typed leaf gives nil
  and the classes form returns data. A rejected application class throws 4864 before initialization
  and leaves error nil.
- F8. `decodingFailurePolicy` of an unarchiver from `init(forReadingFrom:)` (`setErrorAndReturn`
  by D27), from `init(forReadingWith:)` and from `NSKeyedUnarchiver()` (each by case name); set to
  `raiseException` on the first and read back.
  Observed in `f8_policies`, `f8_set_raise`. The modern and legacy policies are setErrorAndReturn
  and raiseException respectively. Setting raiseException reads back. See “Ended the process” for
  init().
- F9. `error` of an unarchiver from `init(forReadingFrom:)` before any decode (`nil`) and after
  a successful `decodeInteger(forKey:)` (`nil`).
  Observed in `f9_error_nil`. There is no error before or after a successful read.
- F10. `failWithError(_:)` on an archiver (D11 says it is meaningful only for decoding), under
  the archiver's own policy (read first): `error` of the archiver afterwards, and whether
  `encodedData` is still produced. May end the process.
  Observed in `f10_archiver_before_fail`. The policy is raiseException and error is nil before the
  call. See “Ended the process”.
- F11. After `finishDecoding()` on an unarchiver from `init(forReadingFrom:)`:
  `decodeInteger(forKey:)` of a key holding 5 (D29 says nothing more can be decoded: 0, 5, or an
  exception) and `error`. May end the process.
  Observed in `f11_finish_after_reads`, `f11_finish_decoding_error`. Finishing with or without a
  preceding read leaves error nil. A later keyed decode ends the process.
- F12. After `finishEncoding()` on an archiver, `encode(1, forKey: "late")` (D16 says nothing
  more can be encoded), then `encodedData` read: whether the late key is in `$top`. May end the
  process.
  Observed in `f12_finish_top_keys`. Only the early key is present after finishing. A later keyed
  encode ends the process.

### N: class names

- N1. `NSKeyedArchiver.className(for: Node.self)` of the class and of a new instance (`nil` and
  `nil` by D20); after the class method `setClassName("probe.N1.Node", for: Node.self)`: the class
  method's answer and the instance's (`nil`: the instance does not look at the class map); after
  `setClassName(nil, for:)`: `nil`.
  Observed in `n1_class_names`, `n1_instance_mapping`. Both maps start empty. Setting and clearing
  each affects that map alone.
- N2. An instance mapping `setClassName("probe.N2.A", for: Node.self)` on an archiver, with the
  class mapping set to `"probe.N2.B"` too, encoding a `Node` under `"n"`: the `$classname` values
  in the archive (found as the `$classname` entries of the dictionaries of `$objects`) contain
  `"probe.N2.A"` and not `"probe.N2.B"` (D20); the class mapping is removed before the probe
  returns.
  Observed in `n2_class_mapping_alone`, `n2_instance_wins`. The global name appears without an
  instance mapping. With both set only the instance name appears.
- N3. An archive whose `Node` was written under `"probe.N3.X"` (instance mapping), read by an
  unarchiver from `init(forReadingFrom:)` with no class mapping, through `decodeObject(of:
  Node.self, forKey: "n")`: `nil`, and `error` (domain and code): the name names no class.
  Observed in `n3_unknown_name`. An unknown coded name gives nil with 4864.
- N4. The archive of N3 read by an unarchiver with `setClass(Node.self, forClassName:
  "probe.N3.X")` on the instance: the node, its name, and `class(forClassName: "probe.N3.X")` of
  the instance (`Node.self`, by `===`) and of the class (`nil`).
  Observed in `n4_instance_class_map`. The local reverse mapping restores the node without changing
  the global map.
- N5. The archive of N3 read with the class method `NSKeyedUnarchiver.setClass(Node.self,
  forClassName: "probe.N5.X")` (the archive written under `"probe.N5.X"`) and
  `unarchivedObject(ofClass: Node.self, from:)`: the node; and with the instance mapping set to a
  second probe class `Node2` (also adopting `NSSecureCoding`) beside the class mapping to `Node`:
  which class was built (`is Node2`). The class mapping is removed before the probe returns.
  Observed in `n5_class_map`, `n5_instance_over_class`. The global reverse mapping works and clears.
  The instance mapping wins when both are set.
- N6. The `$classes` and `$classname` of Foundation classes in an archive: for the root
  `NSMutableString("abc")` and for `NSString("abc")` and for an `NSArray` of one `NSNumber`, the
  `$classname` values and the `$classes` arrays (lists of strings) of every class dictionary in
  `$objects`, in the order they appear. These are names of public classes, or of whatever the
  archive holds; they are what the format records.
  Observed in `n6_array_number`, `n6_mutable_string`, `n6_string`. A string has no class dictionary.
  A mutable string has NSMutableString, NSString, NSObject. The array of numbers has only NSArray,
  NSObject. Each class name is the first in its list.
- N7. `setClass(_:forClassName:)` mapping the name `"NSString"` to `NSNumber.self` on an unarchiver
  (instance), reading a root `NSString` with `decodeObject(of: [NSString.self, NSNumber.self],
  forKey: "root")`: the result (`nil`, a string, or a failure with `error`). Since an `NSString`
  is archived without a `$classname` (N6), the same for a root `NSMutableString`, which carries
  one, with `"NSMutableString"` mapped to a probe class `Node` and `[NSString.self, Node.self]`
  allowed: whether a `Node` or a string was built, and `error`.
  Observed in `n7_mutable_string_to_probe_class`, `n7_string_to_number`. Mapping NSString does not
  change the direct string. Mapping NSMutableString creates the replacement object once.

### D: Codable values

- D-1. `encodeEncodable(P(a: 1, b: "x"), forKey: "p")` of a `Codable` struct of the probe and
  `decodeDecodable(P.self, forKey: "p")` on an unarchiver from `init(forReadingFrom:)`: the two
  fields. And `decodeObject(forKey: "p")` of a second unarchiver of the same archive: what the
  key holds (`nil`, or an object whose kind is recorded as one of `NSData`, `NSDictionary`,
  `NSString`, other, by `is`), and `error`.
  Observed in `d1_codable_round_trip`, `d1_key_as_object`. The fields round-trip. An object read
  gives nil with 4864.
- D-2. `decodeTopLevelDecodable(Q.self, forKey: "p")` where `Q` has a field `c: Int` that `P` does
  not encode: whether it threw, and the case of `DecodingError` (`keyNotFound`, `typeMismatch`,
  `dataCorrupted`, `valueNotFound`, by a `switch`), or another error's domain and code;
  `decodeDecodable` of the same: `nil`.
  Observed in `d2_decodable_mismatch`, `d2_top_level_decodable_missing`,
  `d2_top_level_decodable_ok`, `d2_top_level_mismatch`. The missing field throws keyNotFound at top
  level and gives nil with 4865 otherwise. A valid top-level value succeeds and a missing key gives
  nil without throwing.
- D-3. `encodeEncodable` of a struct whose `encode(to:)` throws the probe's own error: whether
  `encodeEncodable` threw it (domain and code of the probe's `CustomNSError`), and whether the key
  is in `$top` afterwards. And of a top-level `Int` 5 (`encodeEncodable(5, forKey: "i")`): threw
  or not, and `decodeDecodable(Int.self, forKey: "i")`.
  Observed in `d3_throwing_encode`, `d3_top_level_int`. The original error (probe.d3, 3) propagates.
  Only the later key remains. The scalar integer round-trips.
- D-4. `decodeDecodable(P.self, forKey: "absent")`: `nil`, and `error` afterwards (`nil` or not:
  whether a missing key is a failure).
  Observed in `d4_missing`. A missing key returns nil without error.

### X: what NSCoder itself does

Through `RecordingCoder`, a subclass of `NSCoder` of the probe's own that overrides
`encode(_ object: Any?)`, `encode(_ object: Any?, forKey:)`, `encodeValue(ofObjCType:at:)`,
`decodeValue(ofObjCType:at:)` and `allowsKeyedCoding` (as the item says), and appends to a log of
its own the name of each overridden method called and the type code it receives (as a string).

- X1. `allowsKeyedCoding` of `NSCoder()` (K1) and of a `RecordingCoder` that does not override it
  (`false` by D4).
  Observed in `x1_nscoder`, `x1_subclass`. Both report false.
- X2. On a `RecordingCoder`: `encodeRootObject(x)`, `encodeConditionalObject(x)`,
  `encodeBycopyObject(x)`, `encodeByrefObject(x)` each once with one `NSString`: the log (four
  calls of `encode(_:)` by D5, with nothing else).
  Observed in `x2_object_forwarders`. All four calls reach the object encoder once each.
- X3. `encodeConditionalObject(x, forKey: "k")` on a `RecordingCoder` that overrides
  `allowsKeyedCoding` to `true`: the log (one call of `encode(_:forKey:)` with key `"k"` by D5).
  Observed in `x3_keyed_unkeyed_conditional`. The keyless conditional reaches the object encoder.
  See “Ended the process” for the keyed one.
- X4. `encode(x)` with an object on a `RecordingCoder` that does not override `encode(_:)`: the
  log (one call of `encodeValue(ofObjCType:at:)` with the type code `"@"` by D5, or none); and
  `encode(nil)` followed by `encode(y)` on the same kind of subclass: whether `nil` makes a call.
  Observed in `x4_encode_nil_object`, `x4_encode_object_value`. The type code is @ for nil and
  nonnil objects.
- X5. `encodeArray(ofObjCType: "i", count: 3, at:)` on a `RecordingCoder`: the log (one call of
  `encodeValue(ofObjCType:at:)` with a type code for the whole array, by D5, such as `"[3i]"`, or
  three calls with `"i"`): the type codes recorded as strings.
  Observed in `x5_encode_array`. The one type code is [3i].
- X6. `decodeBytes(withReturnedLength:)` on a `RecordingCoder` whose `decodeValue(ofObjCType:at:)`
  logs the type code, writes the length 3 for the type code `I` and three known bytes for `[3c]`,
  and writes nothing for any other type code, so that no value NSCoder reads comes from memory
  the probe left unwritten (`nashi-probe-author.md` R67): the log (D5), the length, and the bytes.
  Observed in `x6_decode_bytes`. The calls use I then [3c]. The returned pointer contains the three
  bytes.
- X7. `NSCoder` default answers on a `RecordingCoder`: `systemVersion` (a number),
  `decodingFailurePolicy` (by case name), `requiresSecureCoding`, `allowedClasses` (`nil` or not),
  `error` (`nil` or not). May end the process (the base class may raise for what a subclass does
  not override); each property in its own probe.
  Observed in `x7_allowed_classes`, `x7_error`, `x7_failure_policy`, `x7_requires_secure`,
  `x7_system_version`. The version is 1000. Security is off, the policy is raiseException and
  allowed classes and error are nil.
- X8. `version(forClassName:)` (D12): on an archiver from `init(requiringSecureCoding: false)`
  after one keyed encode, on an unarchiver from `init(forReadingFrom:)` of an archive holding a
  root `NSString`, and on a `RecordingCoder` that does not override the method (the base-class
  default, which D5 says a subclass without keys must override; may end the process), each in a
  probe of its own: the answer for `"NSString"` (an integer, 0, or `NSNotFound`, recorded as the
  number and as whether it equals `NSNotFound`) and for `"probe.NoSuchClass"` (`NSNotFound` by
  D12, or another integer). Keyed archives keep no class versions (D12), so the answers of the
  keyed coders tell whether they return a fixed value, the class's version, or `NSNotFound`.
  Unspecified: confirm with a probe. No golden records `version(forClassName:)`. Each of the
  three receivers is asked about the two names, `"NSString"` and `"probe.NoSuchClass"`. The answers
  that separate the cases are these: both names give `NSNotFound` (keyed coders keep no versions);
  `"NSString"` gives a small integer such as 0 or 1 and the unknown name gives `NSNotFound` (the
  runtime's class version); both give the same fixed integer; or the process ends (for the
  `RecordingCoder`, which would make the base default a raise, like Y2). The holdout twins ask
  about `"NSNumber"` and an unknown name of their own.

### G: what every class inherits from NSObject

- G1. Equality is identity: for `NSKeyedArchiver` and `NSKeyedUnarchiver`, two instances made one
  after the other (both alive) are `==` `false` and an instance is `==` to itself; `hashValue` of
  one instance read twice is equal (a `Bool`). The answers: identity, or some other equality.
  Observed in `g1_archiver_equality`, `g1_unarchiver_equality`. Both classes compare equal to
  themselves and unequal to a second instance. The repeated hashes agree.
- G2. Two archives of the same `NSString` made by two archivers with the same settings: equal
  bytes (`true`) or not (whether archiving is deterministic for one string).
  Observed in `g2_deterministic`. The two archives have equal bytes.

### Y: what the archives of other classes hold, class names and exception names

These items were under "Not probed" (Y10, Y11, Y12, Y13, Y14, Y15); Y10a and Y10b are new. Each needs only public API, so a
probe can settle it. The `encode(with:)` called here is the `NSCoding` requirement that each class
conforms to ([Cg]). `PropertyListSerialization` reads an archive as a property list, which
`Foundation/PropertyList` specifies.

- Y10. The fields of the archives of eight objects, each archived alone in a probe of its own:
  `NSString(string: "abc")`, `NSMutableString(string: "abc")`, `NSArray(array: [1, "a"])`,
  `NSDictionary(dictionary: ["k": 1])`, `NSValue(range: NSRange(location: 2, length: 3))`,
  `NSError(domain: "probe.e", code: 7, userInfo: ["k": "v"])`,
  `NSNotification(name: Notification.Name("probe.n"), object: nil, userInfo: ["k": 1])` and
  `NSMeasurement(doubleValue: 1.5, unit: UnitLength.meters)`. Each object is the root of
  `archivedData(withRootObject:requiringSecureCoding: false)`, read back with
  `PropertyListSerialization.propertyList(from:options:format:)`. For each archive, record:
  - the format read;
  - the sorted keys of the top dictionary, and the values of `$archiver` and `$version`;
  - the count of `$objects`;
  - for each element of `$objects`, in order, what kind of value it is. A string, number or data
    is recorded as its value. A dictionary is recorded as its sorted keys, with each value that is
    a string, number or data, and with the kind of every other value.
  Element 0 shows whether there is a `$null` marker. The dictionaries with `$classname` and
  `$classes` show the class names and their chains. A value that is not of a property-list type
  (the object references) is recorded only by the word for its kind. The probe records its type
  name only if that text holds no address. An ended process or a failed read is an answer too.
  Unspecified: confirm with a probe. No page names any field. The answer is the full set of keys
  and leaf values each archive holds, so the domain must be recorded whole, one probe per class
  (`nashi-spec-author.md` R68). Each holdout twin archives an object of the same class with
  values of its own: other text, other elements, another range, domain and code, name and unit.
  The carrier's choices until then are UTF-16 bytes for mutable strings, type and storage for
  values, named fields for errors, notifications and measurements, and indexed keys for
  collections.
- Y10a. The calls each of the same eight objects makes from `encode(with:)` on a `RecordingCoder`.
  The subclass overrides `allowsKeyedCoding` to `true`, and also overrides `encode(_ object: Any?,
  forKey:)`, `encodeConditionalObject(_:forKey:)`, the keyed `encode` of `Bool`, `Int`, `Int32`,
  `Int64`, `Float` and `Double`, `encodeBytes(_:length:forKey:)`, `encode(_:)`,
  `encodeValue(ofObjCType:at:)` and `requiresSecureCoding`, which answers `false`. For each call
  the log keeps the method, the key and the scalar value. For an object it keeps only which of
  these it is: `NSString`, `NSNumber`, `NSArray`, `NSDictionary`, `NSData`, other, or `nil`.
  Unspecified: confirm with a probe. The answers are the logs themselves, compared with the
  fields of Y10. A coder that is not an `NSKeyedArchiver` may make a class refuse to encode, and
  then the process ends; record that per class with its bound (`nashi-probe-author.md` R64). The
  holdout twins use the values of the Y10 twins.
- Y13. `NSStringFromClass(_:)` ([Names]: the page says only that it returns the name of the
  class) for `NSObject.self`, a top-level Swift class of the probe, a Swift class nested in
  another type of the probe, and a class declared with `@objc(ProbeNamed)`. Each answer is
  recorded as a string. Also record the `rawValue` of `NSExceptionName.invalidArgumentException`
  and of `NSExceptionName.rangeException` (no page gives their strings, C2).
  Unspecified: confirm with a probe. The answers that tell the cases apart are these. For
  `NSObject`, `"NSObject"` or another string. For the top-level class, the module-qualified Swift
  name (`"<module>.<Class>"`), the bare name, or a mangled name. For the nested class, the dotted
  path or a mangled name. For the `@objc` class, `"ProbeNamed"` or the Swift name. For the
  exception names, the Objective-C names the pages use (`NSInvalidArgumentException`,
  `NSRangeException`) or other text. The probe module's name is part of a Swift answer. A probe
  records it as the text before the first `.` and also as whether that text equals the module of
  `String(reflecting:)` of the same class, so that the golden does not depend on the module the
  oracle's build chose. The holdout twins use other class names.

- Y10b. A Codable scalar in an archive: on an archiver from `init(requiringSecureCoding: false)`,
  `encodeEncodable(7, forKey: "s")` (an `Int`), then `encodedData` read back with
  `PropertyListSerialization` and recorded as in Y10 (format, top keys, `$top` keys, count and
  kinds of `$objects`, with the value under `"s"` recorded by its kind and, if it is data, by its
  length and by the string `PropertyListSerialization` reads from those bytes, if any). And the
  calls a `RecordingCoder` of Y10a sees from `encodeEncodable(7, forKey: "s")` called on it.
  Unspecified: confirm with a probe. D-3 shows that the scalar round-trips; no golden shows how it
  is stored. The answers: a data blob holding a property list (binary or XML, told apart by the
  first bytes read as a string of at most eight bytes), a plain number leaf, a nested archive, or
  some other kind; for the recording coder, one `encode(_:forKey:)` with an `NSData`, a keyed
  `Int` call, no call, or an ended process. The holdout twin encodes another integer under its own
  key.
- Y11. `systemVersion` of a reader freshly opened with `init(forReadingFrom:)` on an archive made
  by `archivedData(withRootObject: "s" as NSString, requiringSecureCoding: true)`, read before any
  decode and again after `decodeObject(forKey: NSKeyedArchiveRootObjectKey)`, recorded as numbers;
  and of a reader from the deprecated `init(forReadingWith:)` of the same data. X8 records
  `version(forClassName:)` for a known and an unknown name.
  Unspecified: confirm with a probe. D12 says that the reader reports the version current when
  the archive was made; A1 gives the writer's 2000. The answers: 2000 (the writer's, stored or
  assumed), another number (a reader's own constant, 0 for "unknown"), or a value that changes
  after the first decode. The holdout twin archives another string.
- Y12. Secure reading beyond S1 to S9, each case a probe of its own on a reader from
  `init(forReadingFrom:)` (secure coding on), recording whether each read threw, `nil` or not, the
  value, `error` (domain and code) after each read, and the counts the probe class keeps:
  (a) `decodeObject(forKey:)` (no class list) of a key holding a `Node` (a probe class adopting
  `NSSecureCoding`): the node and its value, `nil`, or `error` 4864, with the count of
  initializations; (b) the same key read first with `decodeObject(of: Node.self, forKey:)` and
  then with `decodeObject(of: NSString.self, forKey:)`: whether the second read (of the object the
  first one built) is refused, and whether it returns the same instance (`===`); (c) a `Node`
  stored under two keys (one shared reference), read once with `decodeObject(of: Node.self,
  forKey: "a")`; then, with `setClass(_:forClassName:)` of the instance mapping the node's
  archived name (set with `setClassName(_:for:)` of the archiver, a name of the probe's own) to a
  second probe class `Node2`, read with `decodeObject(of: Node2.self, forKey: "b")` and with
  `decodeObject(of: Node.self, forKey: "b")`: which reads give an object, whether it is the first
  instance (`===`), and the initialization count of each class; (d) a probe class whose
  `init(coder:)` calls `failWithError(_:)` with `NSError(domain: "probe.y12", code: 9)`, counts
  its calls in a static, and still returns an instance, read twice with
  `decodeTopLevelObject(of:forKey:)` of the same key: for each call whether it threw and the domain
  and code, and the count after both; (e) an archive the probe made, read back with
  `PropertyListSerialization` as a mutable dictionary, rewritten and serialized again in the
  binary format, then given to `unarchivedObject(ofClass: NSString.self, from:)`: with
  `$objects` replaced by the string `"x"`; with element 0 (the null marker) replaced by the
  string `"y"`; and with the root reference under `$top` replaced by the integer 99 (a number
  where a reference belongs). For each: threw, domain, code, and the text as under "Error text"
  (S10).
  Unspecified: confirm with a probe. No golden covers these. For (a): whether secure coding
  needs a list for a non-property-list class (refusal 4864) or accepts the unlisted read (as S5
  does for a string). For (b): the check on every read (refused) or once per object (returned,
  identical). For (c): whether the second read follows the cached instance's class or the new
  mapping, and whether it builds a second object. For (d): one initialization and the same error
  twice, two initializations, or a second call that returns the object. For (e): the code (4864
  or another), the text of each case, and whether one of them is accepted. The holdout twins use
  keys, values, domains, codes and replacement values of their own.
- Y14. Bridged dates and data in the object table: `Date(timeIntervalSinceReference
  Date: 12345.5)` and `Data([1, 2, 3])`, each the root of
  `archivedData(withRootObject:requiringSecureCoding: true)`, once with `outputFormat` left
  binary and once from an archiver set to `.xml` (`init(requiringSecureCoding: true)`,
  `outputFormat = .xml`, `encode(_:forKey: NSKeyedArchiveRootObjectKey)`, `encodedData`): the
  elements of `$objects` recorded as in Y10, with the class names of any `$classes` and the keys of
  the dictionary that holds the value (for a date the stored number, recorded as a `Double`).
  Then, decoded with `unarchivedObject(ofClass: NSDate.self, from:)`: an XML archive of
  `Date(timeIntervalSinceReferenceDate: 0.75)`, and binary archives of the intervals `1e300`,
  `-1e300`, `.infinity`, `-.infinity` and `.nan`, each in its own probe, the result recorded
  as `timeIntervalSinceReferenceDate` by the rule for numbers (NaN, infinite and `-0` as text),
  or the throw with domain and code.
  Unspecified: confirm with a probe. R9 shows that 12345.5 and −0.25 survive the binary format but
  not how they are stored. The answers: a date stored as a dictionary of class `NSDate` with a
  number field (and its key), or as a property-list date leaf; data as an `NSData` dictionary or a
  data leaf; whether XML keeps 0.75 or rounds it to whole seconds; for the extreme and nonfinite
  intervals, the value back, a changed value, or a throw. The holdout twins use other intervals and
  bytes.
- Y15. Application subclasses of `NSString`, `NSMutableString`, `NSNumber`, `NSError`, `NSArray`
  and `NSDictionary`, each a probe class that adds no stored state and overrides neither
  `encode(with:)` nor `init(coder:)`, beyond what the class must override to be instantiated
  (the primitive methods of the class clusters: `length` and `character(at:)` for the strings,
  `count` and `object(at:)` for the array, `count`, `object(forKey:)` and `keyEnumerator()` for
  the dictionary, kept in a Swift stored copy given at `init`; for `NSNumber` and `NSError` the
  designated initializers). Each, in its own probe, archived as the root with
  `requiringSecureCoding: false` and the archiver's `setClassName(_:for:)` giving the subclass a
  fixed name of the probe's own: the class names in `$objects` (the `$classname` and `$classes` of
  each class dictionary, the subclass by its fixed name), or a throw or ended process. Then
  decoded with `unarchivedObject(ofClasses: [Subclass.self, NSString.self, NSNumber.self], from:)`
  under the matching `setClass(_:forClassName:)`: whether it threw (domain, code), `nil`, whether
  the result `is` the subclass, and its value (string, number value and `objCType`, error domain
  and code, elements, entries).
  Unspecified: confirm with a probe. The answers: the archive names the subclass (the inherited
  encoder writes the receiver's class), or only the public class (the subclass is lost); the
  decoded object is an instance of the subclass, of the public class, `nil`, or a throw; for the
  number, whether the value and its `objCType` survive. The holdout twins use other values and
  fixed names.

## Boundaries and interactions of each symbol

Where the three kinds of case of §7.6 step 4 lie for each symbol; the item names are those above.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `NSCoding` requirements `init(coder:)`, `encode(with:)` | O3 | O5 | O6, O7 |
| `NSSecureCoding.supportsSecureCoding` | K5 | S8 | O9 |
| `NSCoder` (the class, its 6 conformances) | X1 | K1 | X2 |
| `allowsKeyedCoding` | A1 | X1 | A2 |
| `containsValue(forKey:)` | P5 | P11, B2 | O6 |
| `decodingFailurePolicy` (both), the enumeration, its cases, `init(rawValue:)`, `rawValue` | F8 | C3 | P7, A1 |
| `requiresSecureCoding` (all three) | S6 | A2 | A9, S4 |
| `allowedClasses` | S3 | A1 | S2 |
| keyed `encode(_:forKey:)` (seven), the keyed integer and floating decoders | P1 | P2, P3, P4, P8 | P6, P7, P9 |
| `encodeCInt(_:forKey:)`, `decodeCInt(forKey:)` | P12 | P12 (absent key) | P12 (as `decodeInt64`, from `Int64`) |
| `decodeBool(forKey:)` | P1 | P5 | P6 |
| keyed `encode(_:forKey:)` with an object, `decodeObject(forKey:)` | A4 | P11, P10 | O1, S5 |
| `encodeConditionalObject(_:forKey:)` (both) | O4 | O4 (a) | O4 (c), X3 |
| `encodeBytes(_:length:forKey:)` (both), `decodeBytes(forKey:returnedLength:)` (both) | B1 | B2, B5 | B6 |
| `decodeBytes(forKey:minimumLength:)`, `decodeBytes(withMinimumLength:)` | B3 | B3 (missing key) | B4, U4 |
| sequential `encode(_:)` (object, data), `decodeObject()`, `decodeData()` | U1 | U6 | X4 |
| `encodeRootObject`, `encodeBycopyObject`, `encodeByrefObject`, `encodeConditionalObject(_:)` | U5 | U5 (not elsewhere) | X2 |
| `encodeValue(ofObjCType:at:)`, both `decodeValue(ofObjCType:...)` | U2 | U2 (`d`) | X4, X6 |
| `encodeArray`, `decodeArray` | U3 | U3 | X5 |
| `encodeBytes(_:length:)`, `decodeBytes(withReturnedLength:)` | U4 | U4 | X6 |
| `decodeObject(of:forKey:)` (both), `decodeTopLevelObject(of:forKey:)` (both) | S2 | S1, F7 | S4, N7 |
| `decodeTopLevelObject()` | U7 | U7 (past the last value) | U7 (secure coding on) |
| `decodeTopLevelObject(forKey:)` | F7 (a string) | F7 (missing key) | F7 (a probe class, secure coding on) |
| `decodePropertyList(forKey:)` | S7 | S7 (object) | S3 |
| `decodeArrayOfObjects` (both), `decodeDictionary` (both) | S9 | S9 (wrong class) | R12 |
| `failWithError(_:)`, `error` | F4 | F5, F9 | F6, F10 |
| `systemVersion` | A1, A10 | X7 | A2 |
| `version(forClassName:)` | X8 (unarchiver) | X8 (no such class) | X8 (archiver, the base class) |
| the five error constants | C1 | C1 (ranges) | F1 |
| `NSExceptionName` constants, `NSKeyedArchiveRootObjectKey` | C2 | A8 | A8 |
| `NSStringFromClass(_:)` | `compile_func_NSStringFromClass` | Y13 | A1, A2 (nil allowed classes) |
| `NSKeyedArchiver` (the class, its 7 conformances), `init(requiringSecureCoding:)` | A1 | G1 | A9 |
| `init()`, `init(forWritingWith:)`, `init(forWritingWithMutableData:)` | A2 | A2 | A2 (encoding into the data), A8 |
| `archivedData(withRootObject:requiringSecureCoding:)` | A8 | O8, O9 | R1 |
| `archivedData(withRootObject:)` | A8 | A8 | G2 |
| `finishEncoding()`, `encodedData` | A4, A7 | A3, F12 | A10 |
| `outputFormat` | A5 | A6 | A5 (read back) |
| `encodeEncodable(_:forKey:)` | D-1 | D-3 | D-1 |
| `setClassName(_:for:)` (both), `className(for:)` (both) | N1 | N1 (`nil`) | N2 |
| `NSKeyedUnarchiver` (the class, its 7 conformances), `init(forReadingFrom:)`, `init(forReadingFromData:)` | F9 | F1 | F8 |
| `init()`, `init(forReadingWith:)`, `init(forReadingWithData:)` | S6 | F8 | S4 |
| `unarchivedObject(ofClass:from:)` | R1 | R3, F2 | O5 |
| `unarchivedObject(ofClasses:from:)` (both) | O1 | R10 | R11 |
| `unarchivedArrayOfObjects` (both), `unarchivedDictionary` (both) | R11 | R12, R13 | R11 |
| `unarchiveTopLevelObjectWithData(_:)` | R8 | F3 | R8 |
| `unarchiveObject(with:)` | A8 | (Not probed) | A8 |
| `finishDecoding()` | A3 | F11 | F11 |
| `decodeDecodable(_:forKey:)`, `decodeTopLevelDecodable(_:forKey:)` | D-1 | D-4 | D-2 |
| `setClass(_:forClassName:)` (both), `class(forClassName:)` (both) | N4 | N3 | N5, N7 |
| `NSString.init(coder:)`, `NSNumber.init(coder:)`, `NSValue.init(coder:)`, `NSError.init(coder:)` | R1, R4, R5, R6 | R1 (surrogate), R4 (NaN) | R2, R7 |
| `NSNotification.init(coder:)` (entry of `Foundation/NotificationCenter`) | R8 | R8 (no `userInfo`) | R8 (secure) |

`unarchiveObject(with:)` is used in A8 only with a valid archive; `archiveRootObject(_:toFile:)`
and `unarchiveObject(withFile:)` are under "Not probed".

## Ended the process

Each case below ended the oracle host's process on its first run (`nashi-probe-author.md` R64,
`nashi-spec-author.md` R66). The precondition is stated as a property of the receiver and the
inputs; the probes named take the place of the one that ended.

- A6. Setting `outputFormat` of an `NSKeyedArchiver` from `init(requiringSecureCoding: false)`
  to `.openStep`. Precondition: the format set is `.xml` or `.binary`, the two the pages offer.
  Bounded by `a6_set_binary` (`.xml` then `.binary` set, read back, and the archive's format)
  and the A5 probes.
- X8. `version(forClassName:)` on an `NSCoder` subclass that does not override it (the
  receiver of the discarded `x8_version_recording_coder`). Observed: the host ended with
  `NSInvalidArgumentException`, reason "-versionForClassName: only defined for abstract class",
  so the base default raises, like Y2. Precondition: the subclass overrides the method.
  Bounded by `x8_version_coder_short` (a subclass that overrides it, and `systemVersion`) and the
  `x8_version_archiver` and `x8_version_unarchiver` probes.
- F8. `NSKeyedUnarchiver()` (the deprecated `init()`), before any property was read.
  Precondition: none can be given beyond that the initializer is never called; every call ended
  the process. `f8_policies` now reads the policies of `init(forReadingFrom:)` and
  `init(forReadingWith:)` only; the compile probe of `init()` only references it.
- F10. `failWithError(_:)` on an `NSKeyedArchiver` from `init(requiringSecureCoding: true)`,
  after one keyed encode, whose `decodingFailurePolicy` is `raiseException` (the A1 goldens).
  Precondition: the receiver's policy is `raiseException`, as Y2 expects of any coder; under
  `setErrorAndReturn` the call returns (F4 to F6). Bounded by `f10_archiver_before_fail` (the
  same archiver one step short of the call) and the F4 to F6 probes.
- F11. `decodeInteger(forKey:)` on an `NSKeyedUnarchiver` from `init(forReadingFrom:)` after
  `finishDecoding()`, the key present. Precondition: no keyed decode follows `finishDecoding()`
  on the receiver. Bounded by `f11_finish_decoding_error` (`error` after `finishDecoding()`,
  with no decode) and `f11_finish_after_reads`.
- F12. `encode(_:forKey:)` with an `Int` on an `NSKeyedArchiver` after `finishEncoding()`.
  Precondition: no keyed encode follows `finishEncoding()` on the receiver. Bounded by
  `f12_finish_top_keys` (the keys of `$top` after `finishEncoding()`, with no later encode) and
  A10.
- U3. `encodeArray(ofObjCType: "i", count: 0, at:)` on an `NSKeyedArchiver`. Precondition: the
  count is at least 1. Bounded by `u3_array_count_one` (count 1, then a sequential object) and
  `u3_array_round_trip` (count 3).
- X3. `encodeConditionalObject(_:forKey:)` on a direct subclass of `NSCoder` of the probe's own
  that overrides `allowsKeyedCoding` to `true`, `encode(_:)`, `encode(_:forKey:)` and the two
  value methods, but not `encodeConditionalObject(_:forKey:)`. D5's forwarding to
  `encode(_:forKey:)` does not happen. Precondition: the receiver's class does not override
  `encodeConditionalObject(_:forKey:)` itself and is not `NSKeyedArchiver` (which implements it,
  O4). Bounded by `x3_keyed_unkeyed_conditional` (`encodeConditionalObject(_:)` without a key
  on the same subclass), `x2_object_forwarders` and the O4 probes.

## Where the goldens contradict the pages

Each statement below is what the oracle recorded in the public probe named, where it differs from
a documented statement above (PROMPT.md §3, `nashi-implementer.md` R63). The items that still give
the documented answer as the expected one (S1, S2, F3, F5, F7, P10, R3, R11) are answered here.

- D5, X3. The keyed conditional call ends the process on a subclass that only implements
  the keyed object encoder. See "Ended the process" and `x3_keyed_unkeyed_conditional` for
  the corresponding keyless call.
- D11, P8, F6. The failing operation can still return a converted value
  (`p8_int64_as_int32`, `p8_double_as_float`) or an initialized object (`f6_fail_continue`).
  Subsequent reads return zero in those probes.
- D11, F5: `error` is not the first error met. Two `failWithError(_:)` calls in one
  `init(coder:)` (codes 42 and 43) leave `error` with code 43, the second, and a later
  `decodeInteger(forKey:)` of a key holding 5 answers 0 (`f5_fail_twice`).
- D30, F3: `unarchiveTopLevelObjectWithData(_:)` does not throw for data that is not an archive:
  for the empty input and for the ASCII bytes `"hello"` it returns `nil` without a throw
  (`f3_empty`, `f3_ascii`).
- D8, D10, S1, S2, F7, R3, R11: an archived object of a property-list class that matches none of
  the classes asked for is not a decode failure that sets `error`. `decodeObject(of:
  NSString.self, forKey:)` of a key holding an `NSNumber` answers `nil` with no error, and the
  enclosing `unarchivedObject(ofClass:from:)` neither throws nor returns `nil`
  (`s1_wrong_class_in_init`); `decodeTopLevelObject(of: NSString.self, forKey:)` of the same
  answers `nil` without a throw or an error (`f7_top_level_wrong_class`);
  `unarchivedObject(ofClass: NSNumber.self, from:)` of an `NSString` root returns `nil` without
  a throw (`r3_string_as_number`). With the class forms, an `NSData` comes back from
  `decodeObject(of: [NSString.self, NSNumber.self], forKey:)` (`s2_classes_data`) and from
  `decodeTopLevelObject(of: [NSString.self], forKey:)` (`f7_top_level_classes`), and an array
  of `NSNumber`s decodes with `unarchivedObject(ofClass: NSArray.self, from:)` alone
  (`r11_array_without_number`). For a class of the probe's own that is not asked for, the
  documented failure happens: code 4864 of `NSCocoaErrorDomain`, with no `init(coder:)` of the
  class run (`s1_probe_class_in_init`, `s2_classes_probe_class`, `f7_top_level_probe_class`).
- D14, P10: a caller's key starting with `$` is mangled in the archive (`"$x"` is stored as
  `"$$x"`, `"$"` as `"$$"`, `"$version"` as `"$$version"`, `p10_dollar_keys_top`), but reading it
  back with the same key does not find it: `decodeInteger(forKey:)` answers 0 and
  `containsValue(forKey:)` `false` for each of the three (`p10_unusual_keys`).

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named
(`nashi-implementer.md` R62).

- Y1. `archiveRootObject(_:toFile:)` and `unarchiveObject(withFile:)`: they take a path, and a
  probe may not use absolute paths (`nashi-probe-author.md` R20). They would be settled by a probe
  that writes to and reads from a file in a temporary directory, recording only the results, and by
  `unarchiveObject(withFile:)` of a path where no file is (`nil` by D27).
- Y2. The documented exceptions (D15, D25, D27, D28): `unarchiveObject(with:)` and
  `init(forReadingWith:)` with data that is not an archive, `requiresSecureCoding` set to
  `false` after `true` on an unarchiver, an archiver requiring secure coding asked with
  `encode(_:forKey:)` to encode an object of a class that does not adopt `NSSecureCoding`, a
  range or coercion failure and `failWithError(_:)` under the policy `raiseException`. Each would
  end the process; the pages say what happens. The same failures under `setErrorAndReturn` are
  items (P7, P8, F4 to F6).
- Y3. The delegates and the substitution methods (see "Not in this area").
- Y4. Coding from several threads at once: no page says whether a coder may be shared. It would
  be settled by two threads encoding into one archiver.
- Y5. `decodeArray(ofObjCType:count:at:)` and `decodeValue(ofObjCType:at:...)` with the type code
  `@` (objects through the value methods), which [Com] says not to do; and the value methods
  with a type code of more than one type. They would be settled by those calls on a keyed
  archiver, with `nashi-probe-author.md` R64 if the process ends.
  Also try `#`, `:`, `*`, `^v` and a structure containing an array of pointers on both write
  and read. Nashi rejects types containing pointers before copying bytes in either direction
  (D6, D14). The keyed object methods use references in the object table (D19).
  For `NSValue`, try archiving `init(pointer:)`, `init(nonretainedObject:)` and a structure
  holding an array of pointers, then decoding any resulting archives. Nashi stops before
  writing a pointer-bearing value and returns `nil` from `init(coder:)` for such a type.
- Y6. The deprecated `decodeValue(ofObjCType:at:)` without a size: it writes through a pointer of
  unknown capacity. It would be settled by a call with a buffer large enough for the type code
  `i`, compared with the sized form of U2.
- Y7. Archives made by another system or another version (D12, `systemVersion` of an old
  archive), and archives large enough to matter for time: no such archive can be part of a probe
  without copying one in.
- Y8. `description` and `debugDescription` of the coders: they hold addresses. They would be
  settled by a comparison after the addresses are replaced by a fixed text.
- Y9. A coder passed as a `CVarArg` (formatting with `%@`): the area that takes the format
  members.

- Y10. Moved to the items Y10 and Y10a under "Unspecified" (section Y). The carrier's choices
  are stated there. Interchange with an archive made on another platform stays unverified (Y7).
  Nashi stores the fixed-size bytes for the U2 and U3 values in the order of the little-endian
  targets.
- Y11, Y12, Y14, Y15. Moved to the items of the same names under "Unspecified" (section Y);
  the nested containers of Y12 are R12 (a) to (g), and the element outside a reader's list is
  S10. The carrier's choices, kept until the goldens answer: a fresh reader reports the
  writer's 2000; a secure reader checks the allowed classes on every read, requires a list for an
  object of a class that is not a property-list type, checks the class of the cached instance of
  a shared reference (keeping identity), remembers an initializer's failure for its reference and
  throws it again without a second initialization, and reports a malformed table, null marker or
  reference as corrupt input (4864) with a diagnostic of its own; dates and data are native
  property-list leaves (Foundation/PropertyList D2), binary dates keep the interval's bits and XML
  dates have whole-second precision (Foundation/PropertyList A4); an application subclass keeps
  its own class name, the number's value going in a separate scalar, and only the storage of the
  Foundation and Swift bridges takes the public class name (R1, R2, R4, R7, Foundation/NSError
  D36).

## For the implementer

The baseline is followed by the carrier `Foundation/NSCodingSources` (ADR-0055). The base
declarations live with Formatter in FoundationEssentials. The keyed coders use the existing
property-list implementation, including its binary and XML UID support (the adaptations of
Apple's swift-corelibs-foundation in `CFBinaryPList.swift` and `CFPropertyList*.swift`).
The carrier's target programs are Coders and Archives. The later area item owns the
target listing as the line `Foundation/NSCodingListing`. The probes still to come with their
goldens are those of P12, U3 (doubles), U7, F7 (a, b), R12 (a to g), S10, X8, Y10, Y10a,
Y10b, Y11, Y12, Y13, Y14 and Y15.

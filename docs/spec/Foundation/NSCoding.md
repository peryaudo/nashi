<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSCoding

**Ten-entry replacement (ADR-0140): done.** At main `f92c5468a` each of the ten
entry blocks is byte for byte main's (keys, order and values), and no listing
entry names the compile probes kept for them (see
[Target dependencies](#target-dependencies)).
The merge base `5fbbee64e` holds none of the ten, so `git diff main...HEAD` shows
them as added; compare the two files' entries to check them.
A trial merge (`git merge-tree`) reports no conflict in
`api-docs/Foundation.json`. It does report conflicts in this memo and in other
files, so it does not show that the branch lands.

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
the oracle's build refused" and "Ended the process" rest on oracle runs of this area
(its build diagnostics and the probes it reported as ending the process), and those under "Where
the goldens contradict the pages" on the goldens of the public probes named there. The answers
under "Unspecified" also cite public goldens. Coder error numbers there refer to
`NSCocoaErrorDomain` unless a different domain is named. Where a documented statement and
a golden disagree, the golden decides (PROMPT.md §3), and the statement says so.

The baseline used the official toolchain's Foundation on Linux (PROMPT.md §7.6).
With `Foundation/NSCoding` in `conformance/TARGET_AREAS.txt`, the same probes now
exercise Nashi's Foundation on the target (PROMPT.md §6.3).
The previous public conformance run (`make conform FILTER=Foundation/NSCoding`) reported
`Foundation/NSCoding: public 614/614 PASS` on the Nashi target. It covers the
baseline probes, the Y3 class getter probes, the Y15 secure coding and string
subclass probes, the later collection and value coding probes
(Y16–Y19), and the six file archive probes (Y1), including `y1_file_invalid_root`
and `y1_file_corrupt_member`. It also covers the secure coding flag
transitions and setter preconditions in S11 and the WritingOptions raw-value
probes described under Target dependencies.

The five later secure-coding probes cover shared references and the three
Y15 subclass round trips. With all five included,
`make conform FILTER=Foundation/NSCoding` reported `public 619/619 PASS`
on the Nashi target. The decimal round trip uses
[`NSDecimalNumber.init(mantissa:exponent:isNegative:)`](https://developer.apple.com/documentation/foundation/nsdecimalnumber/init(mantissa:exponent:isnegative:)),
which Nashi implements using the corresponding initializer in Apple's
swift-foundation Decimal implementation.

The oracle answers and remaining coverage gaps are recorded in
[Unspecified](#unspecified-by-the-pages-and-answers-from-public-probes) and
[Not probed](#not-probed).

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
| [CKA] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/classforkeyedarchiver (fetched 2026-12-13; its entry is `NSObject.classForKeyedArchiver` of `Foundation/PropertyList`) |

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
  detected and mangled, which only costs time [G-Ar], [G-Ob]. Where a write lands that `classForKeyedArchiver` [CKA] makes through the
  archiver encoding its object is not said; `y3_getter_writes` records it (Y3 in "Not probed" gives the probe and its other cases). The goldens contradict part of this; see "Where the goldens contradict the pages".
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
  policy that raises) [KUm `requiressecurecoding`]. S11, Y10b and the
  Foundation/NotificationCenter probes `c1_archive_keyed` and `c3_archive_no_object`
  record successful decoding after turning off the initial secure default.
  See “Where the goldens contradict the pages” for the transitions in S11.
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
  of `$objects` that are strings, in order. Y10, Y10b, Y14, Y15 and Y17 also record numbers,
  data, arrays and dictionaries in the object table. Their `describe` helpers record
  `NSNumber.doubleValue`, so the numeric fields alone cannot distinguish integer and
  floating-point encodings. They use `<ref>` for anything outside the recognized kinds.
  This preserves the position of each reference but leaves its target index unknown.
  Where an item asks about the format, probes that record a prefix decode at most the
  first eight bytes as a string.
- **Malformed archives.** A probe builds bad input from constants: an empty `Data`, the bytes of
  a short ASCII string, a property list that is not an archive (from
  `PropertyListSerialization.data(fromPropertyList:format:options:)` of a dictionary of its own),
  a real archive with one value replaced (`$archiver`, `$version`, `$top`, Y12(e) or Y19), and a real
  archive cut to half its length. The archive it alters is one it made in the same probe.
- **Errors.** Probes record the `domain` and `code` of `error as NSError`. S10, Y12(e) and Y19
  also record error text. Where an item asks for the keys of `userInfo`, the probe sorts
  them. A separate `Bool` records whether the call threw.
- **Numbers.** `Int`, `Int32`, `Int64` and `UInt32` are recorded as integers, except values
  beyond 2^53 in magnitude (`Int64.max`, `Int64.min`), which are generally recorded as decimal
  text. X8 records the keyed coders' `NSNotFound` as an integer and checks equality separately.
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
- **The probe's own classes.** Custom coding classes generally inherit from `NSObject` and
  adopt `NSSecureCoding` or `NSCoding`. Y15 and Y17 exercise inherited coding methods.
  Y15 also exercises overrides on string and error subclasses.
  The Swift module name can differ between platforms. Y13 checks it against
  `String(reflecting:)` for the top-level class and replaces the module token in the nested
  name. Where an archive needs a fixed name, the probe sets it with the instance method
  `setClassName(_:for:)` of its archiver. For example, `y15_error_archive` records the mapped
  `$classname`.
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
- **Building on Linux.** A baseline build failure leaves the oracle observation intact.
  For example, `y13_objc_named_class` uses `@objc(NSCProbeNamedY13R2)` and records that name
  on the simulator (Y13). The Linux baseline could not build that probe (`docs/known-gaps.md`).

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
  build (the goldens of their compile probes). The calls through `NSCoder` also build in P12.

## Unspecified by the pages and answers from public probes

### Y1: file archives

- A successful write creates a property list file and returns true. Reading it
  restores the original string as an NSString (`y1_file_round_trip`).
- Writing under a missing parent returns false and creates neither the parent
  nor the file. The enclosing directory stays empty (`y1_file_missing_parent`).
- A missing input file returns nil, as documented in D27 (`y1_file_missing_input`).
  A readable file containing non-archive bytes also returns nil
  (`y1_file_malformed_data`).
- A file with a valid archive envelope and an integer in place of the root
  reference under `$top` returns nil (`y1_file_invalid_root`). The target
  uses a top-level read to turn a root decoding error into nil.
- Writing an array with a member whose `init(coder:)` returns nil succeeds.
  Reading that file through `unarchiveObject(withFile:)` returns nil for the
  whole array (`y1_file_corrupt_member`).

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
  Y13 records the latter two raw values (`y13_exception_names`).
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
- P12. With the receiver statically typed as `NSCoder`, the oracle accepts both
  `encodeCInt(_:forKey:)` and `decodeCInt(forKey:)`. With secure coding on,
  `p12_cint_roundtrip` reads back 123, `p12_cint_as_int64` reads a C integer as `Int64` (−7),
  `p12_cint_from_int64` reads `Int64(5)` as a C integer (5), and `p12_cint_absent` reads 0
  for an absent key after storing 4 under another key. All four stored values fit in `Int32`.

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
- `o1_secure_shared_array` and `o1_secure_shared_uuid` encode the same
  object under two top-level keys with secure coding required. The reader
  requires secure coding for both reads and uses the same allowed classes
  each time. The probes record payload and error after each read, and
  compare the identity of both results when both decode successfully.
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
- U3. `encodeArray(ofObjCType:count:at:)` and `decodeArray(ofObjCType:count:at:)` with
  matching types and counts. In `u3_array_count_one` and `u3_array_round_trip`, `Int32` arrays
  (type `i`) of lengths one and three round-trip. A following object is readable. In
  `u3_array_doubles`, type `d` with count 2 gives back `[1.5, 2.5]` bit for bit. For count 0
  see "Ended the process".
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
- U7. After encoding one sequential `NSString` on an insecure archiver,
  `decodeTopLevelObject()` returns `"x"` on the deprecated reader with `setErrorAndReturn`
  (`u7_keyless_first`) and on a secure reader (`u7_keyless_secure`). A second call on the
  deprecated reader returns `nil` (`u7_keyless_past_end`). None throws or leaves an error.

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
- R12. The array probes call `unarchivedArrayOfObjects(ofClasses:from:)`. The dictionary
  probes call `unarchivedDictionary(keysOfClasses:objectsOfClasses:from:)` with `NSString`
  keys. Each call throws `NSCocoaErrorDomain` 4864 even though the lists include the
  nested container and leaf classes. Depth counts containers inside the root.

  | Root | One level | Two levels |
  |---|---|---|
  | Array | `[[1], [2, 3]]` (`r12_nested_classes`) | `[[[1]]]` (`r12_nested_c`) |
  | Array | `[["a": 1]]` (`r12_nested_a`) | `[[["a": 1]]]` (`r12_nested_b`) |
  | Dictionary | `["k": [1]]` (`r12_nested_d`) | `["k": [[1]]]` (`r12_nested_f`) |
  | Dictionary | `["k": ["j": 1]]` (`r12_nested_e`) | `["k": ["j": ["i": 1]]]` (`r12_nested_g`) |

  The single-class call `unarchivedArrayOfObjects(ofClass: NSNumber.self, from:)` also
  throws 4864 for `[[1], [2, 3]]` (`r12_nested_as_numbers`).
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
- S4. `decodeObject(of:forKey:)` on an unarchiver with `requiresSecureCoding` off (the deprecated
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

- S10. Inside `init(coder:)` of a securely decoded holder, the probes call
  `decodeArrayOfObjects(ofClasses:forKey:)` or
  `decodeDictionary(withKeysOfClasses:objectsOfClasses:forKey:)`. The one-call probes archive
  the collection itself with secure coding on and call `unarchivedArrayOfObjects(ofClasses:from:)`
  or `unarchivedDictionary(keysOfClasses:objectsOfClasses:from:)`. Each list contains only
  `NSString.self` except in the last row, where the key list also contains `NSNumber.self`.
  `Node` is an application class adopting `NSSecureCoding` and, for the key, `NSCopying`.

  | Input | Inside the initializer | One call | Observed result |
  |---|---|---|---|
  | `["a", 1]` | `s10_a_leaf_outside_list` | `s10_h_onecall_array_leaf` | Both elements |
  | `[Node, "s"]` | `s10_b_node_beside_string` | `s10_i_onecall_array_node` | 4864, `NS.objects` |
  | `[1: "v"]` | `s10_c_number_key` | `s10_j_onecall_dictionary_number_key` | Number key and string value |
  | `[Node: "v"]` | `s10_d_node_key` | `s10_m_onecall_dictionary_node_key` | 4864, `NS.keys` |
  | `["k": 1]` | `s10_e_leaf_value` | `s10_n_onecall_dictionary_number_value` | String key and number value |
  | `["k": Node]` | `s10_f_node_value` | `s10_k_onecall_dictionary_node_value` | 4864, `NS.objects` |
  | `["k": 1]`, number on key list | `s10_g_value_class_on_key_list` | `s10_l_onecall_dictionary_value_class_on_key_list` | String key and number value |

  Both readers give the result shown in each row. The successes have no error or throw.
  Both return the number even when it is absent from both lists (S10 e,n), so the last
  row alone cannot establish whether the key list also admits values.
  In each refusal `Node.init(coder:)` runs zero times. Inside the holder the result is `nil`
  with `coder.error` set, and the outer read throws. The one-call refusals throw directly.
  All these errors have domain `NSCocoaErrorDomain` and code 4864.

  The inner reads and the one-call readers record the localized description “The data
  couldn’t be read because it isn’t in the correct format.” Their debug descriptions
  identify the unexpected node class under the key in the table. In the recorded text,
  the allowed classes appear as `NSString` then `NSArray` for array elements (b,i) and
  `NSDictionary` then `NSString` for dictionary keys (d,m) and values (f,k). The probes replace
  the module name and hexadecimal addresses with `<module>` and `0x?` and remove bracketed
  paths. For the outer throw the holder probes record only the domain and code.

- S11. `requiresSecureCoding` transitions (D28, Y10b), on an unarchiver from
  `init(forReadingFrom:)` unless said otherwise. Set to `false` when fresh and read back
  (`s11_a_false_fresh_flag`); then decode a class that adopts only `NSCoding`
  (`s11_b_false_fresh_decode`), with the same decode on an untouched reader as the control
  (`s11_c_default_decode`): an object or `nil` and the error tells whether the assignment took
  effect. Set to `true` and read back (`s11_d_set_true`), then to `false`
  (`s11_e_true_then_false`). Read a keyed integer and read the flag, on a reader from each
  initializer (`s11_f_read_flag`, `s11_k_with_read_flag`). On a reader from
  `init(forReadingWith:)`, set `true` and then `false` (`s11_h_with_true_then_false`;
  `s6_set_secure` is one step short). Set `true` and then read a keyed integer and the flag, on
  a reader from each initializer (`s11_m_true_then_read`, `s11_l_with_true_then_read`). Each
  assignment or decode may raise (D28) and end the process; assignment after a read does (see
  “Ended the process”).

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
  Observed in `f7_forkey_missing`, `f7_forkey_node`. (a) A key absent from the archive gives `nil`
  with no throw and no error. (b) Without a class argument, `decodeTopLevelObject(forKey:)`
  of a `Node` throws 4864 before any initialization and leaves `error` at `nil`.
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
- X8. The keyed coder probes call `version(forClassName:)` through an `NSCoder` reference.
  In `x8_version_archiver` (after one keyed encode) and `x8_version_unarchiver` (before
  decoding the root), the method gives 1 for `"NSString"` and `NSNotFound`
  (9223372036854775807) for `"probe.NoSuchClass"`. In `x8_version_coder_short` the probe's
  override supplies 3 and `NSNotFound` respectively. Its inherited `systemVersion` is 1000.
  Calling the inherited `version(forClassName:)` ended the process (see below).
  In `x8_version_archiver_classes` and `x8_version_unarchiver_classes`, both keyed coders
  return 1 for `NSString` and 0 for each of `NSArray`, `NSNumber`, `NSDictionary` and `NSData`.
  Thus a known class can have version 0. The unknown name above gives a distinct result.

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

The archive probes read the property list with `PropertyListSerialization` (see
`Foundation/PropertyList`). The recording coders observe `encode(with:)` separately,
and in Y18 also `init(coder:)` ([Cg]).

- Y10. Each probe archives one root object. The eight initial inputs are
  `NSString(string: "abc")`, `NSMutableString(string: "abc")`, `NSArray(array: [1, "a"])`,
  `NSDictionary(dictionary: ["k": 1])`, `NSValue(range: NSRange(location: 2, length: 3))`,
  `NSError(domain: "probe.e", code: 7, userInfo: ["k": "v"])`,
  `NSNotification(name: Notification.Name("probe.n"), object: nil, userInfo: ["k": 1])` and
  `NSMeasurement(doubleValue: 1.5, unit: UnitLength.meters)`. Each object is the root of
  `archivedData(withRootObject:requiringSecureCoding:)` with secure coding off. All ten
  binary archives have `$archiver` equal to `"NSKeyedArchiver"`, `$version` 100000, `$top`
  containing only a `root` reference, and `$objects` starting with `"$null"`. Each object
  dictionary below also has a `$class` reference. The class dictionaries name the class in
  `$classname` and list it followed by its ancestors through `NSObject` in `$classes`.

  - `y10_archive_string` has just `["$null", "abc"]`. The non-ASCII string in
    `y10_archive_string_nonascii` is also a leaf, with `["$null", "café ü"]` as the table.
    In `y10_archive_mutable_string` the dictionary holds `NS.string` inline (`"abc"`),
    followed by the `NSMutableString` class
    dictionary with `NSString` and `NSObject` as ancestors.
  - `y10_archive_array` has `NS.objects` with two references, leaves 1 and `"a"`, then the
    `NSArray` class dictionary. In `y10_archive_dictionary`, `NS.keys` and `NS.objects` each
    contain one reference, followed in the table by `"k"`, 1 and the `NSDictionary` class.
  - `y10_archive_value_range` has `NS.special` 4, `NS.rangeval.length` and
    `NS.rangeval.location` references, then the numbers 3 and 2 and the `NSValue` class.
  - `y10_archive_error` has `NSCode` 7 and references `NSDomain` and `NSUserInfo`.
    `y10_archive_notification` has references `NS.name`, `NS.object` and `NS.userinfo`.
    Each table continues with the domain or name string, the user-info dictionary in the
    form above, its key and value, the `NSDictionary` class and finally the `NSError` or
    `NSNotification` class.
  - `y10_archive_measurement` has `NS.value` 1.5 and an `NS.unit` reference. The unit has
    `NS.specifier` 1280 and references `NS.symbol` and `NS.converter`. Next come `"m"`, a
    converter with `NS.coefficient` 1 and `NS.constant` 0, then the classes
    `NSUnitConverterLinear` (through `NSUnitConverter`), `NSUnitLength` (through `NSDimension`
    and `NSUnit`) and `NSMeasurement`.
  - `y10_archive_measurement_mass` archives 7.5 grams in the same layout. The changes are
    `NS.value` 7.5, `NS.specifier` 1536, the symbol `"g"`, `NS.coefficient` 0.001 and the
    unit class `NSUnitMass` (through `NSDimension` and `NSUnit`). The constant remains 0.
  - The following `y10_archive_unit_` probes use the same eight-entry binary layout
    with `NS.value` 1.5. The table gives the suffix of each probe name. The numeric
    fields pass through `NSNumber.doubleValue`, which does not identify the scalar
    overload that wrote them.

    | Probe suffix | Unit symbol | NS.specifier | NS.coefficient | NS.constant |
    |---|---|---:|---:|---:|
    | `celsius` | °C | 2560 | 1 | 273.15 |
    | `centimeters` | cm | 1281 | 0.01 | 0 |
    | `degrees` | ° | 256 | 1 | 0 |
    | `hertz` | Hz | 4096 | 1 | 0 |
    | `joules` | J | 3074 | 1 | 0 |
    | `kelvin` | K | 2562 | 1 | 0 |
    | `kilograms` | kg | 1537 | 1 | 0 |
    | `kilometers` | km | 1282 | 1000 | 0 |
    | `liters` | L | 2816 | 1 | 0 |
    | `meters_per_second` | m/s | 2304 | 1 | 0 |
    | `miles` | mi | 1287 | 1609.344 | 0 |
    | `minutes` | min | 1029 | 60 | 0 |
    | `pascals` | N/m² | −1 | 1 | 0 |
    | `seconds` | s | 1030 | 1 | 0 |
    | `square_meters` | m² | 512 | 1 | 0 |
    | `watts` | W | 1792 | 1 | 0 |

  - The four `y10_specifiers_` probes complete the predefined properties of
    the original four [Measurement](Measurement.md) unit classes. Each record
    gives the specifier, coefficient and constant in that order. Here are the
    specifiers by record key.

    | Probe | Property and NS.specifier |
    |---|---|
    | `y10_specifiers_length` | megameters −1, hectometers −1, decameters −1, decimeters 1290, millimeters 1283, micrometers 1291, nanometers 1292, picometers 1284, inches 1286, feet 1285, yards 1288, scandinavianMiles 1298, lightyears 1289, nauticalMiles 1293, fathoms 1294, furlongs 1295, astronomicalUnits 1296, parsecs 1297 |
    | `y10_specifiers_mass` | decigrams −1, centigrams −1, milligrams 1542, micrograms 1541, nanograms −1, picograms −1, ounces 1538, pounds 1539, stones 1540, metricTons 1543, shortTons 1544, carats 1545, ouncesTroy 1546, slugs −1 |
    | `y10_specifiers_duration` | hours 1028, milliseconds 1031, microseconds 1032, nanoseconds 1033, picoseconds −1 |
    | `y10_specifiers_temperature` | fahrenheit 2561 |

    The recorded coefficients include zero for nanometers and nanoseconds.
    For conversion and encoding Nashi retains the precision of Measurement's
    `units_table_length`, `units_table_mass`, `units_table_duration`,
    `units_duration_subsecond` and `units_table_temperature`. For example,
    both of those nano units have coefficient 1e−9 there.

  - `y10_archive_custom_converters` records two object tables. Both units have
    symbol `q`, constant 0 and specifier −1. Their coefficients are 1 and 4
    respectively. Both class dictionaries name the subclass
    in `$classname` and first in `$classes`. The module prefix belongs to
    the application that declared the subclass (Y13); the probe replaces any
    `<module>.` prefix by the literal `<module>.` and keeps the class name and the
    superclass chain.
  - `y10_custom_unit_roundtrip` securely archives and reads a hand-made
    `UnitLength` with symbol `m` and linear coefficient 1, then repeats the
    round trip with `UnitLength.meters`. Both decoded units have symbol `m`,
    compare equal to `meters` and convert 1000 to 1000 in base units. The
    probe does not inspect `NS.specifier`.
- Y10a. A `RecordingCoder` logs the calls from `encode(with:)` for the eight initial inputs
  and the non-ASCII string.
  The subclass overrides `allowsKeyedCoding` to `true`, and also overrides `encode(_ object: Any?,
  forKey:)`, `encodeConditionalObject(_:forKey:)`, the keyed `encode` of `Bool`, `Int`, `Int32`,
  `Int64`, `Float` and `Double`, `encodeBytes(_:length:forKey:)`, `encode(_:)`,
  `encodeValue(ofObjCType:at:)` and `requiresSecureCoding`, which answers `false`. For each call
  the log keeps the method, the key and the scalar value. For an object it keeps only which of
  these it is: `NSString`, `NSNumber`, `NSArray`, `NSDictionary`, `NSData`, other, or `nil`.
  Observed in `y10a_calls_string`, `y10a_calls_mutable_string`, `y10a_calls_array`,
  `y10a_calls_dictionary`, `y10a_calls_value_range`, `y10a_calls_error`,
  `y10a_calls_notification`, `y10a_calls_measurement`. No class ended the process on the
  recording coder. A string and a mutable string each make one call, `encodeBytes` under
  `NS.bytes` with the three bytes `[97, 98, 99]`. In `y10a_calls_string_nonascii`, `"café ü"`
  makes one call under the same key with its eight UTF-8 bytes
  `[99, 97, 102, 195, 169, 32, 195, 188]`. The other logs give these calls in order.
  Object calls use `encode(_:forKey:)`.

  | Receiver | First call | Second call | Third call |
  |---|---|---|---|
  | Array | `NS.object.0` NSNumber | `NS.object.1` NSString | — |
  | Dictionary | `NS.key.0` NSString | `NS.object.0` NSNumber | — |
  | Range | `NS.special` Int 4 | `NS.rangeval.length` NSNumber | `NS.rangeval.location` NSNumber |
  | Error | `NSCode` Int 7 | `NSDomain` NSString | `NSUserInfo` NSDictionary |
  | Notification | `NS.name` NSString | `NS.object` nil | `NS.userinfo` NSDictionary |
  | Measurement | `NS.value` Double 1.5 | `NS.unit` other | — |

  Both immutable strings send `NS.bytes` to the recording coder and appear as string
  leaves in Y10. The mutable string also sends `NS.bytes`, but its archive stores
  `NS.string` inline in an object dictionary. The collections send
  each key and value separately under indexed names. In Y10 the array has one
  `NS.objects` array and the dictionary has parallel `NS.keys` and `NS.objects` arrays.
- Y10b. `encodeEncodable(_:forKey:)` of an `Int` succeeds. In `y10b_archive_scalar` and
  `y10b_archive_scalar_negative` the binary archive has the Y10 archiver and version, one
  reference under `s` or `n` in `$top`, and `$objects` equal to `["$null", 7]` or
  `["$null", -3]` respectively. In `y10b_calls_scalar` a recording `NSKeyedArchiver` subclass
  sees one call for 7, the keyed object encoder with an `NSNumber` under `s`.
  In `y10b_encodable_scalar_roundtrip` none of the three encodes throws. After
  setting `requiresSecureCoding` to false on a fresh reader, the probe reads
  `true`, `1.5` and a pair equal to the original with `decodeTopLevelDecodable`.
- Y11. `systemVersion` is 2000 on a fresh reader from `init(forReadingFrom:)`
  (`y11_fresh_reader`) and on one from `init(forReadingWith:)` (`y11_deprecated_reader`).
  It stays 2000 after `decodeObject(of: NSString.self, forKey: NSKeyedArchiveRootObjectKey)`
  returns `"s"`. With a longer string archived without requiring secure coding,
  `y11_other_string` also reads 2000 before decoding. See X8 for class versions.
- Y12. The readers in (a) through (d) start with `init(forReadingFrom:)` and secure coding on.

  - (a) `y12_a_unlisted_node` reads an application object with `decodeObject(forKey:)`,
    without an allowed list. It returns `nil` with error 4864 and zero initializations.
    In `f7_forkey_node` the initializer also never runs, but `decodeTopLevelObject(forKey:)`
    throws 4864 and leaves the reader's `error` at `nil`. The unchecked string read in S5
    succeeds.
  - (b) `y12_b_second_class` reads a key allowing `Node`, then the same key allowing
    `NSString`. The first succeeds without error, the second returns `nil` with 4864.
    The initializer runs once in total.
  - (c) `y12_c_remapped_class` writes a single node under `a` and `b`. With its archived name
    mapped to `Node`, reading `a` succeeds. After remapping to `Node2`, reading `b` allowing
    `Node2` gives `nil` and 4864. Reading `b` again allowing `Node` also gives `nil` and
    4864, with the first error already present. Neither read returns the first instance.
    `Node` initializes once and `Node2` never initializes. The last read cannot establish
    whether the original class would succeed before the error (D11).
  - (d) In `y12_d_failing_twice`, `init(coder:)` calls `failWithError(_:)` and returns an
    instance. The first `decodeTopLevelObject(of:forKey:)` throws the supplied error
    (domain `probe.y12`, code 9). The second call for that key returns an object without
    throwing. The initializer ran only once across both calls. The probe records the
    errors caught by the caller and leaves the unarchiver's `error` property unobserved.
  - (e) The probes edit a binary archive of `"abc"`, serialize again and call
    `unarchivedObject(ofClass: NSString.self, from:)`. The edits to `$objects[0]` and
    `$top.root` both report `edit_applied` true after reading back the changed entry
    before serialization. The error records include the domain, code and localized
    description. These probes omit the debug description.
    - `y12_e_objects_replaced` puts `"x"` in place of `$objects`. The read throws
      `NSCocoaErrorDomain` 4864 with the same localized description as S10.
    - `y12_e_null_replaced` sets `$objects[0]` to `"y"`. The read returns `"abc"` without
      throwing.
    - `y12_e_root_integer` replaces the root reference in `$top` with the integer 99.
      The read throws `NSCocoaErrorDomain` 4865 with the localized description
      “The data couldn’t be read because it is missing.”
- Y13. In `y13_class_names`, `NSStringFromClass(_:)` ([Names]) gives `"NSObject"` for
  `NSObject`. The top-level Swift class has the module of `String(reflecting:)`, a dot and
  `NSC_y13_class_names_Top`. The class nested in an enum has no dot. Replacing the module's
  length and name by `<module>` gives `_TtCO<module>25NSC_y13_class_names_Outer5Inner`.
  `y13_objc_named_class` returns the explicit Objective-C name `NSCProbeNamedY13R2`.
  In `y13_exception_names` the raw values of `NSExceptionName.invalidArgumentException`
  and `.rangeException` are `NSInvalidArgumentException` and `NSRangeException`.
- Y14. The object-table probes bridge Swift `Date` to `NSDate` and `Data` to `NSData`
  before archiving with secure coding on. Both binary and XML archives have the Y10
  archiver, version and root reference.
  In `y14_date_binary` and `y14_date_xml`, `$objects` holds `"$null"`, a dictionary with
  a `$class` reference and `NS.time` 12345.5, then the `NSDate` class dictionary with
  `$classes` equal to `["NSDate", "NSObject"]`. In `y14_data_binary` and `y14_data_xml` the
  table holds only `"$null"` and a data leaf with bytes `[1, 2, 3]`.
  `unarchivedObject(ofClass: NSDate.self, from:)` preserves the fractional interval 0.75
  from XML (`y14_decode_xml_fraction`). The binary reads in `y14_decode_1e300`,
  `y14_decode_minus_1e300`, `y14_decode_infinity`, `y14_decode_minus_infinity` and
  `y14_decode_nan` report `1e+300`, `-1e+300`, `inf`, `-inf` and `nan` respectively as text.
  None of the six reads throws.
- Y15. In the first group each application subclass inherits the coding methods. The writer sets a fixed
  name for the subclass with `setClassName(_:for:)` and archives the root without requiring
  secure coding. The secure reader maps that name back with `setClass(_:forClassName:)`
  and calls `decodeObject(of:forKey:)` with the subclass, `NSString` and `NSNumber` allowed.

  - `y15_string_archive` and `y15_mutable_string_archive` have the Y10 string leaf and
    `NSMutableString` dictionary respectively. Neither names the subclass.
    `y15_string_decode` and `y15_mutable_string_decode` return a string `"abc"` of length 3
    without error. Neither result is an instance of the application subclass. Both reads
    explicitly allow `NSString` alongside the subclass.
  - In `y15_array_archive`, the two `NS.objects` references precede the leaves `"a"` and 1
    in the table. The last entry names `NSArray` and lists `["NSArray", "NSObject"]`.
    In `y15_dictionary_archive`, the entire recorded object table matches
    `y10_archive_dictionary`, including the leaves `"k"` and 1, `$classname` of
    `NSDictionary` and `$classes` of `["NSDictionary", "NSObject"]`. Neither archive
    contains the assigned subclass name. The allowed lists omit the respective collection
    base classes. Both `y15_array_decode` and `y15_dictionary_decode` return `nil` with
    error 4864.
  - `y15_error_archive` records `NSCode` 5, `NSDomain` and `NSUserInfo` references, the
    domain `"probe.y15"` and a class dictionary with only `$classname` equal to the mapped
    name `"probe.y15.error.Sub"`. `y15_error_decode` returns `nil` with error 4864.
  - Construction of the `NSNumber` subclass ended the process before archiving (see below).

  Both `y15_h_` probes override the class property `supportsSecureCoding` to return
  true. Both require secure coding on write and read and allow the subclass and
  its base class on read.

  - `y15_h_error_subclass_secure` writes an `NSError` subclass under a new name
    without error. With no mapping back, the reader returns nil and reports an
    error. After mapping the name to the subclass on a fresh reader, the result
    is an instance of that subclass with code 9 and the reader reports no error.
    The probe records only the presence of an error on the first read.
  - `y15_h_string_subclass_secure` overrides `encode(with:)` and `init(coder:)`
    as well as `length` and `character(at:)`. With no name mapping and with
    matching mappings on both sides, the result is an `NSString` with value
    `"hello"` outside the application subclass. Neither writer nor reader
    reports an error. The probe does not record which coding methods ran.

  The seven `y15_i_*` probes use a nonsecure writer and map the archived name
  back to the `NSError` subclass on read. All seven writes succeed.

  - With a secure reader and an override returning true,
    `y15_i_override_base_only` and `y15_i_override_sub_only` return the
    subclass with code 9 and no reader error.
  - With a secure reader and inherited secure coding support,
    `y15_i_plain_base_only`, `y15_i_plain_sub_only` and `y15_i_plain_both`
    return nil and report error 4864.
  - `y15_i_override_insecure_reader` and `y15_i_plain_insecure_reader`
    both return the subclass with code 9 and no reader error.

  `y15_inherited_secure_error_hierarchy` and
  `y15_inherited_secure_object_hierarchy` write the subclass under its original
  name and record the archived class list. The secure reads allow both the
  subclass and its base and record the returned type, payload and error.
  The first subclass inherits secure coding from `NSError`. The second
  inherits it from an application class that adopts `NSSecureCoding`.
  Both archives record the expected subclass, superclass and `NSObject`.
  Both secure reads return nil with error 4864. Together with the renamed
  class cases above, these observations support checking that the application class
  declares secure coding itself, regardless of the archive's class-name
  mapping or superclass list. Nashi checks the declaration on the resolved
  application class before allocation. Foundation classes can inherit secure
  support. The secure reads in [Locale](Locale.md) U26, [URLRequest](URLRequest.md)
  U28–U30, and [URLResponse](URLResponse.md) O6 cover an autoupdating locale,
  mutable requests, and HTTP responses. A later reference checks the cached
  instance against the current allowed classes and its secure-coding flag
  (D8, D19). Private storage classes returned by a class cluster can inherit
  that flag. In `o1_secure_shared_array` and `o1_secure_shared_uuid`, both
  reads succeed and return the same instance.

  `y15_secure_decimal_number`, `y15_secure_mutable_ordered_set` and
  `y15_secure_mutable_attributed_string` require secure coding on both
  write and read. They record which stage reports an error, whether the
  result belongs to the requested subclass, and its payload. The allowed
  lists include the corresponding base class. All three reads return the
  requested subclass and preserve its numeric value, member order, or
  text and attributes, respectively.
  Nashi keeps `NSDecimalNumber` as its default archive class so a secure
  round trip can restore that type. The decimal probe records the restored
  type and `doubleValue`.

  `y15_string_inherited_character_plain` and
  `y15_string_inherited_character_mapped` archive a leaf string subclass
  that inherits `character(at:)` from an application superclass with its
  own UTF-16 storage. They record the class names written, whether the string
  appears as a property-list leaf and whether the write failed.
  Both writes succeed and store the text as a property-list string without
  writing a class record.

  A separate probe, `y15_error_empty_user_info`, securely round-trips
  `NSError` itself. With nil, empty and one-entry user info, the decoded
  dictionaries have counts 0, 0 and 1 respectively. All three results retain
  domain `probe.y15` and code 2. The probe does not inspect the archive fields.

### Collection and value coding members

[Cg] and [SC] identify adopters. The initializer pages for
[NSData](https://developer.apple.com/documentation/foundation/nsdata/init(coder:)) and
[NSDate](https://developer.apple.com/documentation/foundation/nsdate/init(coder:)) give
declarations only. Each probe name in Y16–Y19 cites the corresponding public golden
at `conformance/goldens/Foundation/NSCoding/<probe>.json`.

#### Y16. XML object tables

Each probe sets `outputFormat` to `.xml` on an `NSKeyedArchiver(requiringSecureCoding: false)`,
encodes one root, finishes and reads the property list. All six reads report XML with
`$archiver` equal to `NSKeyedArchiver`, `$version` 100000, `$objects` and a `$top` containing
only a `root` reference. The probes count the table entries and follow references from
`root`. They sort the resolved `NS.objects` lists and convert numbers to `Double`. This
leaves the UID indices, set iteration order and numeric storage types open.

Each dictionary root has a `$class` reference. The last column gives `$classes` in order,
with its first name also the value of `$classname`. For the input `["a", "a", "b"]` in
`y16_counted_set`, `NS.count` counts the two distinct members. Each `NS.object<i>`
reference has a matching `NS.count<i>` giving that member’s multiplicity.

| Public probe | Entries in `$objects` | Root reached, apart from `$class` | Class list |
|---|---:|---|---|
| `y16_set` | 5 | `NS.objects` contains references to `"a"` and `"b"` | `NSSet`, `NSObject` |
| `y16_mutable_set` | 4 | `NS.objects` contains one reference to `"a"` | `NSMutableSet`, `NSSet`, `NSObject` |
| `y16_counted_set` | 5 | `NS.count` is 2. `NS.object0` refers to `"a"` with `NS.count0` 2, and `NS.object1` to `"b"` with `NS.count1` 1 | `NSCountedSet`, `NSMutableSet`, `NSSet`, `NSObject` |
| `y16_null` | 3 | No other fields | `NSNull`, `NSObject` |
| `y16_data` | 2 | Bare data leaf `[1, 2]` | None |
| `y16_mutable_data` | 3 | Inline data `[1, 2]` under `NS.data` | `NSMutableData`, `NSData`, `NSObject` |

#### Y17. Mutable collection subclasses

As in Y15, the writer assigns a name to the application subclass with `setClassName(_:for:)`.
Both tables start with `"$null"` and a dictionary with a `$class` reference, then two leaves
and a class dictionary. Neither table contains the assigned name.

- `y17_array_archive` has two references in `NS.objects`, leaves 1 and `"a"`, and
  `$classname` of `NSMutableArray` with `$classes` of `NSMutableArray`, `NSArray`, `NSObject`.
- `y17_dictionary_archive` has one reference each in `NS.keys` and `NS.objects`, leaves
  `"k"` and 1, and `$classname` of `NSMutableDictionary` with `$classes` of
  `NSMutableDictionary`, `NSDictionary`, `NSObject`.

The reader from `NSKeyedUnarchiver(forReadingFrom:)` maps the assigned name back with
`setClass(_:forClassName:)`.
`y17_array_decode` and `y17_dictionary_decode` allow the subclass, `NSString` and `NSNumber`
in `decodeObject(of:forKey:)`. Both get `nil` and reader error 4864 in `NSCocoaErrorDomain`.
Adding the respective mutable base class gives a mutable result with no error. Neither result
is an instance of the application subclass. `y17_array_decode_with_base` gets two elements
in order, 1 and `"a"`. `y17_dictionary_decode_with_base` gets the single entry `"k": 1`.

#### Y18. Calls to a recording coder

The recorder has `requiresSecureCoding` false. It stores the arguments of `encode(with:)`
by key or in sequence and replays them to `init(coder:)`. The calls below are in log order.

- `y18_set_keyed` and `y18_mutable_set_keyed` each encode one object, `"a"`, with
  `encode(_:forKey:)` under `NS.object.0`. The reader calls `containsValue(forKey:)` on
  `NS.object.0` (true), `decodeObject(forKey:)` there, then `containsValue(forKey:)` on
  `NS.object.1` (false). Both results contain just `"a"`. Only the second is mutable.
- `y18_counted_set_keyed` encodes an `Int64` 1 under `NS.count`, the object `"a"` under
  `NS.object0` and an `Int64` 2 under `NS.count0`. The reader calls `decodeInt64` for
  `NS.count`, checks presence of `NS.object0` then `NS.count0` (both true), then calls
  `decodeObject` for `NS.object0` and `decodeInt64` for `NS.count0`. The result is an
  `NSCountedSet` with one member, `"a"`, of multiplicity 2.
- `y18_data_empty_keyed`, `y18_data_keyed` and `y18_mutable_data_keyed` each call
  `encodeBytes(_:length:forKey:)` once under `NS.bytes`, with lengths 0, 3 and 2 and
  bytes `[]`, `[1, 2, 3]` and `[1, 2]` respectively. Each reader checks
  `containsValue(forKey:)` for `NS.data` (false), calls `decodeBytes(forKey:returnedLength:)`
  for `NS.bytes`, then `decodeBool(forKey:)` for `NS.zeroing`.
- With those same inputs, `y18_data_empty_unkeyed`, `y18_data_unkeyed` and
  `y18_mutable_data_unkeyed` each log one `encode(_:)` with `Data` and one `decodeData()`.
  All six data results preserve the bytes and mutability of their inputs.
- `y18_date_zero_keyed` and `y18_date_fraction_keyed` encode `Double` values 0.0 and 12345.5
  respectively under `NS.time` and read them with `decodeDouble(forKey:)`.
  `y18_date_zero_unkeyed` and `y18_date_fraction_unkeyed` each log one
  `encodeValue(ofObjCType:at:)` and one
  `decodeValue(ofObjCType:at:size:)`, type `d`, size 8. The bytes in both directions
  are eight zeros for 0 and `[0, 0, 0, 0, 192, 28, 200, 64]` for 12345.5. All four
  `NSDate` results preserve the exact reference-date interval.
- With `allowsKeyedCoding` false, `y18_set_unkeyed_short_precondition` records a
  one-member set conforming to `NSCoding` and an empty log before coding.
  For an array containing the same string, `y18_set_unkeyed_short_array` records
  `encodeValue i` then `encode(_:) NSString a`. The first entry gives only the type
  code. The second records that the object passes `is NSString` and its description
  is `"a"`.
- `y18_e_set_unkeyed_encode_only` and `y18_e_mutable_set_unkeyed_encode_only`
  each encode a set made from `["a"]` with no initializer call. Both log
  `encodeValue I` then `encode(_:) NSString a`. As in `y18_set_unkeyed_short_array`,
  the latter records the `is NSString` check and the object's description.
  `y18_e_counted_set_unkeyed_encode_only`
  uses `["a", "a"]` and logs those two calls followed by another `encodeValue I`.
  None of the three logs the bytes of the values. The earlier
  `y18_e_set_unkeyed_encode_only` golden at `42f429d24` recorded the dynamic
  name `NSTaggedPointerString` for the member. See Y18(d) under “Ended the
  process” for the separate initializer runs.

#### Y19. Reading edited XML archives

Each edit probe archives a root with secure coding on, edits the mutable property list,
serializes it again as XML and calls `unarchivedObject(ofClasses:from:)` allowing
`NSSet`, `NSCountedSet`, `NSDictionary`, `NSString` and `NSNumber`. Every edit applied.
Six edited archives decode successfully. The other nine reads throw in
`NSCocoaErrorDomain` and leave the result `nil`.

- `y19_a_set_null_member` replaces the sole reference in `NS.objects` by UID 0.
  Error 4865 has the description “The data couldn’t be read because it is missing.”
- `y19_b_dict_more_keys` repeats the sole key reference. `y19_b_dict_fewer_keys`
  removes the last of two key references. Both give 4864, respectively
  `counts dont match between objects (1) and keys (2)` and
  `counts dont match between objects (2) and keys (1)`.
- `y19_c_counted_duplicate_member` starts with one `"a"`, sets `NS.count` to 2 and
  copies the first member reference and multiplicity to `NS.object1` and `NS.count1`.
  The returned `NSCountedSet` has `count` 1 and `count(for: "a")` 2, with no error.
- `y19_g_counted_1e6` and `y19_g_counted_2p24` set `NS.count0` to 1,000,000
  and 16,777,216 respectively. Both reads return an `NSCountedSet` without
  error. Each contains just `"a"` and reports the edited multiplicity exactly.
- `y19_g_counted_2p26`, `y19_g_counted_2p27` and `y19_g_counted_2p28` set
  `NS.count0` to 67,108,864, 134,217,728 and 268,435,456 respectively. Each
  returns an `NSCountedSet` containing only `"a"` with the edited multiplicity
  and no error.

The remaining counted-set edits each change one field of the archive of a single
`"a"`. Each read throws error 4864. The localized description names the
`NSCountedSet` decoder initializer. The table gives the suffix recorded in each
public probe’s `error.localized` field.

| Public probe | Field and value | Localized description suffix |
|---|---|---|
| `y19_c_counted_negative_distinct` | `NS.count = -1` | `cannot decode set with -1 elements in this version` |
| `y19_c_counted_zero` | `NS.count0 = 0` | `decode failure at index 0 -- itemCount zero` |
| `y19_c_counted_negative` | `NS.count0 = -1` | `cannot store -1 instances of item 'a' in this version` |
| `y19_g_counted_2p60` | `NS.count0 = 2⁶⁰` | `cannot store 1152921504606846976 instances of item 'a' in this version` |
| `y19_g_counted_2p61` | `NS.count0 = 2⁶¹` | `cannot store 2305843009213693952 instances of item 'a' in this version` |
| `y19_g_counted_2p62` | `NS.count0 = 2⁶²` | `cannot store 4611686018427387904 instances of item 'a' in this version` |
| `y19_c_counted_int_max` | `NS.count0 = Int.max` | `cannot store 9223372036854775807 instances of item 'a' in this version` |
| `y19_d_counted_int_max_minus_1` | `NS.count0 = Int.max - 1` | `cannot store 9223372036854775806 instances of item 'a' in this version` |

Two unedited secure round trips also succeed. `y19_counted_set_empty_roundtrip`
returns a distinct count of zero. `y19_counted_set_unequal_counts` returns
two distinct members, `"a"` with multiplicity 2 and `"b"` with multiplicity 3.
This second probe uses different members, so it does not settle how the
reader combines unequal counts for the same reference.

The largest observed successful read is 2²⁸. The smallest observed rejection
among the large positive multiplicities is 2⁶⁰. Oracle reads at 2²⁹, 2³⁰,
2⁴⁸, 2⁵⁵, 2⁵⁶, 2⁵⁸, 2⁵⁹, 3 × 2⁵⁸ and 2⁶⁰ − 1 timed out and were
discarded without goldens. None yielded a decode result within the one-second
probe budget (R19). The observed bounds remain acceptance at 2²⁸ and rejection
at 2⁶⁰ with the message above. The exact maximum remains open.
See Y19 under “Not probed” for the target’s range check.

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
| `requiresSecureCoding` (all three) | S6 | A2 | A9, S4, S11 |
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
| `decodeArrayOfObjects` (both), `decodeDictionary` (both) | S9 | S9 (wrong class) | S10 |
| `failWithError(_:)`, `error` | F4 | F5, F9 | F6, F10 |
| `systemVersion` | A1, A10 | X7 | Y11 |
| `version(forClassName:)` | X8 (unarchiver) | X8 (no such class) | X8 (archiver, the base class) |
| the five error constants | C1 | C1 (ranges) | F1 |
| `NSExceptionName` constants, `NSKeyedArchiveRootObjectKey` | C2, Y13 | A8 | A8 |
| `NSStringFromClass(_:)` | `compile_func_NSStringFromClass` | Y13 | A1, A2 (nil allowed classes) |
| `NSKeyedArchiver` (the class, its 7 conformances), `init(requiringSecureCoding:)` | A1 | G1 | A9 |
| `init()`, `init(forWritingWith:)`, `init(forWritingWithMutableData:)` | A2 | A2 | A2 (encoding into the data), A8 |
| `archivedData(withRootObject:requiringSecureCoding:)` | A8 | O8, O9 | R1 |
| `archivedData(withRootObject:)` | A8 | A8 | G2 |
| `finishEncoding()`, `encodedData` | A4, A7 | A3, F12 | A10 |
| `outputFormat` | A5 | A6 | A5 (read back) |
| `encodeEncodable(_:forKey:)` | D-1 | D-3 | Y10b |
| `setClassName(_:for:)` (both), `className(for:)` (both) | N1 | N1 (`nil`) | N2 |
| `NSKeyedUnarchiver` (the class, its 7 conformances), `init(forReadingFrom:)`, `init(forReadingFromData:)` | F9 | F1 | F8 |
| `init()`, `init(forReadingWith:)`, `init(forReadingWithData:)` | S6 | F8 | S4 |
| `unarchivedObject(ofClass:from:)` | R1 | R3, F2 | O5 |
| `unarchivedObject(ofClasses:from:)` (both) | O1 | R10 | R11 |
| `unarchivedArrayOfObjects` (both), `unarchivedDictionary` (both) | R11 | R12, R13 | S10 |
| `unarchiveTopLevelObjectWithData(_:)` | R8 | F3 | R8 |
| `unarchiveObject(with:)` | A8 | (Not probed) | A8 |
| `finishDecoding()` | A3 | F11 | F11 |
| `decodeDecodable(_:forKey:)`, `decodeTopLevelDecodable(_:forKey:)` | D-1 | D-4 | D-2 |
| `setClass(_:forClassName:)` (both), `class(forClassName:)` (both) | N4 | N3 | N5, N7, Y12(c), Y15 |
| `NSString.init(coder:)`, `NSNumber.init(coder:)`, `NSValue.init(coder:)`, `NSError.init(coder:)` | R1, R4, R5, R6 | R1 (surrogate), R4 (NaN) | R2, R7 |
| `NSNotification.init(coder:)` (entry of `Foundation/NotificationCenter`) | R8 | R8 (no `userInfo`) | R8 (secure) |

`unarchiveObject(with:)` is used in A8 only with a valid archive. The file
entry points are covered in Y1.

## Ended the process

Each case below ended the oracle host's process (`nashi-probe-author.md` R64,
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
  Bounded by `x8_version_coder_short` (a subclass overriding the method) and the
  `x8_version_archiver` and `x8_version_unarchiver` probes.
- Y15. An empty `NSNumber` subclass constructed through the inherited `init(value:)` for
  an integer ended the process (discard records `bb4133d4a` for `y15_number_decode` and
  `b4e2ad533` for `y15_number_archive`). Construction requires a concrete initializer.
  The ordinary numbers in R4 bound the case. This observation gives no precondition on
  the archiver or reader.
- Y15. Two secure round trips ended the process and left no golden
  (discard record `e2816aa63`). In `y15_string_subclass_roundtrip` the
  subclass called `super.init()` and overrode both `length` and `character(at:)`.
  In `y15_error_subclass_renamed_secure` an empty `NSError` subclass inherited
  `supportsSecureCoding` and the writer assigned a class name. The successful
  writes in `y15_string_archive` and `y15_error_archive` used a nonsecure
  writer. These comparisons do not isolate a new coder precondition or give
  a result for either class mapping on read.
  The two `y15_h_` probes above complete with explicit secure coding overrides.
- Y18(d). The combined `encode(with:)` and `init(coder:)` runs for `NSSet`, `NSMutableSet`
  and `NSCountedSet` with an unkeyed recording coder ended the oracle process
  (`y18_set_unkeyed`, `y18_mutable_set_unkeyed` and `y18_counted_set_unkeyed`,
  discarded in `7f9654f26`). All three encode-only calls complete (Y18).
  The separate `y18_f_set_unkeyed_init_only`, `y18_f_mutable_set_unkeyed_init_only`
  and `y18_f_counted_set_unkeyed_init_only` attempts were discarded in
  `e37c05afc` after a crash or timeout. These coders provide sequential reads
  with `allowsKeyedCoding` false and inherit the abstract keyed primitives.
  No initializer log establishes which read was attempted. Nashi keeps the
  keyed reads of Y18 for set initializers, so a coder without those overrides
  reaches the abstract primitive (D4–D5).
- S11. Assigning `requiresSecureCoding` of an `NSKeyedUnarchiver` after
  `decodeInteger(forKey:)` of an archived `Int`. Three calls ended the host, each with
  `NSInvalidUnarchiveOperationException`, reason "-[NSKeyedUnarchiver
  setRequiresSecureCoding:]: unarchiver has started; cannot change secure coding state":
  `false` on a reader from `init(forReadingFrom:)` (the discarded `s11_g_read_then_false`),
  `true`, the value it already has, on such a reader (the discarded `s11_i_read_then_true`),
  and `true` on a reader from `init(forReadingWith:)` (the discarded
  `s11_j_with_read_then_true`). Precondition: the property is not assigned, with any value,
  after the receiver has started decoding. Bounded by `s11_f_read_flag` and
  `s11_k_with_read_flag` (one step short, on each initializer), `s11_a_false_fresh_flag` and
  `s11_e_true_then_false` (assignments of `false` before any read), and
  `s11_m_true_then_read` and `s11_l_with_true_then_read` (`true` assigned before the read).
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

- D8, D30. Foundation/NSAttributedString W12 shows that secure keyed reads can admit an
  immutable attributed string or array when its mutable counterpart is named. The class-list
  convenience method also admits the tested immutable dictionary and set. Admission reaches
  nested values through both direct and convenience reads. An app-defined secure superclass
  fails with Cocoa error 4864 when only its subclass is named. Listing NSCountedSet also
  gives 4864 for archived NSMutableSet and NSSet, so a superclass link alone is insufficient.
  The target admits the direct `NS` superclass of an allowed Foundation class when that
  class is its `NSMutable` counterpart. The archived class still provides the initializer
  and the generic read casts the decoded object to its result type afterward.
  Existing property-list leaf behavior is described in S1–S2.
- Y3, D14 ([CKA]). The page says the archiver's class-name tables win over `classForKeyedArchiver`. The goldens
  of `y3_getter_class_table_wins` and `y3_getter_table_original_only` show the order is the reverse: the getter is
  applied first, then the table is looked up for the class the getter answered. An entry for the original class
  is ignored when the getter answers another class (the substitute's real name is recorded); the substitute's
  entry is recorded. The implementation must call the getter first and consult only the answered class's entry.
- D5, X3. The keyed conditional call ends the process on a subclass that only implements
  the keyed object encoder. See "Ended the process" and `x3_keyed_unkeyed_conditional` for
  the corresponding keyless call.
- D11, P8, F6. The failing operation can still return a converted value
  (`p8_int64_as_int32`, `p8_double_as_float`) or an initialized object (`f6_fail_continue`).
  Subsequent reads return zero in those probes.
- D11, Y12(d). A throwing top-level read can succeed on retry after `failWithError(_:)`
  in the initializer (`y12_d_failing_twice`). Compare the nonthrowing reads after failure
  in Y12(c).
- D11, F5: `error` is not the first error met. Two `failWithError(_:)` calls in one
  `init(coder:)` (codes 42 and 43) leave `error` with code 43, the second, and a later
  `decodeInteger(forKey:)` of a key holding 5 answers 0 (`f5_fail_twice`).
- D28, S6, S11, Y10b. Before decoding starts, assigning `false` turns secure coding
  off even after an explicit assignment of `true` on either initializer
  (`s11_e_true_then_false`, `s11_h_with_true_then_false`). A keyed integer read returns 1
  and preserves each initializer's default (`s11_f_read_flag`, `s11_k_with_read_flag`)
  or an explicit setting of `true` (`s11_m_true_then_read`, `s11_l_with_true_then_read`).
  After decoding starts the setter raises as described under “Ended the process”.
- D30, F3: `unarchiveTopLevelObjectWithData(_:)` does not throw for data that is not an archive:
  for the empty input and for the ASCII bytes `"hello"` it returns `nil` without a throw
  (`f3_empty`, `f3_ascii`).
- D10, D24, P5, P12, F7, U7. An absent key need not cause a decoding failure.
  In `p5_missing_values` the primitive reads give the defaults in D24 and leave `error`
  at `nil`. In `p12_cint_absent` the C integer is zero, with no observation of `error`.
  For a missing key in `f7_forkey_missing` and past the sequential value in
  `u7_keyless_past_end`, the top-level read returns `nil` without throwing and the
  reader's `error` is `nil`.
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
- D10, S10. The collection readers taking class lists return the unexpected number in
  `s10_a_leaf_outside_list`, `s10_c_number_key`, `s10_e_leaf_value`,
  `s10_h_onecall_array_leaf`, `s10_j_onecall_dictionary_number_key` and
  `s10_n_onecall_dictionary_number_value` without error.
  The single-class results in S9 and R13 do not predict these results.
- D14, P10: a caller's key starting with `$` is mangled in the archive (`"$x"` is stored as
  `"$$x"`, `"$"` as `"$$"`, `"$version"` as `"$$version"`, `p10_dollar_keys_top`), but reading it
  back with the same key does not find it: `decodeInteger(forKey:)` answers 0 and
  `containsValue(forKey:)` `false` for each of the three (`p10_unusual_keys`).

## Holdout coverage

The holdout of this area covers the same behaviors as the public probes above; its account is kept in the protected holdout paths.

## Not probed

These cases lack direct observations. The inputs that would settle them are named
(`nashi-implementer.md` R62).

- Y19 limit: no new probe. A multiplicity between 2^28 and 2^60 exceeds the one-second budget
  (R19) on the oracle, so the largest accepted value stays open.
- Y2, D28. The flag transitions are item S11. Before any decode the goldens let the caller
  disable the initial default, also after assigning `true` (`s11_a_false_fresh_flag`,
  `s11_b_false_fresh_decode`, `s11_e_true_then_false`, `s11_h_with_true_then_false`); after a
  keyed read, assigning it ends the process (see “Ended the process”). Assigning `false`, the
  initial value, after a read on a reader from `init(forReadingWith:)` has no observation; the
  precondition there covers it. Whether a presence check alone starts decoding is open.
  Call `containsValue(forKey:)` on a fresh reader holding an integer under that key,
  then assign `requiresSecureCoding = false` and read it back. The implementation
  treats a presence check as a lookup.
- Y2. The documented exceptions (D15, D25, D27): `unarchiveObject(with:)` and
  `init(forReadingWith:)` with data that is not an archive, a secure archiver asked
  to encode an object of a class that does not adopt `NSSecureCoding` with `encode(_:forKey:)`, a
  range or coercion failure and `failWithError(_:)` under the policy `raiseException`. Each would
  end the process; the pages say what happens. The same failures under `setErrorAndReturn` are
  items (P7, P8, F4 to F6).
- Y3. A class substitute that writes through its archiver. The delegates and the substitution
  methods `classForCoder`, `replacementObject(for:)` and `awakeAfter(using:)` stay outside this
  area (see "Not in this area"); this item takes only `NSObject.classForKeyedArchiver`
  ([CKA]), because the archiver calls it while it encodes an object of this area's protocol.
  [CKA] says only that a subclass overrides it to have its instances archived as if they were
  of the class it returns, that a `nil` answer is ignored and that the archiver's class-name
  tables win over it (the goldens contradict this: see "Where the goldens contradict the pages", D14/Y3); it says nothing of when the archiver calls the getter, how often, or what
  happens when the getter itself writes through that archiver. Oracle answers (goldens of the public probes `y3_getter_writes`, `_substitute_superclass`, `_answers_nil`, `_writes_nothing`, `_writes_field_only`, `_class_table_wins`):
  `y3_getter_writes` records that the getter runs twice before `encode(with:)` and `finishEncoding()` adds nothing
  (log `["getter","getter","encode"]` both times); the getter's `"g"` and `"c"` land in `$top`, not in the object's
  dictionary; `"c"` is kept and decodes at the top level to the root; `init(coder:)` runs once and sees neither key
  (`has_g` false, `c` nil); `$classname` is the probe class's own name with `$classes` `[name, "NSObject"]`.
  `y3_getter_substitute_superclass`: `getter_calls` is 1 and the archive records the superclass, so the decoded root is
  the superclass. `y3_getter_answers_nil` (class kept, nil ignored), `y3_getter_writes_nothing` and
  `y3_getter_writes_field_only` (`"g"` in `$top`) are bounded by the same goldens.
  `y3_getter_class_table_wins` maps both the probe class and the class its getter answers (superclass) to different
  names in `setClassName`, and the reader maps both back. Its golden answers: the archive's only `$classname` is
  `probe.y3.base_named`, the name of the class the getter answered, so the archiver consulted the table entry of the
  substituted class (not the original's); `getter_calls` is 1, the decoded root is the superclass and not the probe
  class, `value` is 5 and `error` is nil.
  Oracle answers of the later public probes (their goldens): `y3_getter_table_original_only` sets a class name for
  the probe class only while the getter answers the superclass: the archive's only `$classname` is the superclass's
  real module-qualified name (recorded as `<module>.NSC_y3_table_orig_Base`), so the original class's table entry is not used; the table is
  looked up for the class the getter answers, and the decoded root is the superclass. The getter-count probes
  (`y3_getter_calls_single`, `_repeated`, `_conditional_after`, `_conditional_before`, `_conditional_only`,
  `_two_objects`) record the getter's count per object: the getter runs once per `encode(_:forKey:)` or
  `encodeConditionalObject(_:forKey:)` call that names the object, repeats included: single 1, repeated 2,
  conditional_before 2, conditional_after 2, conditional_only 1, two_objects 1 each; `finishEncoding()` adds no call
  (`after_finish` equals `after_writes` in all six). So the second getter call seen in `y3_getter_writes` is the
  reentrant `encodeConditionalObject(self, forKey: "c")`. Implementation order: call the getter on each such
  call in the referring scope, then look up the class-name table for the class it answers. An object
  seen only through a conditional reference reserves an object-table slot and decodes as nil.
  A later strong reference to the same object fills the reserved slot.
  The module part of a class name differs between the probe hosts, so the `y3_getter_*` probes
  that record `$classname` or `$classes` write it as `<module>` (taken from `String(reflecting:)`
  of the probe's own class); which class is named is still recorded.
  The public probe `y3_getter_writes` (its holdout twin uses other keys and values):
  - Writing. A probe class `Y3Node: NSObject, NSCoding` with an `Int` field `value` (5). Its
    `encode(with:)` appends `"encode"` to a static log and writes `value` under `"f"`. Its
    `classForKeyedArchiver` override appends `"getter"` to the log on every call and, on the
    first call only (so that a reentrant call cannot recurse), writes through the archiver that
    is encoding it, kept in a static property before encoding: `encode(11, forKey: "g")` and
    `encodeConditionalObject(self, forKey: "c")`; every call returns the node's own class (`type(of: self)`). The
    archiver is `NSKeyedArchiver(requiringSecureCoding: false)`; the probe calls
    `encode(node, forKey: "root")`, records the log, calls `finishEncoding()`, records the log
    again, and clears the static property.
  - The archive, read with `PropertyListSerialization` as "Means of observation" says: the
    sorted keys of `$top`; for every dictionary of `$objects` in order, its sorted keys, with
    each value given as the number, the string, or `<ref>`; and for every class dictionary its
    `$classname` and `$classes`.
  - Reading. A `NSKeyedUnarchiver(forReadingFrom:)` with `requiresSecureCoding = false` (no
    class mapping); `Y3Node`'s
    `init(coder:)` calls `super.init()`, counts itself, and records `decodeInteger(forKey:)` and
    `containsValue(forKey:)` of `"f"` and `"g"`, and whether `decodeObject(forKey: "c")` is
    `nil`, is `self` (`===`), or is another object. Then at the top level: `decodeObject(forKey:
    "root")` (its class, by `is Y3Node`, and `value`), `containsValue(forKey:)` and
    `decodeInteger(forKey:)` of `"g"`, whether the top-level `decodeObject(forKey: "c")` is
    `nil`, the root (`===`) or another object, the `init(coder:)` count and `error`.
  Settled by the golden of `y3_getter_writes` (see above): (a) `["getter","getter","encode"]`, no change at
  `finishEncoding()`; (b) `"g"` in `$top`; (c) `"c"` in `$top`, kept, resolving to the root, `init(coder:)` once;
  (d) `$classname` is the probe class's own name, `$classes` `[name, "NSObject"]`. The getter returns
  `type(of: self)`, so only the probe class or a class other than it could be recorded here, never `NSString`.
  (e) Process end (R64, R66): an earlier version whose getter returned `NSString.self` for the probe-class
  instance ended the oracle host (the archiver sent `NSString` selectors to the node); it now returns the node's own
  class. Precondition: the getter answers a class that cannot encode the object. Bounded by
  `y3_getter_writes_nothing` and `y3_getter_writes_field_only` (own-class getter) and by the superclass probe
  (a class that can encode it).
  D14 is answered for these reentrant writes by the golden of `y3_getter_writes`.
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
  without copying one in. Nashi stores the fixed-size bytes for the U2 and U3 values
  in the order of the little-endian targets.
- Y8. `description` and `debugDescription` of the coders: they hold addresses. They would be
  settled by a comparison after the addresses are replaced by a fixed text.
- Y9. A coder passed as a `CVarArg` (formatting with `%@`): the area that takes the format
  members.

- S10. To test whether the key list also admits a custom value, repeat S10(f,k) with
  `["k": Node]` and add `Node.self` only to the key list. S10(g,l) use a number,
  which already survives both reads in S10(e,n).
- Y12(c). Repeat `y12_c_remapped_class` on a fresh reader with the two reads of `b`
  reversed. Record identity, the error after each read and both initialization counts
  to isolate the effect of changing the class mapping.
- Y15. Archive a concrete `NSNumber` subclass that implements the primitives needed for
  construction and inherits the encoder. Record the class dictionary and the result,
  `objCType`, value and error on reading with the Y15 class list. For each Y15 subclass,
  also try `decodeObject(of:forKey:)` with only that subclass allowed. In particular,
  the string results above leave open what happens when `NSString` is omitted.

- Y18(d). Record the bytes of the unsigned values for an empty set and
  a counted set with two distinct members of different multiplicities.
  Nashi takes the first value as the distinct count and the value after each
  counted member as its multiplicity, snapshotting both before the first write.
  Try an initializer on a coder that answers both keyed and sequential reads
  with `allowsKeyedCoding` false to distinguish a keyed read from a check of
  the flag. Compare the dynamic classes of bridged strings through a recording
  coder at lengths 7–12 with different ASCII characters. Nashi uses the
  short-string repertoire of [NSString A22](NSString.md) for the Swift bridge
  as well as direct construction. The current Y18 logs omit the dynamic name.
- Y19. The high rejections above concern a single multiplicity. Four
  attempts around the signed and unsigned 32-bit limits were discarded
  in `e37c05afc` after a crash or timeout. The five `y19_e_single_*` probes
  at 2³¹ − 1, 2³¹, 2³² − 1, 2³² + 1 and 2⁴⁰ timed out even though they
  requested `count` and `count(for:)` without enumerating the decoded set.
  So did both `y19_f_dup_sum_*` probes
  with duplicate references totaling 2³² and 2³² + 1 (discard record
  `f48ac8ee3`). None yielded a golden. A timeout establishes neither
  acceptance nor rejection.
  For `NS.count`, Nashi reads nonnegative Int64 sizes one record at a time.
  Test a size of 2³² with a zero first multiplicity to distinguish a size
  error from an error on the first record.
  For `NS.count0`, the keyed coder uses Int64 (Y18). The `I` in Y18(d)
  applies only to unkeyed writes. Neither observation establishes a limit
  on an individual field in a keyed archive. Of the successful reads,
  `y19_g_counted_2p28` has the largest observed multiplicity. The probes
  `y19_g_counted_2p29` and `y19_g_counted_2p30` (536,870,912 and
  1,073,741,824) both timed out on the oracle and were discarded without
  goldens in `cb03b600e` and again in `7d6ad60d0`. The 2⁴⁸ read also
  timed out and was discarded without a golden in `69dc14b20`. The 2⁵⁵ read
  timed out and was discarded without a golden in `f23692992`. Reads at
  2⁵⁶ and 2⁵⁸ likewise timed out and were discarded in `c313e07f8`.
  The `y19_g_counted_2p59` read timed out and was discarded without a
  golden in `8e30c940c`.
  The public goldens for `y19_g_counted_2p60`, `y19_g_counted_2p61` and
  `y19_g_counted_2p62` record rejection with code 4864 and a nil result.
  The observed acceptance at 2²⁸ and rejection at 2⁶⁰ bracket the
  unresolved limit. The attempted reads inside that interval exceeded the
  one-second budget (R19) and did not establish acceptance or rejection.
  Nashi adds duplicate counts with native overflow checking. For a keyed
  archive it requires the byte size of a run of that many object references
  to fit in a signed native integer. This target choice is consistent with the
  rejection at 2⁶⁰ on a 64-bit runtime. The table stores one counter and
  never allocates the run.
  The same check applies to a single field and a merged count so that
  writing the merged set leaves a readable archive. The `CodingMembers`
  test merges 2³¹ and 2³¹ + 1, then writes and reads back a single
  multiplicity of 2³² + 1 in binary and XML.
  The attempt at 3 × 2⁵⁸ (864,691,128,455,135,232) also timed out
  on the oracle and was discarded without a golden in `686731f24`.
  The attempt immediately below the first observed rejection, at 2⁶⁰ − 1
  (`y19_g_counted_2p60_minus_1`), also timed out on the oracle and was
  discarded without a golden in `55b5b2a39`.
  The observed bounds therefore remain 2²⁸ for acceptance and 2⁶⁰
  for rejection. Establishing the simulator limit would require a bounded
  observation that distinguishes acceptance at the largest count from
  rejection at the next integer.
  No further probe is added for this. The counts above 2^28 that were
  tried either returned the rejection or did not return in time, so a
  probe can record a rejected count but not a larger accepted one.
  Another point between the two bounds would repeat a timeout. Giving
  up on the read after a delay would make the record depend on elapsed
  time (R20, R21) and leave the read running in the oracle host (R19).
  A review asked again for a bounded observation at the acceptance
  boundary. None is known. The nearest read below the first observed
  rejection is the discarded 2⁶⁰ − 1 attempt, so asking the same read
  under a new name would add no smaller or faster case. The maximum is
  therefore left unspecified, and Nashi's range check above is its own
  choice rather than an observed limit.
  Try counts 2 and 3 on the same reference and compare the result with a
  single field holding 5. On success, archive the merged set again and
  read it back to check both directions.
  Replay invalid and duplicate records with a general recording coder too.
  For these coders Nashi retains the full positive native counter range
  and requires distinct members.
- Y10. Inspect `NS.specifier` in the two archives from
  `y10_custom_unit_roundtrip`. Also remove it and re-encode the decoded unit.
  Nashi preserves the recorded identifier and uses −1 for custom dimensions
  and records lacking the field. A recording coder passed directly to
  `UnitLength.meters.encode(with:)` would settle the overload and call order.
  Nashi writes an `Int` after the symbol and converter. Record the bit patterns
  of the archived coefficients for nanometers and nanoseconds to distinguish
  zero from a small positive value in the archive itself.
- Y10a, Y10b. Replay the UTF-8 byte fields of empty and non-ASCII strings
  through a keyed recording reader. Nashi reads the same bytes it writes.
  Also record the object table for a Boolean, a floating-point scalar and
  a struct passed to `encodeEncodable`. Nashi boxes numeric scalars and
  uses property-list data for compound values. D-1 establishes only the
  outcome of the object read for the struct.
- F6 and Y12(d). Repeat the throwing read after an initializer reports an
  error and then tries to read another field. Nashi remembers the failure
  if the error blocked a field read, and shares the returned object if
  initialization finished without a blocked read.
- Y15. For a renamed `NSError` subclass with an explicit override returning true,
  try a substitution with a recorded superclass list.
  The independent layout and coder observations for ordered sets and
  attributed strings are in [NSOrderedSet.md](NSOrderedSet.md) Y1–Y16 and
  [NSAttributedString.md](NSAttributedString.md) W1–W12. Read an oracle-produced
  archive on the target to check interoperability for each class.
  For decimal numbers, inspect the keyed fields of a secure archive of
  `123.45` and a value with more significant digits than a binary64 can hold.
  Compare the decoded `decimalValue` with the original. The existing probe
  records the decoded subclass and `doubleValue`. Separately, observe the
  mantissa initializer with zero and a negative sign, and with exponents
  below and above Decimal's representable exponent range.
  Inspect the `NSUserInfo` references for nil and empty
  dictionaries in the archives from `y15_error_empty_user_info`. Nashi
  writes a null reference for both.
- Y18. Record the base `encode(_:)` of data and `decodeData()` with only
  the sequential value methods overridden. As in D4, Nashi requires
  concrete unkeyed coders to override both methods. For the unkeyed array, record the bytes of the first
  call for an empty and a two-member array. Replay both through
  `init(coder:)`, then try a negative count and a nil member. Also try
  clearing a mutable array in the count encoder. Nashi
  snapshots the members before encoding the Int32 count, pairs the
  sized value decoder with sequential object reads (D6), and rejects
  negative counts and nil members. The short probe establishes the
  count's type code alone.

## For the implementer

The baseline is followed by the carrier `Foundation/NSCodingSources` (ADR-0055). The base
declarations live with Formatter in FoundationEssentials. The keyed coders use the existing
property-list implementation, including its binary and XML UID support (the adaptations of
Apple's swift-corelibs-foundation in `CFBinaryPList.swift` and `CFPropertyList*.swift`).
The carrier's target programs are Coders and Archives. CodingMembers exercises the
collection and value classes in secure binary and XML archives.

- [Y16](#y16-xml-object-tables) gives the archive fields and class lists. The set
  uses `NS.objects` and mutable data uses inline `NS.data`. The independent keyed
  recorder in [Y18](#y18-calls-to-a-recording-coder) sees `NS.object.0` for a one-member
  set and `NS.bytes` for mutable data. Both counted-set probes record `NS.count`,
  `NS.object0` and `NS.count0`.
- [Y17](#y17-mutable-collection-subclasses) records `NSMutableArray` and
  `NSMutableDictionary` as the archived classes. With only the registered subclass,
  `NSString` and `NSNumber` allowed, the reader returns `nil` and sets error 4864.
  With the archived class also allowed, it returns a mutable collection without error.
- [Y19](#y19-reading-edited-xml-archives) records a throw with code 4865 for a null
  set member. The reader throws with code 4864 for both dictionary length mismatches,
  `NS.count = -1` and `NS.count0` set to 0, -1, `Int.max - 1` or `Int.max`. The duplicate reference
  decodes without error to one distinct member with multiplicity 2.
  `y19_g_counted_2p28` records a successful read at multiplicity 2²⁸.
  The oracle rejected 2⁶⁰, 2⁶¹ and 2⁶² with code 4864. Reads at 2²⁹, 2³⁰,
  2⁴⁸, 2⁵⁵, 2⁵⁶, 2⁵⁸, 2⁵⁹, 3 × 2⁵⁸ and 2⁶⁰ − 1 timed out, leaving
  the largest accepted value open (see "Not probed").

### Target dependencies

The `compile_` probes cover secure coding on `NSCalendar` and `NSLocale` (K5),
`NSCalendar.init(calendarIdentifier:)`, `NSCalendar.Identifier` and `.gregorian`,
`calendarIdentifier`, `firstWeekday` and `NSLocale.localeIdentifier` (R9).
They also cover `JSONSerialization.isValidJSONObject(_:)`,
`data(withJSONObject:options:)` and `WritingOptions.sortedKeys` used to sort Y16
records, and `NSGetSizeAndAlignment` used by the Y18 recorders. The `api-docs` entries
of `JSONSerialization` and `NSGetSizeAndAlignment(_:_:_:)` belong to
`Foundation/TypeIndex`, so the probes here for those two declarations are named by no
entry. The class declaration
of `NumberFormatter` supplies the type used in K5. Its formatting behavior
remains with the NumberFormatter area.

The `j_writing_options_` probes observe
[`WritingOptions.rawValue`](https://developer.apple.com/documentation/foundation/jsonserialization/writingoptions/rawvalue-swift.property)
and [`init(rawValue:)`](https://developer.apple.com/documentation/foundation/jsonserialization/writingoptions/init(rawvalue:)):
the number behind `sortedKeys`, the empty value, a bit that no constant names,
and key sorting by options rebuilt from a raw value.

Eight Y10 probes use [Measurement](Measurement.md) properties
`UnitAngle.degrees`,
`UnitArea.squareMeters`, `UnitEnergy.joules`, `UnitFrequency.hertz`,
`UnitPower.watts`, `UnitPressure.newtonsPerMetersSquared`,
`UnitSpeed.metersPerSecond` and `UnitVolume.liters`. Their declarations are in
`api-docs/Foundation.json`: the property entries with compile probes in
Foundation/Measurement, the eight class entries under `Foundation/TypeIndex`.

Under ADR-0140 these ten entries (`JSONSerialization`,
`NSGetSizeAndAlignment(_:_:_:)` and the eight `Unit` classes) are main's, taken
verbatim. All ten entries were rechecked against `api-docs/Foundation.json` at
main `7acd407ad`: each entry block is the same text, byte for byte. A request that
writes the function as `NSGetSizeAndAlignment(_:_:_:_:)` means the `(_:_:_:)`
entry: the listing has three parameters and no entry under the four-label name.
The entries name `Foundation/TypeIndex` compile probes from main. Those probe
and golden files are not in the branch's own tree: main added them
(`7cac2a199`) after the branch's merge base, so they arrive with main when the
branch is rebased to land. Two
of the ten also have a compile probe and golden under NSCoding, retained as
coverage that no API listing entry names: `compile_class_JSONSerialization` and
`compile_func_NSGetSizeAndAlignment`. The eight `Unit` classes have no NSCoding
compile probe; their `compile_class_unit*` probes and goldens under
Foundation/Measurement are kept the same way, and no listing entry names them.

Commit `bf39ba56c` moved entries so that in the branch's own file the ten follow
main's order among themselves; it changed no entry's content.
`tools/api-docs-merge` treats a commit that moves entries its parent holds as a
conflict when the file it is replayed onto does not hold them in that order, and
a rebase onto main stops on that commit with that conflict. The landing rebase
should skip it (`git rebase --skip`): the move is its only change, and main's
file already holds the ten in main's order.

Rechecked at main `5dcfb165c`, by rebasing the branch at `bf39ba56c` in a
scratch clone with main's merge drivers. Conflicts in files outside
`api-docs/` were resolved with the branch's side, unread, so this checks the
listing only, not that the branch lands:

- The only conflict in `api-docs/Foundation.json` arose at `bf39ba56c`.
- With that commit skipped, the result holds every entry of main unchanged and
  in main's order, so the ten are as in main, in keys, values and order.

While the rebase replays the earlier commits, which added some of these names
with other text, the driver takes main's entry because the branch's original tip
holds that same entry. `git cherry-pick` of the same commits one by one does not
apply that rule: the driver applies it only during a rebase.

Main later moved the `NSCalendar.Identifier` entry to
`Foundation/DateComponents` (main `5eb3e398f`), so a trial merge listed that
name twice: main's entry and the branch's. The branch's entry is now main's,
taken verbatim, as for the ten above. `compile_type_NSCalendar_Identifier` and
its golden stay as coverage that no API listing entry names.

Rechecked for the ten at main `f92c5468a`: in the branch's file, and in the
file a trial merge (`git merge-tree`) of main with the branch gives, the ten
entries equal main's in keys, values and order. Main holds the ten
`Foundation/TypeIndex` compile probes that they name.

In the branch's own file, four other entries (`NSCalendar.Identifier`,
`NSCalendar.Identifier.gregorian`, `NSCalendar.calendarIdentifier` and
`NSLocale.localeIdentifier`) stand on another side of the ten than they do in
main's file. The order of the ten among themselves is main's. The trial merge at
`f92c5468a` gives main's order for these four as well: it holds every entry of
main, each with the same fields (nested members compared as entries of their
own), in main's order. So the branch's listing is left as it is.

# swift-corelibs-foundation in Nashi

Code adapted from Apple's swift-corelibs-foundation. Nothing here is a copy of an upstream file:
each source is written in Swift or Objective-C from the functions and types it names, says what Nashi
changed, and is under the license of the project. `LICENSE` is the file of the tag `VERSION` names,
unchanged: the Apache License, Version 2.0, with the Runtime Library Exception.
`THIRD_PARTY_NOTICES.md` records each file and its upstream files, under one row for each part of
upstream. The version each row was taken at:

| Row | Version |
|---|---|
| swift-corelibs-foundation (CFString) | the tag and commit `VERSION` names, swift-6.4.3-RELEASE |
| swift-corelibs-foundation (CFNumber) | branch `main` as fetched on 2026-12-02, the source `[CFN]` of `docs/spec/Foundation/NSNumber.md` |
| swift-corelibs-foundation (CFBasicHash) | the tag and commit `VERSION` names, swift-6.4.3-RELEASE |
| swift-corelibs-foundation (CFDateFormatter) | the tag and commit `VERSION` names, swift-6.4.3-RELEASE |
| swift-corelibs-foundation (CGFloat) | the tag and commit `VERSION` names, swift-6.4.3-RELEASE |
| swift-corelibs-foundation (CFError) | the tag and commit `VERSION` names, swift-6.4.3-RELEASE |
| swift-corelibs-foundation (CFPropertyList) | the tag and commit `VERSION` names, swift-6.4.3-RELEASE |

`Sources/ObjCRuntime/build-frameworks` compiles `Sources/<Module>/` into the module of that name,
together with Nashi's own sources of it. `Tests/` is compiled into test programs alone, by
`Sources/Foundation/Bridge/Tests/`.

## What was taken

It is in `Sources/Foundation/`, from `Sources/CoreFoundation/` of upstream, where nothing else is
said.

Of the row CFString, the string functions behind `NSString` and `StringProtocol`:

- `CFStringMembers.swift` uses `CFStringTransform.c` for ICU identifiers, `CFUniChar.c`
  for newlines, `CFString.c` for folding and normalization, `CFStringEncodings.c` for non-lossy
  ASCII length, and `CFStringUtilities.c` for localized comparison.
- `StringICU.swift` uses `CFStringTransform.c`, `CFStringUtilities.c` and `CFString.c` for
  transliteration, collation and normalization. Canonical precomposition retains the
  Core Foundation boundary between a preformed Hangul LV syllable and a trailing jamo
  (String memo E16), using ICU NFC within each segment.

- `CFStringComparison.swift`, from `CFString.c` (`CFStringCompareWithOptionsAndLocale`,
  `CFStringFindWithOptionsAndLocale`, `__CFStringFoldCharacterClusterAtIndex`) and
  `CFUnicodeDecomposition.c` (`CFUniCharPrioritySort`): comparing and searching with options, the
  folding of a cluster of characters and the order of its marks, with Turkic case mapping from
  `CFUniChar.c` (`CFUniCharMapCaseTo`);
- `CFStringClusters.swift`, from `CFString.c` (`CFStringGetRangeOfCharacterClusterAtIndex`,
  `_CFStringInlineBufferGetComposedRange`): the range of a composed character sequence;
- `CFStringCase.swift`, from `CFString.c` (`CFStringCapitalize`) and `CFUniChar.c`
  (`CFUniCharGetConditionalCaseMappingFlags`): where a word begins when capitalizing, and the
  condition of the final sigma;
- `CFStringLocalizedFormat.swift`, from `CFString.c` (`__CFStringFormatLocalizedNumber`):
  the ICU setup for localized numeric format specifiers;
- `CFStringHash.m`, from `CFString.c` (`__CFStrHashCharacters`, `__CFStrHashEightBit`,
  `CFStringHashNSString`): the hash of a string;
- `StringHashModel.swift` in `Tests/Strings/`, from `CFString.c` (`__CFStrHashCharacters`,
  `HashNextFourUniChars`): the model of that hash the test program
  `Sources/Foundation/String/Tests/Programs/Strings` of the repository compares it with.

Of the row CFNumber, what `NSNumber` follows where no page and no recorded answer decides:

- `CFNumber.swift`, from `CFNumber.c` (`_CFNumberCreate`, `cvtFloat64ToSInt128`,
  `__CFNumberHash`) and `include/ForFoundationOnly.h` (`CFSInt128Struct`, `_CFHashInt`,
  `_CFHashDouble`): the type an unsigned integer of 64 bits and a float are stored as, the low word
  of the integer of 128 bits a floating-point number converts to, and the hash of a number.

Of the row CFBasicHash, the hash table behind `NSDictionary` and the set classes:

- `CFBasicHash.m`, from `CFBasicHash.c` (`__CFBasicHashTableSizes`,
  `__CFBasicHashTableCapacities`, `__CFBasicHashGetNumBucketsIndexForCapacity`,
  `CFBasicHashGetNumBuckets`, `CFBasicHashGetCapacity`, `__CFBasicHashRehash`,
  `__CFBasicHashAddValue`, `__CFBasicHashRemoveValue`): the numbers of buckets and the capacities of
  a table by the index of its size, making it again at another size, and inserting and removing an
  entry with the growing and shrinking that brings.

Of the row CFDateFormatter, the ICU date formats behind the two date formatters:

- `ISO8601Pattern.swift`, from `CFDateFormatter.c` (`__createISO8601FormatString`): the pattern of
  the options of `ISO8601DateFormatter`;
- `ICUDateFormat.swift`, from `CFDateFormatter.c` (`__CreateCFDateFormatter`, `__ResetUDateFormat`,
  `__SetCalendarProperties`, `CFDateFormatterCreateStringWithAbsoluteTime`,
  `CFDateFormatterGetAbsoluteTimeFromString`, `__CFDateFormatterHandleAmbiguousYear`): the date
  format of an `ISO8601DateFormatter`, its texts and its parse;
- `ICUDateFormatter.swift` in `Sources/FoundationEssentials/`, from the same functions and
  `__ApplyUDateFormatSymbol`, `CFDateFormatterSetFormat`, `CFDateFormatterCopyProperty`,
  `CFDateFormatterCreateDateFormatFromTemplate` and `_CFDateFormatterStripAMPMIndicators`: the date
  format of a `DateFormatter`, its texts, its parse, its symbols and the pattern of a template;
- `DateFormatterState.swift` in `Sources/FoundationEssentials/`, from `DateFormatter.swift` of
  upstream's `Sources/Foundation/` (`State`, `copy(with:)`,
  `localizedString(from:dateStyle:timeStyle:)`, `setLocalizedDateFormatFromTemplate(_:)`) and
  `CFDateFormatter.c` (`__CreateCFDateFormatter`): what a `DateFormatter` keeps and the values
  nobody assigned, its copy, and the members made of others;
- `FormatterContext.swift` in `Sources/FoundationEssentials/`, from `Formatter.swift` of upstream's
  `Sources/Foundation/` (`Context`): the enumeration `Formatter.Context`.

Of the row CGFloat:

- `CGFloat.swift` in `Sources/CoreGraphics/`, from `CGFloat.swift` of upstream's
  `Sources/Foundation/`: the structure over its native value and its conformances, each member the
  native value's own, and its coding through a single-value container.

Of the row CFError, what `NSError` answers:

- `CFError.swift`, from `CFError.c` (`_CFErrorCopyUserInfoKey`,
  `_CFErrorCreateLocalizedDescription`, `_CFErrorCreateLocalizedFailureReason`,
  `_CFErrorCreateLocalizedRecoverySuggestion`, `__CFErrorEqual`, `__CFErrorHash`,
  `_CFErrorFormatDebugDescriptionAux`, `userInfoKeyValueShow`): the order in which a key is looked
  up, the localized description, the failure reason and the recovery suggestion, equality, the hash
  and the description.

Of the row CFPropertyList, the codec of property lists:

- `CFPropertyList.swift`, from `CFPropertyList.c` (`__CFPropertyListCreateError`,
  `__CFPropertyListIsValidAux`, `_appendEscapedString`, `_plistAppendCharacters`,
  `_XMLPlistAppendDataUsingBase64`, `_CFAppendXML0`, `_CFGenerateXMLPropertyListToData`,
  `encodingForXMLData`, `_CFPropertyListCreateFromUTF8Data`, `_CFPropertyListCreateWithData`),
  `CFNumber.c` (`__CFNumberCreateFormattingDescriptionAsFloat64`) and `CFDate.c`
  (`__CFYMDFromAbsolute`, `__CFAbsoluteFromYMD`, `CFAbsoluteTimeGetGregorianDate`,
  `CFGregorianDateGetAbsoluteTime`): what a property list is, its XML form, and the reading of data in
  whichever form it has;
- `CFPropertyListXML.swift`, from `CFPropertyList.c` (the functions from `lineNumber` to
  `parseXMLPropertyList`), `CFStringScanner.c` (`__CFStringScanDouble`) and
  `include/ForFoundationOnly.h` (`__CFIsWhitespace`): the parser of the XML form;
- `CFOldStylePList.swift`, from `CFOldStylePList.c` and `CFBuiltinConverters.c`
  (`NSToPrecompUnicodeTable`): the parser of the old style and of strings files;
- `CFBinaryPList.swift`, from `CFBinaryPList.c` (the functions its header names) and `CFNumber.c`
  (`CFNumberCreate`): the binary form, written and read. The UID object describes its reference
  payload as observed in the archive inspections in `docs/spec/Foundation/NSCoding.md` (Y16)
  and `docs/spec/Foundation/NSAttributedString.md` (W1–W9);
- `CFStringEncodingNames.swift`, from `CFStringEncodingDatabase.c`
  (`__CFStringEncodingGetFromCanonicalName`, `__CFStringEncodingGetFromWindowsCodePage` and the tables
  they use), `CFStringUtilities.c` (`CFStringConvertIANACharSetNameToEncoding`) and `CFICUConverters.c`
  (`__CFStringEncodingGetFromICUName`). These resolve an XML declaration's encoding, looking up
  aliases with the ICU library of the pinned Swift toolchain (ADR-0041).

* `FoundationEssentials/CFLocaleIdentifier.c`: the two legacy identifier
  canonicalizers and their complete lookup tables, from
  `Sources/CoreFoundation/CFLocaleIdentifier.c`. Nashi replaced the CFString
  interface with a C string interface and builds the file into FoundationEssentials.

## What is Nashi's own

In `Sources/Foundation/String/`, what the Swift files here use: `StringComparison.swift` (the code
units of a text, the properties of characters, the options), `StringClusters.swift` (the categories
of characters, the sequences of pictographs), `StringCase.swift` (case mappings and categories
for characters that are passed over), `StringCaseTables.swift` (the oracle's cased-letter set),
`StringUnicodeData.swift` and
`StringWidth.swift`. `Sources/Foundation/Bridge/Collections.h` declares the functions of
`CFStringHash.m`, which `NSString.m` and `StandardLibrary.m` beside it call.

In `Sources/Foundation/Number/NSNumber.swift`, the class itself: its initializers and accessors, the
reading of the stored bytes, the strings, the comparison, and the unsigned value of a small whole
number, which the oracle's answers decide.

In `Sources/Foundation/Bridge/`, `Collections.h`, which declares the table and the functions of
`CFBasicHash.m`, and `HashTable.m`: the marker of a removed entry, the search, which sends messages
to keys that may change the table, the growth of a set's table by the oracle's rules, and
reserving, copying, emptying and reading a table. `NSDictionary.m` and `NSSet.m` use both files.

In `Sources/Foundation/Formatter/ISO8601DateFormatter.swift`, the class and its options.

In `Sources/Foundation/ValueTypes/Essentials/`, `DateFormatter.swift`: the class as its pages
declare it, whose members hand to `DateFormatterState`, the behaviors, and
`getObjectValue(_:for:range:)`; `CalendarICUName.swift`: which calendars ICU has data for; and
`FormatterCapitalization.swift`: what ICU is given for each case of `Formatter.Context`.

In `Sources/Foundation/Error/`, `NSError.swift`: the members and the keys of the class, the values a
user info holds and how they are printed and compared, and the table of providers; and
`SystemErrorDomains.swift`: what the four domains of the system answer. `CFError.swift` uses both.

In `Sources/Foundation/PropertyList/PropertyListSerialization.swift`, the class, its errors for what
cannot be written, the names of the types in them, and what the members of `NSArray` and `NSDictionary`
that read and write a file share; in `Sources/Foundation/Dictionary/NSDictionary.m`, the two functions
that put a key into a dictionary without copying it; and in
`Sources/Foundation/Notification/ObjectIdentity.swift`, which equal objects are one object.

### `file-manager-error-descriptions`

Use the Cocoa domain's named-file descriptions for the FileManager operation
errors recorded in `docs/spec/Foundation/FileManager.md`.

Files changed: `Sources/Foundation/CFError.swift`.

### `date-formatter-coding`

Expose the assigned pattern and symbols to DateFormatter's keyed settings snapshot.
Symbol kinds have string raw values for stable snapshot keys. The state keeps explicit context
assignments distinct from a fresh formatter’s default for keyed archives.

Files changed: `Sources/FoundationEssentials/DateFormatterState.swift`,
`Sources/FoundationEssentials/ICUDateFormatter.swift`.

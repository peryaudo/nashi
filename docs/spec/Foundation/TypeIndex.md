<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/TypeIndex

Spec memo of the type index of Foundation (ADR-0131, Decision 1). The original inventory
was a baseline area. The target declaration pass adds the types whose members have not yet been
transcribed in `Sources/Foundation/TypeIndex/Declarations.swift`. It gives `api-docs/Foundation.json` one entry for each
class, structure, enumeration, protocol, type alias and global function that the Foundation topic
pages list and that `api-docs` did not hold before this item. With those entries, any Foundation
name an app writes can be attributed to an entry. Members are generally not transcribed: each entry of a
class, structure, enumeration or protocol carries `"membersTranscribed": false`. Seven
`Progress` members used by this area’s behavior probes are the limited exception. The
`Morphology` and `Progress` families, including the sampled members, now have their own
API inventory areas, `Foundation/Morphology` and `Foundation/Progress`. Their public
TypeIndex probes keep their original paths. The full inventories remain untranscribed,
so their type entries retain `membersTranscribed: false` until their own areas transcribe
the complete members.

Its claim about Apple is that each name below is declared, with the kind, declaration,
availability and deprecation that the name's reference page gives (a compile probe per name tests
it), and that a sample of names prints as the "Printed type names" section records.

## Sources

Fetched 2026-12-13, one page at a time, at least 1.1 s apart. The pages were read as the page data
that the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`).

- [F] The Foundation root page, <https://developer.apple.com/documentation/foundation>, and the
  topic pages reachable from it. A topic page is a page whose role is a collection group or an
  article and whose path is under `/documentation/foundation`. The walk followed every topic page
  that [F] or another topic page lists in its topic sections. It entered no page of a symbol.
  It reached the 71 pages named under "Topic pages read".
- [S] The reference page of each of the 330 names below. Its URL is the entry's `url` in
  `api-docs/Foundation.json`. The entry's `declaration` is the Swift declaration on the page,
  with whitespace collapsed. `availability` gives, for each of the seven platforms, the version
  that the page names as the start, and `null` where the page names no version or says the
  platform lacks the name. `deprecated` and `deprecatedAt` come from the page's per-platform
  deprecation. Some pages give a deprecation version above the current iOS release (27.0, 27.3).
  Those entries say what the page says, and U4 covers them.

## What the index holds and what it leaves out

- In: every symbol that a topic page lists, whose path is under `/documentation/foundation`, and
  whose declaration begins with `class`, `struct`, `enum`, `protocol`, `typealias` or `func`.
  A nested type counts when a topic page lists it (`Decimal.FormatStyle`, `Decimal.ParseStrategy`,
  `URL.FormatStyle`, `Morphology.Pronoun`, `URLError.NetworkUnavailableReason`).
- Out, already in `api-docs`: 82 listed names had an entry, by URL or by name, before this item
  (for example `Data`, `URL`, `NSString`, `CharacterSet`, `Timer`, `NSError`). They keep their
  area, including `Stream`, `InputStream`, and `OutputStream` in Foundation/PropertyList.
- Out, other kinds: global variables and constants (190 listed `var` and `let` names) and the
  three macros `#bundle`, `#Expression` and `#Predicate`. ADR-0131 counts none of them as a
  first name of a row. An item that needs one of them writes its entry.
- Out, not on a topic page: a type that is listed only on another symbol's page (for example
  `URLProtocol`, `URLResourceValues`, `AttributeContainer`, `NSAttributedString.Key`) is not
  in this index. ADR-0131 already queues `Foundation/URLProtocol` as an area of its own. Any
  other such name gets its entry from the item that implements it.

Original top-level and nested type/function inventory: 330 entries (163 classes, 51 structures, 16 enumerations, 42 protocols, 8 type aliases,
50 functions). 265 name an iOS version, and 7 of those are deprecated. 65 name no iOS version
(macOS-only names such as `NSAppleScript`, `Host`, `NSUserNotification`, `NSPoint`), and those
have `compileProbe: null`.

## Topic pages read

- Foundation <https://developer.apple.com/documentation/foundation>
- Numbers, Data, and Basic Values <https://developer.apple.com/documentation/foundation/numbers-data-and-basic-values>
- Strings and Text <https://developer.apple.com/documentation/foundation/strings-and-text>
- Collections <https://developer.apple.com/documentation/foundation/collections>
- Dates and Times <https://developer.apple.com/documentation/foundation/dates-and-times>
- Units and Measurement <https://developer.apple.com/documentation/foundation/units-and-measurement>
- Data Formatting <https://developer.apple.com/documentation/foundation/data-formatting>
- Filters and Sorting <https://developer.apple.com/documentation/foundation/filters-and-sorting>
- Task Management <https://developer.apple.com/documentation/foundation/task-management>
- Resources <https://developer.apple.com/documentation/foundation/resources>
- Notifications <https://developer.apple.com/documentation/foundation/notifications>
- App Extension Support <https://developer.apple.com/documentation/foundation/app-extension-support>
- Errors and Exceptions <https://developer.apple.com/documentation/foundation/errors-and-exceptions>
- Scripting Support <https://developer.apple.com/documentation/foundation/scripting-support>
- File System <https://developer.apple.com/documentation/foundation/file-system>
- Archives and Serialization <https://developer.apple.com/documentation/foundation/archives-and-serialization>
- Settings <https://developer.apple.com/documentation/foundation/settings>
- Spotlight <https://developer.apple.com/documentation/foundation/spotlight>
- iCloud <https://developer.apple.com/documentation/foundation/icloud>
- Optimizing Your App’s Data for iCloud Backup <https://developer.apple.com/documentation/foundation/optimizing-your-app-s-data-for-icloud-backup>
- URL Loading System <https://developer.apple.com/documentation/foundation/url-loading-system>
- Bonjour <https://developer.apple.com/documentation/foundation/bonjour>
- XPC <https://developer.apple.com/documentation/foundation/xpc>
- Object Runtime <https://developer.apple.com/documentation/foundation/object-runtime>
- Processes and Threads <https://developer.apple.com/documentation/foundation/processes-and-threads>
- Streams, Sockets, and Ports <https://developer.apple.com/documentation/foundation/streams-sockets-and-ports>
- Foundation Enumerations <https://developer.apple.com/documentation/foundation/foundation-enumerations>
- Foundation Data Types <https://developer.apple.com/documentation/foundation/foundation-data-types>
- String Encodings <https://developer.apple.com/documentation/foundation/1497293-string-encodings>
- Attributed String Supporting Types <https://developer.apple.com/documentation/foundation/attributed-string-supporting-types>
- Deprecated String Encodings <https://developer.apple.com/documentation/foundation/1497268-deprecated-string-encodings>
- Format Style Configurations <https://developer.apple.com/documentation/foundation/format-style-configurations>
- Creating a user activity object <https://developer.apple.com/documentation/foundation/creating-a-user-activity-object>
- Implementing Handoff in Your App <https://developer.apple.com/documentation/foundation/implementing-handoff-in-your-app>
- Supporting the creation of Quick Notes <https://developer.apple.com/documentation/foundation/supporting-the-creation-of-quick-notes>
- Supporting suggestions in your app’s share extension <https://developer.apple.com/documentation/foundation/supporting-suggestions-in-your-app-s-share-extension>
- NSComparisonMethods <https://developer.apple.com/documentation/foundation/nscomparisonmethods>
- NSScriptObjectSpecifiers <https://developer.apple.com/documentation/foundation/nsscriptobjectspecifiers>
- Improving performance and stability when accessing the file system <https://developer.apple.com/documentation/foundation/improving-performance-and-stability-when-accessing-the-file-system>
- Using the file system effectively <https://developer.apple.com/documentation/foundation/using-the-file-system-effectively>
- About Apple File System <https://developer.apple.com/documentation/foundation/about-apple-file-system>
- File System Error Codes <https://developer.apple.com/documentation/foundation/file-system-error-codes>
- Encoding and Decoding Custom Types <https://developer.apple.com/documentation/foundation/encoding-and-decoding-custom-types>
- XML Processing and Modeling <https://developer.apple.com/documentation/foundation/xml-processing-and-modeling>
- Accessing settings from your code <https://developer.apple.com/documentation/foundation/accessing-settings-from-your-code>
- Adding a settings interface to your app <https://developer.apple.com/documentation/foundation/adding-a-settings-interface-to-your-app>
- Building a Settings bundle for your app <https://developer.apple.com/documentation/foundation/building-a-settings-bundle-for-your-app>
- iCloud Error Codes <https://developer.apple.com/documentation/foundation/icloud-error-codes>
- Fetching website data into memory <https://developer.apple.com/documentation/foundation/fetching-website-data-into-memory>
- Analyzing HTTP traffic with Instruments <https://developer.apple.com/documentation/foundation/analyzing-http-traffic-with-instruments>
- Uploading data to a website <https://developer.apple.com/documentation/foundation/uploading-data-to-a-website>
- Uploading streams of data <https://developer.apple.com/documentation/foundation/uploading-streams-of-data>
- Pausing and resuming uploads <https://developer.apple.com/documentation/foundation/pausing-and-resuming-uploads>
- Downloading files from websites <https://developer.apple.com/documentation/foundation/downloading-files-from-websites>
- Pausing and resuming downloads <https://developer.apple.com/documentation/foundation/pausing-and-resuming-downloads>
- Downloading files in the background <https://developer.apple.com/documentation/foundation/downloading-files-in-the-background>
- Accessing cached data <https://developer.apple.com/documentation/foundation/accessing-cached-data>
- Handling an authentication challenge <https://developer.apple.com/documentation/foundation/handling-an-authentication-challenge>
- URL Loading System error info keys <https://developer.apple.com/documentation/foundation/url-loading-system-error-info-keys>
- Legacy URL Loading Systems <https://developer.apple.com/documentation/foundation/legacy-url-loading-systems>
- Classes Bridged to Swift Standard Library Value Types <https://developer.apple.com/documentation/foundation/classes-bridged-to-swift-standard-library-value-types>
- Memory Management Functions <https://developer.apple.com/documentation/foundation/memory-management-functions>
- Objective-C Runtime Utilities <https://developer.apple.com/documentation/foundation/objective-c-runtime-utilities>
- Foundation Framework Version Numbers <https://developer.apple.com/documentation/foundation/foundation-framework-version-numbers>
- Distributed Objects Support <https://developer.apple.com/documentation/foundation/distributed-objects-support>
- Objective-C Garbage Collection <https://developer.apple.com/documentation/foundation/objective-c-garbage-collection>
- Byte Order Utilities <https://developer.apple.com/documentation/foundation/byte-order-utilities>
- Performing manual server trust authentication <https://developer.apple.com/documentation/foundation/performing-manual-server-trust-authentication>
- URL Session Background Task Cancellation Reasons <https://developer.apple.com/documentation/foundation/url-session-background-task-cancellation-reasons>
- Memory Allocation Options <https://developer.apple.com/documentation/foundation/1539826-memory-allocation-options>
- Byte Order <https://developer.apple.com/documentation/foundation/byte-order-constants>

## Names by topic page

Each name is listed under the first topic page that lists it, with its kind and its iOS
version. Its URL is in `api-docs/Foundation.json`.

### Numbers, Data, and Basic Values

<https://developer.apple.com/documentation/foundation/numbers-data-and-basic-values>

- `AffineTransform` (struct, no iOS version listed)
- `ContiguousBytes` (protocol, iOS 8.0)
- `DataProtocol` (protocol, iOS 8.0)
- `Decimal` (struct, iOS 2.0)
- `MutableDataProtocol` (protocol, iOS 8.0)
- `NSEdgeInsets` (struct, no iOS version listed)
- `NSPoint` (typealias, no iOS version listed)
- `NSRect` (typealias, no iOS version listed)
- `NSSize` (typealias, no iOS version listed)
- `UUID` (struct, iOS 6.0)

### Strings and Text

<https://developer.apple.com/documentation/foundation/strings-and-text>

- `AttributedString` (struct, iOS 15.0)
- `AttributedSubstring` (struct, iOS 15.0)
- `CustomLocalizedStringResourceConvertible` (protocol, iOS 16.0)
- `Locale` (struct, iOS 8.0, also on Data Formatting, Dates and Times)
- `LocalizedStringResource` (struct, iOS 16.0)
- `NSDataDetector` (class, iOS 4.0)
- `NSLinguisticTagger` (class, iOS 5.0, deprecated)
- `NSLocalizedString(_:tableName:bundle:value:comment:)` (function, iOS 8.0)
- `NSOrthography` (class, iOS 4.0)
- `NSRegularExpression` (class, iOS 4.0)
- `NSSpellServer` (class, no iOS version listed)
- `NSSpellServerDelegate` (protocol, no iOS version listed)
- `NSTextCheckingResult` (class, iOS 4.0)
- `Scanner` (class, iOS 2.0)
- `URLResource` (struct, iOS 16.0)

### Collections

<https://developer.apple.com/documentation/foundation/collections>

- `IndexPath` (struct, iOS 8.0)
- `NSCache` (class, iOS 4.0)
- `NSHashTable` (class, iOS 6.0)
- `NSMapTable` (class, iOS 6.0)
- `NSPointerArray` (class, iOS 6.0)
- `NSPurgeableData` (class, iOS 4.0)

### Dates and Times

<https://developer.apple.com/documentation/foundation/dates-and-times>

- `DateComponents` (struct, iOS 8.0)
- `DateComponentsFormatter` (class, iOS 8.0, also on Data Formatting; its entry now lies in area Foundation/DateComponentsFormatter)
- `DateInterval` (struct, iOS 10.0)
- `DateIntervalFormatter` (class, iOS 8.0, also on Data Formatting)
- `TimeZone` (struct, iOS 8.0)

### Units and Measurement

<https://developer.apple.com/documentation/foundation/units-and-measurement>

- `MeasurementFormatUnitUsage` (struct, iOS 15.0)
- `UnitAcceleration` (class, iOS 10.0)
- `UnitAngle` (class, iOS 10.0)
- `UnitArea` (class, iOS 10.0)
- `UnitConcentrationMass` (class, iOS 10.0)
- `UnitDispersion` (class, iOS 10.0)
- `UnitElectricCharge` (class, iOS 10.0)
- `UnitElectricCurrent` (class, iOS 10.0)
- `UnitElectricPotentialDifference` (class, iOS 10.0)
- `UnitElectricResistance` (class, iOS 10.0)
- `UnitEnergy` (class, iOS 10.0)
- `UnitFrequency` (class, iOS 10.0)
- `UnitFuelEfficiency` (class, iOS 10.0)
- `UnitIlluminance` (class, iOS 10.0)
- `UnitInformationStorage` (class, iOS 13.0)
- `UnitPower` (class, iOS 10.0)
- `UnitPressure` (class, iOS 10.0)
- `UnitSpeed` (class, iOS 10.0)
- `UnitVolume` (class, iOS 10.0)

### Data Formatting

<https://developer.apple.com/documentation/foundation/data-formatting>

- `ByteCountFormatter` (class, iOS 6.0)
- `Decimal.FormatStyle` (struct, iOS 15.0)
- `Decimal.ParseStrategy` (struct, iOS 15.0)
- `EnergyFormatter` (class, iOS 8.0)
- `FloatingPointFormatStyle` (struct, iOS 15.0)
- `FloatingPointParseStrategy` (struct, iOS 15.0)
- `FormatStyle` (protocol, iOS 15.0)
- `FormatStyleCapitalizationContext` (struct, iOS 15.0)
- `InflectionConcept` (enum, iOS 17.0)
- `InflectionRule` (enum, iOS 15.0)
- `IntegerFormatStyle` (struct, iOS 15.0)
- `IntegerParseStrategy` (struct, iOS 15.0)
- `LengthFormatter` (class, iOS 8.0)
- `ListFormatStyle` (struct, iOS 15.0)
- `ListFormatter` (class, iOS 13.0)
- `MassFormatter` (class, iOS 8.0)
- `MeasurementFormatter` (class, iOS 10.0)
- `Morphology` (struct, iOS 15.0)
- `Morphology.Pronoun` (struct, iOS 17.0)
- `ParseableFormatStyle` (protocol, iOS 15.0)
- `ParseStrategy` (protocol, iOS 15.0)
- `PersonNameComponents` (struct, iOS 9.0)
- `PersonNameComponentsFormatter` (class, iOS 9.0)
- `RelativeDateTimeFormatter` (class, iOS 13.0)
- `StringStyle` (struct, iOS 15.0)
- `TermOfAddress` (struct, iOS 17.0)
- `URL.FormatStyle` (struct, iOS 16.0)

### Filters and Sorting

<https://developer.apple.com/documentation/foundation/filters-and-sorting>

- `ComparableComparator` (struct, iOS 15.0)
- `ComparisonResult` (enum, iOS 2.0)
- `KeyPathComparator` (struct, iOS 15.0)
- `NSComparisonPredicate` (class, iOS 3.0; its entry has since moved to
  `Foundation/NSPredicate`)
- `NSCompoundPredicate` (class, iOS 3.0; its entry has since moved to
  `Foundation/NSPredicate`)
- `NSExpression` (class, iOS 3.0; its entry has since moved to
  `Foundation/NSPredicate`)
- `NSPredicate` (class, iOS 3.0; its entry has since moved to
  `Foundation/NSPredicate`)
- `NSSortDescriptor` (class, iOS 2.0)
- `Predicate` (struct, iOS 17.0)
- `PredicateBindings` (struct, iOS 17.0)
- `PredicateCodableConfiguration` (struct, iOS 17.0)
- `PredicateCodableKeyPathProviding` (protocol, iOS 17.0)
- `PredicateError` (struct, iOS 17.0)
- `PredicateExpression` (protocol, iOS 17.0)
- `PredicateExpressions` (enum, iOS 17.0)
- `SortComparator` (protocol, iOS 15.0)
- `SortDescriptor` (struct, iOS 15.0)
- `SortOrder` (enum, iOS 15.0)
- `StandardPredicateExpression` (protocol, iOS 17.0)

### Task Management

<https://developer.apple.com/documentation/foundation/task-management>

- `NSBackgroundActivityScheduler` (class, no iOS version listed)
- `NSUserActivity` (class, iOS 8.0, also on App Extension Support)
- `NSUserActivityDelegate` (protocol, iOS 8.0, also on App Extension Support)
- `NSUserNotification` (class, no iOS version listed, deprecated)
- `NSUserNotificationAction` (class, no iOS version listed, deprecated)
- `NSUserNotificationCenter` (class, no iOS version listed, deprecated)
- `NSUserNotificationCenterDelegate` (protocol, no iOS version listed)
- `ObservableObject` (typealias, iOS 13.0)
- `ProcessInfo` (class, iOS 2.0, also on Processes and Threads)
- `Progress` (class, iOS 7.0)
- `ProgressManager` (class, iOS 27.0)
- `ProgressReporter` (class, iOS 27.0)
- `ProgressReporting` (protocol, iOS 2.0)
- `Published` (typealias, iOS 13.0)
- `Subprogress` (struct, iOS 27.0)
- `UndoManager` (class, iOS 3.0)

### Resources

<https://developer.apple.com/documentation/foundation/resources>

- `Bundle` (class, iOS 2.0)
- `NSBundleResourceRequest` (class, iOS 9.0, deprecated)

### Notifications

<https://developer.apple.com/documentation/foundation/notifications>

- `DistributedNotificationCenter` (class, no iOS version listed)
- `NotificationQueue` (class, iOS 2.0)

### App Extension Support

<https://developer.apple.com/documentation/foundation/app-extension-support>

- `NSExtensionContext` (class, iOS 8.0)
- `NSExtensionItem` (class, iOS 8.0)
- `NSExtensionRequestHandling` (protocol, iOS 2.0)
- `NSItemProvider` (class, iOS 8.0)

### Errors and Exceptions

<https://developer.apple.com/documentation/foundation/errors-and-exceptions>

- `NSAssertionHandler` (class, iOS 2.0)
- `NSException` (class, iOS 2.0)
- `NSLog(_:_:)` (function, iOS 8.0)
- `NSLogv(_:_:)` (function, iOS 2.0)

### Scripting Support

<https://developer.apple.com/documentation/foundation/scripting-support>

- `NSAppleEventDescriptor` (class, no iOS version listed)
- `NSAppleEventManager` (class, no iOS version listed)
- `NSAppleScript` (class, no iOS version listed)
- `NSClassDescription` (class, no iOS version listed)
- `NSCloneCommand` (class, no iOS version listed)
- `NSCloseCommand` (class, no iOS version listed)
- `NSCountCommand` (class, no iOS version listed)
- `NSCreateCommand` (class, no iOS version listed)
- `NSDeleteCommand` (class, no iOS version listed)
- `NSExistsCommand` (class, no iOS version listed)
- `NSGetCommand` (class, no iOS version listed)
- `NSIndexSpecifier` (class, no iOS version listed)
- `NSLogicalTest` (class, no iOS version listed)
- `NSMiddleSpecifier` (class, no iOS version listed)
- `NSMoveCommand` (class, no iOS version listed)
- `NSNameSpecifier` (class, no iOS version listed)
- `NSPositionalSpecifier` (class, no iOS version listed)
- `NSPropertySpecifier` (class, no iOS version listed)
- `NSQuitCommand` (class, no iOS version listed)
- `NSRandomSpecifier` (class, no iOS version listed)
- `NSRangeSpecifier` (class, no iOS version listed)
- `NSRelativeSpecifier` (class, no iOS version listed)
- `NSScriptClassDescription` (class, no iOS version listed)
- `NSScriptCoercionHandler` (class, no iOS version listed)
- `NSScriptCommand` (class, no iOS version listed)
- `NSScriptCommandDescription` (class, no iOS version listed)
- `NSScriptExecutionContext` (class, no iOS version listed)
- `NSScriptObjectSpecifier` (class, no iOS version listed)
- `NSScriptSuiteRegistry` (class, no iOS version listed)
- `NSScriptWhoseTest` (class, no iOS version listed)
- `NSSetCommand` (class, no iOS version listed)
- `NSSpecifierTest` (class, no iOS version listed)
- `NSUniqueIDSpecifier` (class, no iOS version listed)
- `NSWhoseSpecifier` (class, no iOS version listed)

### File System

<https://developer.apple.com/documentation/foundation/file-system>

- `FileHandle` (class, iOS 2.0)
- `FileManager` (class, iOS 2.0, also on iCloud)
- `FileManagerDelegate` (protocol, iOS 2.0, also on iCloud)
- `FileWrapper` (class, iOS 4.0)
- `NSFileAccessIntent` (class, iOS 8.0)
- `NSFileCoordinator` (class, iOS 5.0)
- `NSFilePresenter` (protocol, iOS 2.0)
- `NSFileSecurity` (class, iOS 5.0)
- `NSFileVersion` (class, iOS 5.0)

### Archives and Serialization

<https://developer.apple.com/documentation/foundation/archives-and-serialization>

- `CodableConfiguration` (struct, iOS 15.0)
- `CodableWithConfiguration` (typealias, iOS 15.0)
- `DecodableWithConfiguration` (protocol, iOS 15.0)
- `DecodingConfigurationProviding` (protocol, iOS 15.0)
- `EncodableWithConfiguration` (protocol, iOS 15.0)
- `EncodingConfigurationProviding` (protocol, iOS 15.0)
- `JSONSerialization` (class, iOS 5.0; its entry has since moved to
  `Foundation/JSONSerialization`)
- `NSArchiver` (class, iOS 2.0, deprecated)
- `NSKeyedArchiverDelegate` (protocol, iOS 2.0)
- `NSKeyedUnarchiverDelegate` (protocol, iOS 2.0)
- `NSSecureUnarchiveFromDataTransformer` (class, iOS 12.0)
- `NSUnarchiver` (class, iOS 2.0, deprecated)
- `PropertyListDecoder` (class, iOS 8.0)

### Settings

<https://developer.apple.com/documentation/foundation/settings>

- `NSUbiquitousKeyValueStore` (class, iOS 5.0, also on iCloud; its entry has since moved to
  `Foundation/NSUbiquitousKeyValueStore`)
- `UserDefaults` (class, iOS 2.0)

### Spotlight

<https://developer.apple.com/documentation/foundation/spotlight>

- `NSMetadataItem` (class, iOS 5.0, also on iCloud)
- `NSMetadataQuery` (class, iOS 5.0, also on iCloud)
- `NSMetadataQueryDelegate` (protocol, iOS 2.0, also on iCloud)

### URL Loading System

<https://developer.apple.com/documentation/foundation/url-loading-system>

- `CachedURLResponse` (class, iOS 2.0; its entry has since moved to `Foundation/URLCache`)
- `HTTPCookie` (class, iOS 2.0)
- `HTTPCookieStorage` (class, iOS 2.0)
- `HTTPURLResponse` (class, iOS 2.0)
- `NSMutableURLRequest` (class, iOS 2.0)
- `NSURLRequest` (class, iOS 2.0)
- `URLAuthenticationChallenge` (class, iOS 2.0)
- `URLCache` (class, iOS 2.0; its entry has since moved to `Foundation/URLCache`)
- `URLCredential` (class, iOS 2.0)
- `URLCredentialStorage` (class, iOS 2.0)
- `URLError` (struct, iOS 8.0)
- `URLProtectionSpace` (class, iOS 2.0)
- `URLRequest` (struct, iOS 8.0)
- `URLResponse` (class, iOS 2.0)
- `URLSession` (class, iOS 7.0; its entry has since moved to `Foundation/URLSession`)
- `URLSessionTask` (class, iOS 7.0; its entry has since moved to `Foundation/URLSession`)

### Bonjour

<https://developer.apple.com/documentation/foundation/bonjour>

- `NetService` (class, iOS 2.0, deprecated)
- `NetServiceBrowser` (class, iOS 2.0, deprecated)
- `NetServiceBrowserDelegate` (protocol, iOS 2.0)
- `NetServiceDelegate` (protocol, iOS 2.0)

### XPC

<https://developer.apple.com/documentation/foundation/xpc>

- `NSXPCCoder` (class, iOS 6.0)
- `NSXPCConnection` (class, iOS 6.0)
- `NSXPCInterface` (class, iOS 6.0)
- `NSXPCListener` (class, iOS 6.0)
- `NSXPCListenerDelegate` (protocol, iOS 2.0)
- `NSXPCListenerEndpoint` (class, iOS 6.0)
- `NSXPCProxyCreating` (protocol, iOS 2.0)

### Object Runtime

<https://developer.apple.com/documentation/foundation/object-runtime>

- `NSProxy` (class, iOS 2.0)
- `ValueTransformer` (class, iOS 3.0)

### Processes and Threads

<https://developer.apple.com/documentation/foundation/processes-and-threads>

- `NSConditionLock` (class, iOS 2.0)
- `NSDistributedLock` (class, no iOS version listed)
- `NSUserAppleScriptTask` (class, no iOS version listed)
- `NSUserAutomatorTask` (class, no iOS version listed)
- `NSUserScriptTask` (class, no iOS version listed)
- `NSUserUnixTask` (class, no iOS version listed)
- `Process` (class, no iOS version listed, also on Streams, Sockets, and Ports)

### Streams, Sockets, and Ports

<https://developer.apple.com/documentation/foundation/streams-sockets-and-ports>

- `Host` (class, no iOS version listed, deprecated)
- `Pipe` (class, iOS 2.0)
- `SocketPort` (class, no iOS version listed)
- `StreamDelegate` (protocol, iOS 2.0)

### Foundation Enumerations

<https://developer.apple.com/documentation/foundation/foundation-enumerations>

- `NSGrammaticalCase` (enum, iOS 17.0)
- `NSGrammaticalDefiniteness` (enum, iOS 17.0)
- `NSGrammaticalDetermination` (enum, iOS 17.0)
- `NSGrammaticalPerson` (enum, iOS 17.0)
- `NSGrammaticalPronounType` (enum, iOS 17.0)
- `NSKeyValueChange` (enum, iOS 2.0)
- `NSKeyValueObservingOptions` (struct, iOS 2.0)
- `NSKeyValueSetMutationKind` (enum, iOS 2.0)

### Foundation Data Types

<https://developer.apple.com/documentation/foundation/foundation-data-types>

- `AsyncCharacterSequence` (struct, iOS 15.0)
- `AsyncLineSequence` (struct, iOS 15.0)
- `AsyncUnicodeScalarSequence` (struct, iOS 15.0)
- `DiscreteFormatStyle` (protocol, iOS 18.0)
- `Expression` (struct, iOS 18.0)
- `NSAttributedStringFormattingContextKey` (struct, iOS 2.0)
- `NSKeyValueChangeKey` (struct, iOS 2.0)
- `NSKeyValueObservation` (class, iOS 8.0)
- `NSKeyValueObservedChange` (struct, iOS 8.0)
- `NSKeyValueObservingCustomization` (protocol, iOS 8.0)
- `NSKeyValueOperator` (struct, iOS 2.0)
- `NSKeyValueSharedObservers` (class, iOS 18.0)
- `NSKeyValueSharedObserversSnapshot` (class, iOS 18.0)
- `PresentationIntent` (struct, iOS 15.0)
- `uuid_string_t` (typealias, iOS 2.0)
- `uuid_t` (typealias, iOS 2.0)

### Attributed String Supporting Types

<https://developer.apple.com/documentation/foundation/attributed-string-supporting-types>

- `AttributedStringProtocol` (protocol, iOS 15.0)
- `AttributeScope` (protocol, iOS 15.0)

### Format Style Configurations

<https://developer.apple.com/documentation/foundation/format-style-configurations>

- `CurrencyFormatStyleConfiguration` (enum, iOS 15.0)
- `DescriptiveNumberFormatConfiguration` (enum, iOS 15.0)
- `NumberFormatStyleConfiguration` (enum, iOS 15.0)

### XML Processing and Modeling

<https://developer.apple.com/documentation/foundation/xml-processing-and-modeling>

- `XMLDocument` (class, no iOS version listed)
- `XMLDTD` (class, no iOS version listed)
- `XMLDTDNode` (class, no iOS version listed)
- `XMLElement` (class, no iOS version listed)
- `XMLNode` (class, no iOS version listed)
- `XMLParser` (class, iOS 2.0)
- `XMLParserDelegate` (protocol, iOS 2.0)

### URL Loading System error info keys

<https://developer.apple.com/documentation/foundation/url-loading-system-error-info-keys>

- `URLError.NetworkUnavailableReason` (enum, iOS 13.0)

### Legacy URL Loading Systems

<https://developer.apple.com/documentation/foundation/legacy-url-loading-systems>

- `NSURLConnection` (class, iOS 2.0)
- `NSURLConnectionDataDelegate` (protocol, iOS 2.0)
- `NSURLConnectionDelegate` (protocol, iOS 2.0)
- `NSURLConnectionDownloadDelegate` (protocol, iOS 2.0)
- `NSURLDownload` (class, no iOS version listed)
- `NSURLDownloadDelegate` (protocol, no iOS version listed)
- `NSURLHandle` (class, no iOS version listed)
- `URLAuthenticationChallengeSender` (protocol, iOS 2.0)

### Memory Management Functions

<https://developer.apple.com/documentation/foundation/memory-management-functions>

- `CFBridgingRetain(_:)` (function, iOS 2.0)
- `NSAllocateMemoryPages(_:)` (function, iOS 2.0)
- `NSCopyMemoryPages(_:_:_:)` (function, iOS 2.0)
- `NSDeallocateMemoryPages(_:_:)` (function, iOS 2.0)
- `NSLogPageSize()` (function, iOS 2.0)
- `NSPageSize()` (function, iOS 2.0)
- `NSRealMemoryAvailable()` (function, iOS 2.0, deprecated)
- `NSRoundDownToMultipleOfPageSize(_:)` (function, iOS 2.0)
- `NSRoundUpToMultipleOfPageSize(_:)` (function, iOS 2.0)

### Objective-C Runtime Utilities

<https://developer.apple.com/documentation/foundation/objective-c-runtime-utilities>

- `NSGetSizeAndAlignment(_:_:_:)` (function, iOS 2.0)
- `NSProtocolFromString(_:)` (function, iOS 2.0)
- `NSStringFromProtocol(_:)` (function, iOS 2.0)

### Distributed Objects Support

<https://developer.apple.com/documentation/foundation/distributed-objects-support>

- `MessagePort` (class, iOS 2.0)
- `NSMachPort` (class, iOS 2.0)
- `NSMachPortDelegate` (protocol, iOS 2.0)
- `NSProtocolChecker` (class, no iOS version listed)
- `PortDelegate` (protocol, iOS 2.0)
- `PortMessage` (class, no iOS version listed)

### Byte Order Utilities

<https://developer.apple.com/documentation/foundation/byte-order-utilities>

The entries of this section have since moved to `Foundation/ByteOrder`.

- `NSConvertHostDoubleToSwapped(_:)` (function, iOS 2.0)
- `NSConvertHostFloatToSwapped(_:)` (function, iOS 2.0)
- `NSConvertSwappedDoubleToHost(_:)` (function, iOS 2.0)
- `NSConvertSwappedFloatToHost(_:)` (function, iOS 2.0)
- `NSHostByteOrder()` (function, iOS 2.0)
- `NSSwapBigDoubleToHost(_:)` (function, iOS 2.0)
- `NSSwapBigFloatToHost(_:)` (function, iOS 2.0)
- `NSSwapBigIntToHost(_:)` (function, iOS 2.0)
- `NSSwapBigLongLongToHost(_:)` (function, iOS 2.0)
- `NSSwapBigLongToHost(_:)` (function, iOS 2.0)
- `NSSwapBigShortToHost(_:)` (function, iOS 2.0)
- `NSSwapDouble(_:)` (function, iOS 2.0)
- `NSSwapFloat(_:)` (function, iOS 2.0)
- `NSSwapHostDoubleToBig(_:)` (function, iOS 2.0)
- `NSSwapHostDoubleToLittle(_:)` (function, iOS 2.0)
- `NSSwapHostFloatToBig(_:)` (function, iOS 2.0)
- `NSSwapHostFloatToLittle(_:)` (function, iOS 2.0)
- `NSSwapHostIntToBig(_:)` (function, iOS 2.0)
- `NSSwapHostIntToLittle(_:)` (function, iOS 2.0)
- `NSSwapHostLongLongToBig(_:)` (function, iOS 2.0)
- `NSSwapHostLongLongToLittle(_:)` (function, iOS 2.0)
- `NSSwapHostLongToBig(_:)` (function, iOS 2.0)
- `NSSwapHostLongToLittle(_:)` (function, iOS 2.0)
- `NSSwapHostShortToBig(_:)` (function, iOS 2.0)
- `NSSwapHostShortToLittle(_:)` (function, iOS 2.0)
- `NSSwapInt(_:)` (function, iOS 2.0)
- `NSSwapLittleDoubleToHost(_:)` (function, iOS 2.0)
- `NSSwapLittleFloatToHost(_:)` (function, iOS 2.0)
- `NSSwapLittleIntToHost(_:)` (function, iOS 2.0)
- `NSSwapLittleLongLongToHost(_:)` (function, iOS 2.0)
- `NSSwapLittleLongToHost(_:)` (function, iOS 2.0)
- `NSSwapLittleShortToHost(_:)` (function, iOS 2.0)
- `NSSwapLong(_:)` (function, iOS 2.0)
- `NSSwapLongLong(_:)` (function, iOS 2.0)
- `NSSwappedDouble` (struct, iOS 2.0)
- `NSSwappedFloat` (struct, iOS 2.0)
- `NSSwapShort(_:)` (function, iOS 2.0)

## Probes

One compile probe per original index entry with an iOS version, at the path that the entry's `compileProbe`
gives: `Foundation/TypeIndex/compile_<name>`. In `<name>`, every run of characters other than
letters and digits becomes `_`, with none at the ends. Examples:
`compile_NSLocalizedString_tableName_bundle_value_comment`, `compile_Decimal_FormatStyle`.

- Each probe imports Foundation and nothing else, uses the name as the entry spells it, and prints
  one fixed line. A type is written as a type, in a position that does not create or call
  anything. A protocol is written as a generic constraint. A function is written as a reference
  to the function, or as a call whose arguments its page documents as valid. A call that
  allocates, deallocates or swaps memory must use arguments that the page allows.
- A probe that writes a deprecated name must still build. A deprecation warning is not a failure.

## Unspecified: confirm with a probe

- U1. Whether each name with an iOS version resolves in an iOS app that imports Foundation and
  no other module. Possible answers: the probe builds and prints its line; the compiler reports
  the name as not in scope; the name resolves only with another import. The public goldens for
  `compile_Published`, `compile_ObservableObject` and `compile_CFBridgingRetain` each record
  `compiled` = true, confirming those uses resolve with just the Foundation import. The oracle
  records no compiler diagnostic, so the cause of an unsuccessful build stays unsettled.
- U2. For the seven names that are deprecated on iOS (among them `NSArchiver`, `NSUnarchiver`,
  `NSRealMemoryAvailable()` and `NSLinguisticTagger`), whether writing the name is a warning or
  an error in the oracle's Swift language mode. A successful build shows the name is accepted
  in that use. The oracle records no compiler diagnostic, so whether the compiler emitted a
  warning remains unsettled.
- U3. Whether the declaration that a page shows is the one the compiler accepts for the probe's
  use. Examples: the generic parameters of `Decimal.ParseStrategy`, and the tuple arity of
  `uuid_t` and `uuid_string_t`. The probe's build answers this for the use that it writes and
  for nothing more.
- U4. For entries whose page gives a deprecation version above the oracle's iOS version
  (`NSLinguisticTagger`, `NetService`, `NetServiceBrowser` at 27.3, `NSBundleResourceRequest`
  at 27.0), whether the oracle's compiler gives any deprecation diagnostic. The oracle records no
  diagnostic, so this stays unsettled; a build that succeeds says nothing about it.

## Not probed

- Six names have no compile probe that builds the name: `NSArchiver`, `NSUnarchiver` and
  `NSRealMemoryAvailable()` (their probes that write the name did not build in the oracle's SDK; the cause is not recorded), and `ProgressManager`,
  `ProgressReporter` and `Subprogress` (iOS 27.0 introductions, above the oracle's SDK version). Their
  `compileProbe` in `api-docs` is null. U1 and U3 stay unsettled for these six, and U2 stays
  unsettled for the three obsolete names. Each has a public probe of the
  same file name that records something else, and the goldens are recorded:
  `compile_NSArchiver` and `compile_NSUnarchiver` (`NSClassFromString`, key `present`) record
  true: both classes exist at runtime. `compile_NSRealMemoryAvailable` (`dlsym`, key
  `symbolPresent`) records true: the symbol resolves. `compile_ProgressManager`,
  `compile_ProgressReporter` and `compile_Subprogress` observe the Foundation `Progress` class
  instead (weighted child fraction, partial fraction, indeterminate state), not the three names;
  `compile_ProgressReporter_previous` records the fraction of a finished `Progress`. Their goldens
  were written by the oracle.

The six names stay without a compile probe (`compileProbe: null`). For the three iOS 27
names, the documented declarations in the inventory are `@dynamicMemberLookup final class
ProgressManager`, `@dynamicMemberLookup final class ProgressReporter`, and `struct Subprogress`.
The reference pages are <https://developer.apple.com/documentation/foundation/progressmanager>,
<https://developer.apple.com/documentation/foundation/progressreporter>, and
<https://developer.apple.com/documentation/foundation/subprogress>. The original public compile
sources in commit `7cac2a1999` wrote the two class metatypes as `AnyObject.Type` and the struct
metatype as `Any.Type`. Those uses did not build against the oracle SDK. `oracle/ORACLE_ENV.json`
pins Xcode 26.3, Swift 6.2.4, and iOS 26.2. These declarations require a released SDK with iOS
27 support before an oracle can actually compile those uses, with an appropriate availability
guard for the runtime. A runtime availability guard alone cannot resolve a declaration absent
from the SDK. A source that conditionally excludes the type reference on the pinned compiler
would provide no compile observation of the declaration.

To close the compile coverage gap, a supporting released SDK and oracle runtime must first
be pinned. Add independent compile probes using `ProgressManager.self` and
`ProgressReporter.self` as `AnyObject.Type` and `Subprogress.self` as `Any.Type`, following
the existing `UndoManager` and `SortOrder` metatype probe forms. Each must record `compiled`
only after the actual metatype reference has compiled. Retain the four existing Progress
behavior probes and their observations. Associate the three inventory entries with the new
compile probes once their oracle builds succeed. With the current pin, adding the proposed
references would repeat the original build failures, so this review leaves the probes and
inventory references as they stand.

`tools/api-docs-check --check` therefore reports three missing compile-probe references.
Its current-entry predicate in `tools/api-coverage` accepts every nondeprecated entry with a
non-null iOS availability, including 27.0. The documented availability and null references
remain accurate. Pointing the entries at the older `Progress` behavior sources would claim
compile coverage that their goldens do not establish. The landing requires either an oracle SDK
that can build the actual declarations or a planner-owned decision on future-SDK inventory
coverage in the check; a repair of TypeIndex's probe sources cannot establish these declarations
with the pinned SDK.

For the three obsolete names, the original public compile sources in commit `7cac2a1999`
tried `NSArchiver.self` and `NSUnarchiver.self`
as `AnyObject.Type`, and inferred a function reference with `let ref = NSRealMemoryAvailable`.
The documented declaration forms in the inventory are `class NSArchiver`, `class NSUnarchiver`
and `func NSRealMemoryAvailable() -> Int`, respectively. Their reference pages are
<https://developer.apple.com/documentation/foundation/nsarchiver>,
<https://developer.apple.com/documentation/foundation/nsunarchiver> and
<https://developer.apple.com/documentation/foundation/nsrealmemoryavailable()>.
The recorded oracle outcome was failure to build these original sources. Neither the committed
result nor the repair commit `5910648097` preserves the compiler's diagnostic text. No alternative
Swift declaration form accepted by that compiler is established. Runtime lookup of the documented
names establishes only runtime presence. Replacing those golden-bearing probes with another
unverified compile attempt would lose that observation; a fresh compiler diagnostic would require
an oracle request of the original compile uses. The existing sources and their goldens remain.

## Progress behavior sampled by this area

The four historical behavior probes named for the iOS 27 types exercise the already indexed
`Progress` class. These seven documented members are entered in `api-docs` under `Foundation/Progress`;
the class's full member inventory and remaining behavior belong to `Foundation/Progress`.
Apple's member references, read 2026-12-18, give the following declarations and rules:

- `init(totalUnitCount:)` accepts an `Int64` count and creates a progress object
  (<https://developer.apple.com/documentation/foundation/progress/init(totalunitcount:)>).
- `totalUnitCount` and `completedUnitCount` are mutable `Int64` quantities for planned and
  finished work (<https://developer.apple.com/documentation/foundation/progress/totalunitcount>,
  <https://developer.apple.com/documentation/foundation/progress/completedunitcount>).
- `fractionCompleted` is a read-only `Double` describing completion including subordinate work
  (<https://developer.apple.com/documentation/foundation/progress/fractioncompleted>).
- `isIndeterminate` is a read-only Boolean indicating whether progress cannot be quantified
  (<https://developer.apple.com/documentation/foundation/progress/isindeterminate>).
- `becomeCurrent(withPendingUnitCount:)` associates a pending portion of the parent's work with
  the next child on the current thread. `resignCurrent()` restores the previous current object
  (<https://developer.apple.com/documentation/foundation/progress/becomecurrent(withpendingunitcount:)>,
  <https://developer.apple.com/documentation/foundation/progress/resigncurrent()>).

Oracle observations from the existing public goldens:

- `compile_ProgressReporter`: total 8, completed 2 gives fraction 0.25.
- `compile_ProgressReporter_previous`: total 3, completed 3 gives fraction 1.0.
- `compile_Subprogress`: total -1 gives `isIndeterminate` true.
- `compile_ProgressManager`: a parent of total 10 assigns 4 pending units to a child of total 2;
  completion of both child units gives parent fraction 0.4. The current progress is restored
  immediately after construction of the child.

Additional public oracle observations:

- `compile_Progress_init_totalUnitCount`: a total of 12 is stored, with completed count 0.
- `compile_Progress_unitCounts`: changing total 12 to 6 after completing 3 preserves the
  completed count and gives fraction 0.5.
- `compile_Progress_weightedPartial`: with parent total 20 and 8 pending units assigned
  to a child of total 4, completing 1 child unit gives parent fraction 0.1.
- `compile_Progress_isIndeterminate`: total 5 gives false.

For the positive totals and nonnegative completed counts observed so far, the fraction is
consistent with division of completed work by the total, including child work weighted by its
pending units. The member references describe thread-local current progress and the next child.

### Count and current-scope behavior

The following public oracle goldens record the total and completed counts, fraction, and
indeterminate flag. In all the count-only probes the total and completed count are retained.

- `compile_Progress_zeroTotalZeroCompleted`: total 0, completed 0, fraction 0, indeterminate true.
- `compile_Progress_zeroTotalPositiveCompleted`: total 0, completed 2, fraction 1, indeterminate false.
- `compile_Progress_zeroTotalNegativeCompleted`: total 0, completed -2, fraction 0, indeterminate true.
- `compile_Progress_negativeTotalZeroCompleted`, `compile_Progress_negativeTotalPositiveCompleted`,
  and `compile_Progress_negativeTotalNegativeCompleted`: total -1, completed 0, 2, and -2,
  respectively. In each case fraction 0 and indeterminate true.
- `compile_Progress_negativeCompleted`: total 10, completed -2, fraction 0, indeterminate true.
- `compile_Progress_completedAboveTotal`: total 10, completed 14, fraction 1.4, indeterminate false.
- `compile_Progress_currentScopeWithoutChild`: parent total 10, completed 1, pending 4, no child.
  Resigning yields completed 5, fraction 0.5, indeterminate false.
- `compile_Progress_completedChildCounts`: parent total 10, completed 1, pending 4, child total 2.
  Completing the child yields parent completed 5, fraction 0.5, and child completed 2,
  fraction 1. Both remain determinate.
- `compile_Progress_twoChildrenOneScope`: parent total 10, pending 4, children with totals 2 and 5.
  The parent has completed 4 and fraction 0.4 after the first finishes and after the second
  finishes. Both children finish with fraction 1 and all objects are determinate.
- `compile_Progress_nestedCurrentScopes`: outer total 20, pending 8, inner total 10, pending 3.
  Creating an inner child of total 2, resigning the inner scope, then creating an outer child
  of total 4 and resigning the outer scope gives final outer completed 8 and fraction 0.4,
  inner completed 3 and fraction 0.3, and both children completed with fraction 1. All are determinate.

The count-only observations agree with Apple's official OSS
[ProgressFraction.swift](https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/Foundation/ProgressFraction.swift):
negative totals or completed counts, and two zero counts, are indeterminate. An indeterminate
fraction is zero; zero total with a positive completed count has fraction one. Positive totals
and nonnegative completed counts yield the ratio, including ratios greater than one.
Apple's official OSS [Progress.swift](https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/Foundation/Progress.swift)
(`resignCurrent`, `_updateChild`) credits unconsumed pending units when a scope ends and transfers
finished children's pending units to the parent's completed count, removing the child relation.
The corresponding public goldens above establish the credit and the one-child-per-scope rule.
The simulator differs from the cited OSS on subsequent child mutation:
`compile_Progress_completedChildMutation` starts with parent total 10, completed 1, pending 4,
and child total 4. Completing the child gives parent completed 5 and fraction 0.5. Reducing
the child's completed count to 2 leaves parent completed 5 but reduces its fraction to 0.3.
Increasing the child's total to 8 leaves parent completed 5 but reduces its fraction to 0.2.
The completed count retains the credited units, while the fraction continues to reflect the
child's current weighted fraction. The owning Progress implementation retains the child's
parent link and updates the parent's partial fraction to account for credited work.
`compile_Progress_childFinishesTwice` starts with parent total 10, completed 1, pending 4,
and child total 4. On the first completion the parent's completed count is 5 and fraction 0.5.
Reducing the child's completed count to 2 leaves parent completed 5 and fraction 0.3.
Completing all four child units again increases the parent's completed count to 9 but restores
its fraction only to 0.5. Thus a renewed transition to completion credits the assigned
units again, and the fraction reflects the child's current weighted work regardless of how
many times its units have been credited. The owning Progress implementation keeps completed
counts and weighted partial fractions separately.

`compile_Progress_finishedChildSameCount` establishes that assigning the same completed
count twice to an already finished child leaves the parent unchanged. With parent total 10,
completed 1, pending 4, and child total 4, both assignments of child completed count 4
produce parent completed count 5 and fraction 0.5. This establishes no extra credit for an
unchanged fraction. It does not distinguish a credit on every changed finished fraction from
credit requiring an incomplete-to-complete transition.

### Parent-child interactions

The new public oracle observations settle the remaining sampled parent-child interactions.

- `compile_Progress_finishedChildCountIncreases`: with parent total 10, completed 5 and
  fraction 0.5 after the first completion, changing child completed 4 to 5 at total 4
  gives child fraction 1.25 and parent completed 9, fraction 0.5.
- `compile_Progress_finishedChildTotalDecreases`: reducing the finished child's total
  from 4 to 3 gives child fraction 1.333333 and parent completed 9, fraction 0.5.
  Both parents and children remain determinate. With `compile_Progress_finishedChildSameCount`,
  these observations support credit on a changed finished fraction. The child's own fraction
  may exceed one, but its weighted contribution to its parent is capped at one.
- `compile_Progress_grandchildFinishesTwice`: at first grandchild completion, middle
  completed 4, fraction 1 and outer parent completed 5, fraction 0.5. Reducing grandchild
  completed 4 to 2 leaves the middle and parent completed counts unchanged and reduces their
  fractions to 0.5 and 0.3. Completing the grandchild again gives middle completed 8,
  fraction 1 and parent completed 9, fraction 0.5. The grandchild and both ancestors remain
  determinate throughout. Credit and fraction changes propagate through the ancestry.
- `compile_Progress_parentCompletedCountAfterCredit`: assigning parent completed count 2
  after initial child credit gives fraction 0.2. Reducing the child's completed count to 2
  leaves parent completed 2 with fraction 0 and determinate state.
- `compile_Progress_parentTotalCountAfterCredit`: assigning parent total 20 leaves completed
  5 and fraction 0.25; reducing the child's completed count to 2 gives fraction 0.15 with
  completed 5. The parent and child remain determinate in both of these assignment probes.
- `compile_Progress_parentCompletedCountWhilePartial`: assigning parent completed 2 with
  a half-completed child gives fraction 0.4, then completing the child gives completed 6
  and fraction 0.6. `compile_Progress_parentTotalCountWhilePartial`: assigning parent's total
  20 gives completed 1 and fraction 0.15, then finishing the child gives completed 5 and
  fraction 0.25. Both assignments retain the existing child accounting and determinate state.
- `compile_Progress_negativeParentPartialChild`: parent total 10 and completed -2 is
  indeterminate with fraction 0 despite the child's fraction 0.5.
  `compile_Progress_zeroTotalParentPartialChild`: parent total 0 and completed 0 likewise
  remains indeterminate with fraction 0. `compile_Progress_zeroTotalPositiveParentPartialChild`:
  parent total 0 and completed 1 remains determinate with fraction 1. These three child
  objects are determinate at total 4 and completed 2.
- `compile_Progress_childBecomesIndeterminate`: reducing child completed count 2 to -1
  at total 4 changes its fraction from 0.5 to 0 and makes it indeterminate. The parent
  keeps completed 1 and determinate state, with fraction changing from 0.3 to 0.1.
- `compile_Progress_zeroPendingWithChild` and `compile_Progress_zeroPendingWithoutChild`:
  parent total 10 and completed 1 retains completed 1 and fraction 0.1, whether the child
  is partially or fully complete or the scope ends without a child.
- `compile_Progress_negativePendingWithChild`: with pending -4, partially completing the
  child yields parent completed 1, fraction 0, determinate; finishing the child yields
  completed -3, fraction 0, indeterminate. The child remains determinate and finishes at
  fraction 1. `compile_Progress_negativePendingWithoutChild`: resigning the empty scope
  credits -4, yielding parent completed -3, fraction 0, indeterminate.

The observations support keeping prior credits separate from the weighted child sum, capping
child fractions at one and clamping a negative aggregate fraction to zero without changing the
count-based indeterminate flag. The count properties remain independent of the fraction and
child associations. Changed finished fractions credit assigned units even when the previous
fraction was also finished, in agreement with the finished-fraction rule of Apple's official
OSS `Progress.swift` (`_updateFractionCompleted`, `_updateChild`).

Not probed: addition overflowing the Int64 count domain and the precision of weighted fraction
comparisons immediately below one at the Int64 limits remain for the full Progress area.
All observed current scopes are balanced. Calling `becomeCurrent(withPendingUnitCount:)`
when its receiver is already the thread's current progress is a precondition failure, following
Apple's official OSS [Progress.swift](https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/Foundation/Progress.swift)
(`becomeCurrent`). The simulator has no public golden for this misuse or for unmatched or
wrong-receiver `resignCurrent()`; the implementation traps in each case. Cancellation and
other members belong to the full Progress area.

The original name-lookup probes establish only the presence of
the three obsolete runtime entries; the target exports their runtime names with trapping unimplemented entry points. The
archiver declarations are local to Objective-C implementation source and the function is
unavailable to Swift while the supported Swift forms remain unresolved.

## Printed type names

Domain: `String(describing: T.self)` for a type `T` of Foundation. Rules the goldens show (oracle
observation): a class bridged to an Objective-C class prints its Objective-C name (`Bundle` prints
`NSBundle`, `Progress` prints `NSProgress`, `FileManager` prints `NSFileManager`); `Decimal`, the
imported C structure `NSDecimal` renamed in Swift, prints its C name (`NSDecimal`), while
`Locale`, `IndexPath`, `DateInterval` and `AttributedString` print their Swift names; a nested
type prints without its parent (`Decimal.FormatStyle`); the non-generic Swift-only types
listed below print their Swift names.
Swift-only enumerations and imported enumerations with unchanged names print those names. The
public `compile_ComparisonResult_name` golden records `NSComparisonResult` for the imported
enumeration `ComparisonResult`. Other renamed imported enumerations are outside that observation.

The public goldens record these generic forms:

- `compile_Predicate_name` records `Predicate<Pack{Int}>` for `Predicate<Int>`, displaying
  the parameter pack as `Pack{Int}`.
- `compile_SortDescriptor_name` and `compile_KeyPathComparator_name` record
  `SortDescriptor<Int>` and `KeyPathComparator<String>`, respectively, displaying their
  generic arguments.
- `compile_NSCache_name` records `NSCache` for the Objective-C class
  `NSCache<NSString, NSString>`, omitting its generic arguments.

Public probes (`compile_<Name>_name`, key `name`), by category: bridged classes `Bundle`,
`FileManager`, `Progress`, `ByteCountFormatter`, `DateComponentsFormatter`; classes whose Swift
name has the NS prefix `NSExpression`, `NSOrderedSet`; bridged structures `Locale`, `IndexPath`,
`DateInterval`, `Decimal`, `AttributedString`; `Dimension` subclass `UnitLength`; imported NS
enumerations `NSGrammaticalCase`, `NSKeyValueSetMutationKind`; renamed imported enumeration
`ComparisonResult`; an imported typed-string
structure `NSKeyValueChangeKey`; Swift-only enumerations `SortOrder`, `InflectionConcept`; a
Swift-only structure `FormatStyleCapitalizationContext`; Swift-only error structure `CocoaError`; nested types
`Decimal.FormatStyle` and `Date.FormatStyle`. A second batch widens the families the first left thin
(each name below has a public probe `compile_<Name>_name`): stream, URL-loading, regular-expression,
predicate, cache, text, process and defaults classes `OutputStream`, `URLSession`, `URLCache`,
`HTTPCookieStorage`, `NSURLConnection`, `NSRegularExpression`, `NSDataDetector`,
`NSCompoundPredicate`, `NSCache`, `Scanner`, `UndoManager`, `ProcessInfo`, `UserDefaults`, `Pipe`,
`FileWrapper`, `NSFileCoordinator`, `NSItemProvider`; `Dimension` subclasses `UnitAngle`,
`UnitSpeed`, `UnitEnergy`; structures and generics `URLRequest`, `PersonNameComponents`,
`TimeZone`, `UUID`, `Morphology`, `Predicate<Int>`, `SortDescriptor<Int>`,
`KeyPathComparator<String>`; Swift-only decoder `PropertyListDecoder`. Their goldens are written by the oracle. The claim is
limited to the recorded names;
the rest of the domain is not recorded, and the memo states no rule for it beyond what these show.

## Probe files

- Public: 355 files `conformance/probes/Foundation/TypeIndex/compile_<name>.swift`. Most record
  `compiled` = true, one per entry with an iOS version; 52 record a printed type name, 3 record
  runtime presence, 38 record Progress behavior. The current count includes three redundant declaration
  probes for the stream classes indexed in Foundation/PropertyList.
- Holdout: files under the protected holdout path.

<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/TypeIndex

Spec memo of the type index of Foundation (ADR-0131, Decision 1). This is a baseline area, so
nothing goes under `Sources/`. It gives `api-docs/Foundation.json` one entry for each
class, structure, enumeration, protocol, type alias and global function that the Foundation topic
pages list and that `api-docs` did not hold before this item. With those entries, any Foundation
name an app writes can be attributed to an entry. Members are not transcribed: each entry of a
class, structure, enumeration or protocol carries `"membersTranscribed": false`. The later item
that implements a name moves its entry to its own area and transcribes the members there.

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
- [S] The reference page of each of the 333 names below. Its URL is the entry's `url` in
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
- Out, already in `api-docs`: 79 listed names had an entry, by URL or by name, before this item
  (for example `Data`, `URL`, `NSString`, `CharacterSet`, `Timer`, `NSError`). They keep their
  area.
- Out, other kinds: global variables and constants (190 listed `var` and `let` names) and the
  three macros `#bundle`, `#Expression` and `#Predicate`. ADR-0131 counts none of them as a
  first name of a row. An item that needs one of them writes its entry.
- Out, not on a topic page: a type that is listed only on another symbol's page (for example
  `URLProtocol`, `URLResourceValues`, `AttributeContainer`, `NSAttributedString.Key`) is not
  in this index. ADR-0131 already queues `Foundation/URLProtocol` as an area of its own. Any
  other such name gets its entry from the item that implements it.

Counts: 333 entries (166 classes, 51 structures, 16 enumerations, 42 protocols, 8 type aliases,
50 functions). 268 name an iOS version, and 7 of those are deprecated. 65 name no iOS version
(macOS-only names such as `NSAppleScript`, `Host`, `NSUserNotification`, `NSPoint`), and those
have `compileProbe: null`.

## Probes

One compile probe per entry with an iOS version, at the path that the entry's `compileProbe`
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
  `ProgressReporter` and `Subprogress` (iOS 27.0 names, above the oracle's iOS version, U4). Their
  `compileProbe` in `api-docs` is null. The oracle records no compiler diagnostic in a golden, so
  U1, U2 and U4 stay unsettled for these six. Each has a public probe of the
  same file name that records something else, and the goldens are recorded:
  `compile_NSArchiver` and `compile_NSUnarchiver` (`NSClassFromString`, key `present`) record
  true: both classes exist at runtime. `compile_NSRealMemoryAvailable` (`dlsym`, key
  `symbolPresent`) records true: the symbol resolves. `compile_ProgressManager`,
  `compile_ProgressReporter` and `compile_Subprogress` (`#available(iOS 27.0, macOS 27.0, *)`, key
  `introducedVersionReached`) record false: the oracle's runtime is below 27.0. They observe the
  runtime version, not Foundation behavior of these names, and change when the oracle's runtime
  moves. `compile_ProgressReporter_previous` (key `previousMajorReached`, `#available(iOS 26.0,
  macOS 26.0, *)`) records true.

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
limited to the recorded names (each category the holdout samples has public entries: imported typed-string structure, Swift-only enumeration, and the others above);
the rest of the domain is not recorded, and the memo states no rule for it beyond what these show.

## Probe files

- Public: 321 files `conformance/probes/Foundation/TypeIndex/compile_<name>.swift`. Most record
  `compiled` = true, one per entry with an iOS version; 52 record a printed type name, 7 record
  runtime presence or version reached.
- Holdout: files under the protected holdout path.

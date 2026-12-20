<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/String

Spec memo for the members Foundation adds to `String` and `StringProtocol` (PROMPT.md §7.6
step 2). Every statement is an own-words summary of the cited page; nothing is quoted.
"Unspecified" marks what the pages do not say; each such item names the public probes that ask
the oracle. Probe names are relative to `conformance/probes/Foundation/String/`.

## Sources

Fetched 2026-11-24 from developer.apple.com, one page at a time. `SP/` stands for
`https://developer.apple.com/documentation/swift/stringprotocol/`, `S/` for
`https://developer.apple.com/documentation/swift/string/`, and `NS/` for
`https://developer.apple.com/documentation/foundation/nsstring/`. The Swift pages give the
declarations and availability and mostly one sentence; the behavior is described on the page of
the `NSString` method each member forwards to, which is cited beside it.

| Tag | Swift page | `NSString` page |
|---|---|---|
| [cap] | SP/capitalized | NS/capitalized |
| [compSet] | SP/components(separatedby:)-4j26n | NS/components(separatedby:)-27x9g |
| [compStr] | SP/components(separatedby:)-8gl9t | NS/components(separatedby:)-238fy |
| [trim] | SP/trimmingcharacters(in:) | NS/trimmingcharacters(in:) |
| [replOcc] | SP/replacingoccurrences(of:with:options:range:) | NS/replacingoccurrences(of:with:options:range:) |
| [replChars] | SP/replacingcharacters(in:with:) | NS/replacingcharacters(in:with:) |
| [range] | SP/range(of:options:range:locale:) | NS/range(of:options:range:locale:) |
| [rangeChar] | SP/rangeofcharacter(from:options:range:) | NS/rangeofcharacter(from:options:range:) |
| [pad] | SP/padding(tolength:withpad:startingat:) | NS/padding(tolength:withpad:startingat:) |
| [addPct] | SP/addingpercentencoding(withallowedcharacters:) | NS/addingpercentencoding(withallowedcharacters:) |
| [remPct] | SP/removingpercentencoding | NS/removingpercentencoding |
| [data] | SP/data(using:allowlossyconversion:) | NS/data(using:allowlossyconversion:) |
| [ciCmp] | SP/caseinsensitivecompare(_:) | NS/caseinsensitivecompare(_:) |
| [cmp] | SP/compare(_:options:range:locale:) | NS/compare(_:options:range:locale:) |
| [prefix] | SP/commonprefix(with:options:) | NS/commonprefix(with:options:) |
| [fold] | SP/folding(options:locale:) | NS/folding(options:locale:) |
| [len] | SP/lengthofbytes(using:) | NS/lengthofbytes(using:) |
| [maxLen] | SP/maximumlengthofbytes(using:) | NS/maximumlengthofbytes(using:) |
| [canConv] | SP/canbeconverted(to:) | NS/canbeconverted(to:) |
| [append] | SP/appending(_:) | NS/appending(_:) |
| [lines] | SP/enumeratelines(invoking:) | NS/enumeratelines(_:) |
| [lineRange] | SP/linerange(for:) | NS/linerange(for:) |
| [paraRange] | SP/paragraphrange(for:) | NS/paragraphrange(for:) |
| [nfd] | SP/decomposedstringwithcanonicalmapping | NS/decomposedstringwithcanonicalmapping |
| [nfc] | SP/precomposedstringwithcanonicalmapping | |
| [nfkd] | SP/decomposedstringwithcompatibilitymapping | |
| [nfkc] | SP/precomposedstringwithcompatibilitymapping | NS/precomposedstringwithcompatibilitymapping |
| [enumSub] | SP/enumeratesubstrings(in:options:_:) | NS/enumeratesubstrings(in:options:using:) |
| [transform] | SP/applyingtransform(_:reverse:) | NS/applyingtransform(_:reverse:) |
| [initData] | S/init(data:encoding:) | NS/init(data:encoding:) |
| [initBytes] | S/init(bytes:encoding:) | |
| [fmt] | S/init(format:_:) | NS/init(format:_:) |
| [fmtArgs] | S/init(format:arguments:) | |
| [fmtLoc] | S/init(format:locale:_:) | |
| [fmtLocArgs] | S/init(format:locale:arguments:) | |

| Tag | Other pages |
|---|---|
| [SP] | https://developer.apple.com/documentation/swift/stringprotocol |
| [S] | https://developer.apple.com/documentation/swift/string |
| [NSString] | https://developer.apple.com/documentation/foundation/nsstring |
| [CmpOpt] | S/compareoptions, NS/compareoptions and its constants `caseinsensitive`, `literal`, `backwards`, `anchored`, `numeric`, `diacriticinsensitive`, `widthinsensitive`, `forcedordering`, `regularexpression` (each at NS/compareoptions/<name>) |
| [EnumOpt] | S/enumerationoptions, NS/enumerationoptions and its constants `bylines`, `byparagraphs`, `bycomposedcharactersequences`, `bywords`, `bysentences`, `reverse`, `substringnotrequired`, `localized` (each at NS/enumerationoptions/<name>) |
| [Enc] | S/encoding |
| [ST] | https://developer.apple.com/documentation/foundation/stringtransform and its constants `stripdiacritics`, `stripcombiningmarks`, `fullwidthtohalfwidth`, `toxmlhex`, `tounicodename`, `hiraganatokatakana`, `tolatin` (each at .../stringtransform/<name>) |
| [lineStart] | NS/getlinestart(_:end:contentsend:for:) |
| [fmtSpec] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Strings/Articles/formatSpecifiers.html |

## Scope

In this area: 29 members of `StringProtocol` and 6 initializers of `String`, all of which exist
only with `import Foundation`, and six types the probes need as inputs. They are the 41 entries
of `api-docs/Foundation.json` with `"area": "Foundation/String"`. The documentation files the
members under the Swift module's `String` and `StringProtocol` pages [SP], [S]; they are listed
in `api-docs/Foundation.json` because the module that declares them is Foundation.

- Members: `capitalized`, the two `components(separatedBy:)`, `trimmingCharacters(in:)`,
  `replacingOccurrences(of:with:options:range:)`, `replacingCharacters(in:with:)`,
  `range(of:options:range:locale:)`, `rangeOfCharacter(from:options:range:)`,
  `padding(toLength:withPad:startingAt:)`, `addingPercentEncoding(withAllowedCharacters:)`,
  `removingPercentEncoding`, `data(using:allowLossyConversion:)`, `caseInsensitiveCompare(_:)`,
  `compare(_:options:range:locale:)`, `commonPrefix(with:options:)`, `folding(options:locale:)`,
  `lengthOfBytes(using:)`, `maximumLengthOfBytes(using:)`, `canBeConverted(to:)`,
  `appending(_:)`, `enumerateLines(invoking:)`, `lineRange(for:)`, `paragraphRange(for:)`, the
  four normalization properties, `enumerateSubstrings(in:options:_:)`, and
  `applyingTransform(_:reverse:)`.
- Initializers: `init(data:encoding:)`, `init(bytes:encoding:)`, `init(format:_:)`,
  `init(format:arguments:)`, `init(format:locale:_:)`, `init(format:locale:arguments:)`.
- Types, by type only (`membersTranscribed: false` for the structs): the typealiases
  `String.CompareOptions` and `String.EnumerationOptions`, and the structs `String.Encoding`,
  `NSString.CompareOptions`, `NSString.EnumerationOptions`, `StringTransform`. The probes use
  their documented constants as inputs; their own members belong to their own areas.
- Added for the target (2026-12-08, 43 entries, no compile probe of their own; the behavior
  probes of the members above use each of them): the members of `NSString.EnumerationOptions`
  and `StringTransform` and the members of `CharacterSet` that the probes pass and the target's
  Foundation lacks ("Declarations" lists them). With them the area has 84 entries.
- Added later (2026-12-08 to 2026-12-12): the other eight `StringTransform` constants
  ("Declarations"), and `String.init(utf16CodeUnits:count:)`, which `Foundation/NSString`
  declares and specifies (A36 of that memo, page
  https://developer.apple.com/documentation/swift/string/init(utf16codeunits:count:)) and whose
  compile probe is that area's `compile_String_init_utf16CodeUnits_count`; api-docs files it
  under this area because it is an initializer of `String`. With them the area has 94 entries.
- Added 2026-12-13: `CharacterSet.punctuationCharacters` ("Declarations", and its page under
  "Classification under ADR-0155"), which the probes of Y6 pass. With it the area has 95
  entries.
- Changed 2026-12-14: the eleven `CharacterSet` entries this area added (the ten members of
  "Declarations" and `punctuationCharacters`) now carry the area `Foundation/CharacterSet`,
  which owns that type. This memo still describes how the string members use them. The ten
  remaining members of `NSString.EnumerationOptions` ("Declarations") were added, and
  `StringTransform` and `NSString.EnumerationOptions` are marked `membersTranscribed: true`.
  The area has 94 entries.
- Added 2026-12-14 by the item Foundation/LocalizedStrings: `String.localizedStringWithFormat(_:_:)`
  (https://developer.apple.com/documentation/swift/string/localizedstringwithformat(_:_:)), a type
  method of `String` in Foundation, so its entry carries this area. It is specified and probed
  in `docs/spec/Foundation/LocalizedStrings.md`, where it formats the plural texts of
  `.stringsdict` tables. [G:compile_localizedStringWithFormat] checks the signature.
  The area has 95 entries.

Not in this area, and absent from `api-docs` until their own areas add them:

- The three `contains(_:)` of [SP]. Which module's overload a call picks cannot be told from a
  probe, and two of the three have no description.
- The other localized members (`localizedCapitalized`, `localizedCompare(_:)`,
  `capitalized(with:)`, `lowercased(with:)`, and the like;
  `localizedStringWithFormat(_:_:)` and `localizedStandardContains(_:)` were added later, see above and below): they read the current locale, which a probe
  may not depend on (PROMPT.md §7.1).
- The file and URL members (`write(to:atomically:encoding:)`, `init(contentsOf:)`, ...), the
  path members of `NSString`, the C-string members (`cString(using:)`, `getCString`,
  `getBytes`, `init(cString:encoding:)`), `substring(from:)` and its siblings, the property-list
  members, linguistic tagging, and `completePath`.
- `CharacterSet`, `Data`, `Locale`, `ComparisonResult`, and `NSNumber` are inputs and outputs
  here and areas of their own; a difference in them shows up in these probes too.

## First app inventory follow-up: localized standard search

The [StringProtocol member reference](https://developer.apple.com/documentation/swift/stringprotocol/localizedstandardcontains(_:)) and the related [NSString member reference](https://developer.apple.com/documentation/foundation/nsstring/localizedstandardcontains(_:)), fetched 2026-12-19, specify the generic StringProtocol argument, a Bool result, and a search influenced by the current locale. The NSString reference specifies that letter case and diacritics are ignored in its standard search.

The new inventory entry uses the StringProtocol declaration and its documented availability. The compile probe checks the generic signature for String and Substring in both receiver and argument positions.

The oracle compile witness `compile_localizedStandardContains` succeeds for String and Substring. The value probes `localizedStandardContains_match`, `localizedStandardContains_case_match` and `localizedStandardContains_substring` record true. `localizedStandardContains_no_match`, `localizedStandardContains_empty_needle` and `localizedStandardContains_empty_receiver` record false. The implementation uses the existing range search with the documented case and diacritic insensitivity and current locale.

The first app follow-up probes use ASCII inputs that avoid locale-sensitive letters, accent distinctions, and language-specific collation rules. See also the accent equivalence observations under “Added for Foundation/Predicate” below.

Not probed: width differences and collation or accent equivalence in other locale configurations. The ASCII observations do not establish these results.

## Classification under ADR-0155

PROMPT.md §3 (the text row), ADR-0155 and ADR-0156 end exact match for general text behavior.
This section marks every rule of the memo as one of two kinds. Marking adds no observation. The
goldens and the probe names below stay as they were recorded.

- **[A] Apple-specific, sourced.** A documentation page states it or a target app's
  source depends on it. Each row gives the URL or the app's file and
  line, under `apps/<App>/src/` at the commit `apps/PINS.json` pins. Nashi's own code keeps
  these rules, or the vendored sources where they already give them.
- **[G] General text behavior.** Unicode properties, normalization, case mapping and folding,
  segmentation, collation, regular expressions, transliteration, legacy encodings and
  conversions, and a locale's number symbols. Nashi takes these from the toolchain's ICU and the
  Swift standard library, by way of the vendored swift-foundation and swift-corelibs-foundation
  where main already has them. No table recorded whole from the oracle goes into `Sources/`.
  When a golden of a [G] rule differs from what ICU or the standard library gives, the probe is
  named in `docs/known-gaps.md` under the area, with its member and the kind of difference,
  and stays failing, unskipped and unedited.

- **[K] Kept differences.** Nashi preserves the CharacterSet membership rules below from
  main. It also preserves main's canonical composition rule, which leaves a trailing
  conjoining consonant (U+11A8 to U+11C2) separate after a
  preformed syllable of leading consonant and vowel, such as U+AC00 (E16, public probe
  `precomposedCanonical_hangul_lv_trailing`). ICU's NFC ([nfc]) would combine the two into one
  syllable. Nashi keeps the recorded answer, so this rule is not a known gap.

Any rule this section does not mark [A] or [K] is [G], or else it follows the vendored Apple OSS that
main uses for the member.

Every app file and line cited below was read again on 2026-12-13 at the pinned commits; each
line calls the member its row names.

### Documented behavior

| Rule | Kind | Source |
|---|---|---|
| Availability, `StringProtocol` members on `String` and `Substring`, ranges as `Range<String.Index>` | A | [SP], [S] |
| What each option flag of [CmpOpt] means, which members accept it, and that `numeric` covers digit runs only | A | [CmpOpt]; `apps/nextcloud-ios/src/iOSClient/Utility/NCAppVersionManager.swift:52` (`numeric`) |
| Whether two characters are equal under `caseInsensitive`, `diacriticInsensitive` or `widthInsensitive` | G | case folding and ICU collation |
| `regularExpression` reads an ICU pattern and combines only with `caseInsensitive` and `anchored`; `$n` in a replacement template | A | [CmpOpt]; `apps/kickstarter-ios-oss/src/Library/Sources/Library/Library/Format.swift:317` |
| What a pattern matches | G | ICU regular expressions |
| `capitalized`: words split by spaces, tabs and line terminators; the result's length may change | A | [cap]; `apps/mastodon-ios/src/Mastodon/Extension/String.swift:12` |
| `capitalized`: the case mapping of each character | G | standard library or ICU case mapping |
| `components(separatedBy:)` with a string or a set: order, empty pieces, one piece without a separator | A | [compStr], [compSet]; `apps/damus/src/damus/Core/Nostr/RelayLog.swift:120`, `apps/damus/src/damus/Features/Onboarding/SuggestedUsersViewModel.swift:170` |
| `trimmingCharacters(in:)` from both ends; an all-trimmed receiver gives `""` | A | [trim]; `apps/damus/src/damus/Core/Nostr/Nostr.swift:74` |
| `replacingOccurrences`: every occurrence in the range, default options and range | A | [replOcc]; used by 15 of the 20 apps (`docs/api-usage.md`) |
| `replacingCharacters(in:with:)` | A | [replChars]; `apps/mastodon-ios/src/MastodonSDK/Sources/MastodonUI/Extension/Meta+Accessibility.swift:34` |
| `range(of:)`: the first occurrence or nil, an empty target never found, the result in the whole string's coordinates, `backwards` and `anchored` | A | [range]; `apps/NetNewsWire/src/Modules/RSCore/Sources/RSCore/String+RSCore.swift:232` |
| `range(of:)`: canonical-equivalence matching and the locale's equality (Turkish I) | G | normalization, case folding, ICU collation |
| `rangeOfCharacter(from:)`: the first character in the set, nil otherwise, `anchored`, `backwards`, no normalization | A | [rangeChar]; `apps/damus/src/damus/Features/Purple/Models/Video/PurpleVideoRoutes.swift:47` |
| `padding(toLength:withPad:startingAt:)` | A | [pad]; `apps/damus/src/damus/Core/Storage/StorageStatsViewHelper.swift:98` |
| `addingPercentEncoding`: UTF-8 escapes, non-ASCII members of the allowed set ignored, `%` escaped again | A | [addPct]; `apps/damus/src/damus/ContentView.swift:817` |
| `removingPercentEncoding`: UTF-8, nil for an invalid sequence | A | [remPct]; `apps/damus/src/damus/Core/Nostr/NostrLink.swift:90` |
| `data(using:)`: a byte order mark where one is needed, nil without lossy conversion when a character cannot be written | A | [data]; `apps/damus/src/damus/Core/NIPs/NIP44/NIP44.swift:100` |
| `data(using:)`: which bytes a legacy encoding writes, and what a lossy conversion substitutes | G | ICU converters |
| `caseInsensitiveCompare`, `compare`: the result's meaning, options and range | A | [ciCmp], [cmp]; `apps/damus/src/damus/Features/NIP05/Models/NIP05DomainEventsModel.swift:53` |
| `compare`: the order of two texts, with or without a locale | G | ICU collation, standard-library comparison |
| `commonPrefix(with:options:)`: made of the receiver's characters | A | [prefix] |
| `folding(options:locale:)`: which distinctions each option removes | A | [fold]; `apps/damus/src/damus/Features/Search/Models/SearchContentMatcher.swift:77` |
| `folding`: what each character folds to, Turkish I included | G | ICU case folding and transliteration |
| `lengthOfBytes`: no byte order mark, no terminator, 0 when the receiver cannot be converted; `canBeConverted` agrees with `data(using:)`; `maximumLengthOfBytes` is a constant-time upper bound | A | [len], [canConv], [maxLen]; `apps/firefox-ios/src/firefox-ios/Client/TabManagement/Tab.swift:368` |
| `appending(_:)` | A | [append] |
| Line terminators of `enumerateLines`, `lineRange` and `paragraphRange`, and the terminators that end a paragraph | A | [lineStart], [lines]; `apps/NetNewsWire/src/Modules/RSDatabase/Sources/RSDatabase/DatabaseQueue.swift:83` |
| The four normalization properties | G | ICU or standard-library normalization |
| `enumerateSubstrings`: the closure's arguments, the stop flag, how enclosing ranges cover the range, `reverse`, `substringNotRequired` | A | [enumSub], [EnumOpt]; `apps/pocket-casts-ios/src/podcasts/Bookmarks/BookmarkTranscriptSnippetExtractor.swift:221` |
| `enumerateSubstrings`: the boundaries of words, sentences and composed sequences | G | ICU segmentation, standard-library grapheme breaking; `apps/NetNewsWire/src/Modules/ArticlesDatabase/Sources/ArticlesDatabase/ArticlesTable.swift:781` uses `byWords` and needs no particular boundary |
| `applyingTransform`: nil when the transform cannot be applied; any identifier string makes a value | A | [transform], [ST]; `apps/pocket-casts-ios/src/Pocket Casts Watch App/Extensions/String+prefixSourceUnicode.swift:19` |
| `applyingTransform`: what each transform produces | G | ICU transliteration |
| `init(data:encoding:)`, `init(bytes:encoding:)`: nil for invalid bytes, no stop at a zero byte | A | [initData], [initBytes]; `apps/BookPlayer/src/Shared/Services/AudioMetadataService.swift:919` |
| Decoding of a legacy encoding (Mac OS Roman, ISO Latin, Windows code pages, Shift JIS, Japanese EUC) | G | swift-foundation and ICU converters; `apps/NetNewsWire/src/Modules/RSParser/Sources/RSParser/XML/XMLEncoding.swift:92` and `:95` choose Shift JIS and Japanese EUC by name and need no particular byte mapping |
| Format specifiers, length modifiers, `%@` and positional arguments | A | [fmt], [fmtSpec]; `apps/damus/src/damus/Models/VideoCache.swift:112` |
| A format with a locale writes numbers and `%@` of a number by the locale | A | [fmtLoc]; `apps/damus/src/damus/Core/Nostr/Mentions.swift:311`, `apps/damus/src/damus/Features/NIP05/Views/NIP05DomainTimelineHeaderView.swift:108` |
| The digits, grouping separator, grouping widths, decimal separator and exponent symbol of each locale | G | ICU locale data. No page lists them and no rule generates them, so their domain could only be recorded whole. Under ADR-0156 Nashi does not record it in `Sources/` |

`CharacterSet`'s predefined sets that the public probes name are defined by their pages in
Unicode terms (fetched 2026-12-13, one request a second). They are [A] as definitions, and the
membership of each scalar is [G]: it follows the Unicode general categories of the standard
library or ICU, at their Unicode version.

- `letters`: categories L* and M*
  (https://developer.apple.com/documentation/foundation/characterset/letters).
- `alphanumerics`: L*, M* and N*
  (https://developer.apple.com/documentation/foundation/characterset/alphanumerics).
- `decimalDigits`: Nd, the standard library's `.decimalNumber` category
  (https://developer.apple.com/documentation/foundation/characterset/decimaldigits).
  The public NSString probes `a19_decimalDigits_arabic_indic_5`,
  `a19_decimalDigits_roman_numeral_1` and `a19_decimalDigits_superscript_2` record
  membership for the Arabic-Indic digit and exclusion for the letter number and other number.
- `punctuationCharacters`: P*
  (https://developer.apple.com/documentation/foundation/characterset/punctuationcharacters).
- `whitespaces`: Zs and U+0009
  (https://developer.apple.com/documentation/foundation/characterset/whitespaces).
- `whitespacesAndNewlines`: Z*, U+000A to U+000D and U+0085
  (https://developer.apple.com/documentation/foundation/characterset/whitespacesandnewlines).
- `newlines`: U+000A to U+000D, U+0085, U+2028 and U+2029
  (https://developer.apple.com/documentation/foundation/characterset/newlines).
- The six URL sets: swift-foundation's masks ([A], E4 below; `apps/raivo-otp-ios-application/src/Raivo/Extensions/TokenExtension.swift:33`).

The Swift and NSString entry points share membership. Nashi preserves the membership
already used on main and recorded in [NSString.md](NSString.md), A19 and A38. Both
whitespace sets include U+200B, and `letters` uses the target's assigned letter and mark
categories with the recorded exclusion for U+105C0 to U+105F3
(`characterSet_letters_plane1`). `decimalDigits` uses the target's assigned Nd scalars.
The standard library's Tangut letter membership still differs from both the oracle's
`letters` and `alphanumerics` (Y5). That difference and the other category differences
for `alphanumerics` and `punctuationCharacters` remain general text gaps (Y5 and Y6).

### Unspecified, oracle answers and the target's notes

| Item | Kind | Source or reason |
|---|---|---|
| E1, Y1 enumeration options and Y2 transform constants | A | [EnumOpt], [ST] document the API. The vendored declarations supply the raw values. |
| E2 enclosing ranges, the pieces taken from the range alone, `reverse` and `stop` | A | [enumSub]; `apps/pocket-casts-ios/src/podcasts/Bookmarks/BookmarkTranscriptSnippetExtractor.swift:271` |
| E2 where a word or sentence ends, CR LF as two sequences, which punctuation a word encloses | G | ICU segmentation |
| E3 `range(of:)` with `regularExpression` ignores `backwards`; empty matches; anchored replacement; an invalid pattern leaves the string unchanged; X15 and X24 template and option combinations | A | swift-corelibs-foundation `NSString.swift` and `NSRegularExpression.swift` (the vendored implementation); `apps/kickstarter-ios-oss/src/Library/Sources/Library/Library/Format.swift:317` |
| E4, Y4 URL allowed sets, and the colon and bracket rules of the path and host sets | A | swift-foundation `URLEncoder.swift`, `URLParser.swift`; `apps/raivo-otp-ios-application/src/Raivo/Models/Password.swift:97`, `apps/dimeApp/src/app/dime/Models/SupportEmail.swift:26` |
| E5, E16, "E16 follow-up": compatibility and canonical composition of half-width kana, starter pairs, and conjoining jamo into a syllable | G | normalization |
| E16: a preformed LV syllable (U+AC00 and its kind) followed by trailing jamo stays as it is, and the trailing jamo are not composed into it | K | public probe `precomposedCanonical_hangul_lv_trailing` and main's behavior; differs from [nfc] |
| E6, E19, Y9, Y12, "Lossy `data(using:)` after a successful composition", "Conversion with a supplementary combining mark between two marks", "E6 and E19 follow-up": receiver dispatch, Latin precomposition and loss bytes | G | swift-foundation and ICU legacy converters |
| Single-byte encoding repertoire and canonical composition | G | ICU legacy converters and swift-foundation. The existing NSString Mac OS Roman table is tracked under `Foundation/NSStringTables` (ADR-0156 (3)). |
| E7, E18, X8 (now E18), "Bounds, mark runs and dotted I ordering": Turkic folding and search by language code, Swedish and German order | G | ICU case folding and collation |
| E8, X4, Y7, Y13, "Swiss French separators ...", "Format symbols of each locale identifier", "Locale spelling, explicit numbering and grouping widths": which symbols and widths each locale uses | G | ICU locale data. The separators table of the branch (`ThirdParty/swift-foundation/.../Locale_NumberSeparators.swift`) is removed under ADR-0156 |
| E8 that a locale is applied, and that the argument-array and variadic forms agree | A | [fmtLoc], [fmtLocArgs]; `apps/damus/src/damus/Core/Nostr/Mentions.swift:311` |
| E9 the output of each transform | G | ICU transliteration |
| E10, X5, X14, X16, X23, Y14: which engine compares or searches, grapheme-partial matches, emoji modifiers, fold resumption, expansions | G | standard-library comparison and ICU collation, by way of the vendored swift-foundation `String+Comparison.swift` |
| E11, X22 `%u`, `%hu` and `%hhu` with a locale (sign-extended to 64 bits) | A | Core Foundation `CFString.c` (vendored formatting) and the probe's golden; `apps/damus/src/damus/Features/NIP05/Views/NIP05DomainTimelineHeaderView.swift:108` formats an integer with a locale |
| X17, X19, X20 `%C` of surrogate units, `%c` and `%s` fields, `%a` with a locale | A | [fmtSpec] |
| E12, E14 the factor of `maximumLengthOfBytes` per encoding | G | an encoding's maximum bytes per UTF-16 unit, from the ICU converter; [maxLen] states only that it is an upper bound |
| E13, E14, E15, X13, X21, "Shift JIS `data(using:)` of half-width katakana ...", "Shift JIS voicing marks", "Split bounds, Japanese marks ...", "Japanese voicing runs", "Japanese EUC slices": Shift JIS and Japanese EUC bytes in both directions, code sets 2 and 3, lossy substitutions | G | ICU converters (ADR-0134). `StringJapaneseTables.swift` is removed under ADR-0156; where ICU differs, the difference is a known gap |
| E17 `forcedOrdering` with a locale | A as an option ([CmpOpt]); G for the order it gives | ICU collation |
| X1 an out-of-range `padding` argument traps | A | [pad] names an exception |
| X2, Y11, Y16 non-lossy ASCII escape widths and receiver dispatch | G | swift-corelibs-foundation supplies the query escape widths; swift-foundation supplies the data conversion |
| X6 `localized` enumeration | A | [EnumOpt] |
| X7, Y3 `newlines` | A | the `newlines` page above |
| Y5, Y6 `alphanumerics` and `punctuationCharacters` beyond their categories | G | Unicode version of the general categories |
| `letters`, `whitespaces` and `whitespacesAndNewlines` membership preserved from main | K | A19 and A38 in [NSString.md](NSString.md), and `characterSet_letters_plane1` |
| X18 embedded U+0000 in a search | A | [range], [replOcc]: U+0000 is an ordinary character |
| Y8, Y10, Y15, X5 follow-ups, "`rangeOfCharacter` on a slice with split bounds", "Trailing-surrogate lower bounds ...", "`rangeOfCharacter` from a trailing surrogate into a ZWJ grapheme": search bounds that split a surrogate pair or a grapheme | G | standard-library index rounding, by way of the vendored swift-foundation `StringProtocol+Essentials.swift` |
| "`range(of:)` with `regularExpression` on a slice", "... bounds or context that split the text", "... patterns that are equal as strings", "Mixed sets, starter mark runs ...", "Set intersections with a supplementary lookahead ..." | G | ICU regular expressions over split UTF-16 bounds |
| Y17 `init(data:encoding:)` and `init(bytes:encoding:)` on the sampled inputs | G | standard-library UTF-8 and UTF-16 validation and ICU converters |
| Per-member items of "Unspecified" from `capitalized` to the format initializers (lines on case, folding, normalization, words, encodings and collation) | G | as the matching rows of "Documented behavior" |
| The same items' points on ranges, nil, empty receivers, defaults and option handling | A | the page cited in the matching row of "Documented behavior" |

No rule of this memo calls for a new probe. Questions it leaves open stay under "Not probed".

## Documented behavior

All members are available from iOS 8.0 except `applyingTransform(_:reverse:)` (iOS 9.0);
`NSString.CompareOptions`, `NSString.EnumerationOptions`, and `StringTransform` are listed from
iOS 2.0. Nothing in the area is deprecated. The members of `StringProtocol` apply to `String`
and `Substring` alike; ranges are `Range<String.Index>` (or a range expression over
`String.Index`) where `NSString` uses `NSRange`.

Options [CmpOpt]
- `caseInsensitive` ignores case; `literal` asks for exact, character-by-character equivalence;
  `backwards` searches from the end; `anchored` confines a search to the start of the string,
  or to its end together with `backwards`.
- `numeric` compares runs of digits by value, so that 2 sorts before 7 and 7 before 25. It
  covers digits only (no sign, separator, or decimal point) and applies to comparing, not to
  searching.
- `diacriticInsensitive` treats a letter with a diacritic as its base letter;
  `widthInsensitive` treats full-width and half-width forms as the same.
- `forcedOrdering` makes a comparison of strings that are equivalent but not identical come out
  ascending or descending instead of equal; the page's example puts the lowercase string after
  the uppercase one under `caseInsensitive`.
- `regularExpression` reads the search string as an ICU regular expression; only
  `caseInsensitive` and `anchored` combine with it, and it works only in the `range(of:...)`
  family and `replacingOccurrences`. In the simulator, `range(of:)` still returns the
  first match with `backwards` (E3, `range_regex_backwards`). The effect of `backwards`
  on regex replacement remains unprobed.

`capitalized` [cap]
- The first character of every word becomes uppercase and the others lowercase. A word is a
  run of characters between spaces, tabs, and line terminators (those of [lineStart]);
  punctuation that usually separates words is not taken into account.
- The mapping is the canonical one and does not depend on the locale. The result may differ in
  length from the receiver.

`components(separatedBy:)` with a string [compStr]
- The pieces come in their order in the receiver. Two separators in a row give an empty piece
  between them; a separator at the start or the end gives an empty first or last piece. A
  receiver without the separator gives one piece, the receiver itself.

`components(separatedBy:)` with a character set [compSet]
- The same rules, with every character of the set a separator on its own.

`trimmingCharacters(in:)` [trim]
- Removes characters of the set from both ends. A receiver made only of such characters gives
  the empty string.

`replacingOccurrences(of:with:options:range:)` [replOcc]
- Every occurrence of the target inside the search range, found with the given options, is
  replaced. `options` defaults to none and the range to the whole string.

`replacingCharacters(in:with:)` [replChars]
- The characters of the range are replaced by the replacement.

`range(of:options:range:locale:)` [range]
- The first occurrence of the search string inside the search range, or `nil`. An empty search
  string is never found.
- Options that apply: `caseInsensitive`, `literal`, `backwards`, `anchored`.
- Matching is by canonical equivalence, so the matched range can have another length than the
  search string.
- A `nil` locale means the system locale. The locale changes what counts as equal: in Turkish a
  case-insensitive search pairs capital I with dotless small i.
- The returned range is in the coordinates of the whole string, not of the search range.

`rangeOfCharacter(from:options:range:)` [rangeChar]
- The range of the first character of the receiver, inside the search range, that is in the
  set; `nil` when there is none. Options that apply: `anchored`, `backwards`.
- No normalization takes place: a set holding a precomposed letter does not match the same
  letter written as base plus combining mark.

`padding(toLength:withPad:startingAt:)` [pad]
- A shorter length cuts characters off the end. A longer one appends the pad string as often as
  needed, beginning inside the pad string at the given index and wrapping around.

`addingPercentEncoding(withAllowedCharacters:)` [addPct]
- Every character outside the allowed set is replaced by the percent escapes of its UTF-8
  bytes. Members of the allowed set outside 7-bit ASCII are ignored, so such characters are
  always escaped. A percent sign that is not allowed is escaped again. `nil` when the
  conversion is impossible.

`removingPercentEncoding` [remPct]
- Each percent escape sequence becomes the character its bytes spell in UTF-8. `nil` when the
  receiver holds an invalid escape sequence.

`data(using:allowLossyConversion:)` [data]
- The receiver in the given encoding, as an external representation: with a byte order mark
  where the encoding needs one to state its byte order.
- Without lossy conversion (the default) the result is `nil` when some character has no exact
  representation. With it, characters may be dropped or changed; the page's example is an
  accented capital turning into the plain letter in ASCII.

`caseInsensitiveCompare(_:)` [ciCmp]
- The same as comparing with `caseInsensitive` as the only option. The result says whether the
  receiver sorts before, with, or after the argument.

`compare(_:options:range:locale:)` [cmp]
- Compares the part of the receiver in the range (default: all of it) with the argument.
  Options that apply: `caseInsensitive`, `literal`, `numeric`.
- A `nil` locale is the system locale; the locale changes both equality and order (where an
  accented letter sorts, for one).

`commonPrefix(with:options:)` [prefix]
- The longest run from the start in which the two strings are equivalent, under
  `caseInsensitive` and `literal` when given. The result is made of the receiver's characters,
  also where the argument spells the same text with other code points.

`folding(options:locale:)` [fold]
- Removes the distinctions named by `caseInsensitive`, `widthInsensitive`, and
  `diacriticInsensitive`, for comparing afterwards. `nil` is the system locale. The locale
  matters: capital I folds to small i in English and to dotless small i in Turkish.

`lengthOfBytes(using:)`, `maximumLengthOfBytes(using:)`, `canBeConverted(to:)` [len], [maxLen], [canConv]
- `lengthOfBytes` is the exact number of bytes of the receiver in the encoding, as an internal
  representation (no byte order mark) and without a terminator; 0 when the receiver cannot be
  converted.
- `maximumLengthOfBytes` is an upper estimate computed in constant time, which may be far
  above the exact number.
- `canBeConverted` is true when nothing would have to be changed or dropped; it agrees with
  `data(using:)` being non-`nil`.

`appending(_:)` [append]
- A new string: the receiver followed by the argument.

`enumerateLines(invoking:)` [lines], [lineStart]
- Calls the closure with each line without its terminator; setting the `inout` flag stops the
  enumeration.
- Line terminators: LF, CR, CR LF, U+0085, U+2028, U+2029, the longest match taken first.

`lineRange(for:)`, `paragraphRange(for:)` [lineRange], [paraRange], [lineStart]
- The range of the whole lines (paragraphs) that the given range touches, terminators included.
- Paragraphs end only at CR, LF, and U+2029.

Normalization [nfd], [nfc], [nfkd], [nfkc]
- The receiver in Unicode normalization form D, C, KD, and KC. The simulator
  departs from form C for U+AC00 followed by a trailing jamo (E16)
  and from form KC for halfwidth voiced kana (E5).

`enumerateSubstrings(in:options:_:)` [enumSub], [EnumOpt]
- Calls the closure for each piece of the kind chosen (`byLines`, `byParagraphs`,
  `byComposedCharacterSequences`, `byWords`, `bySentences`) inside the range, with the piece,
  its range, and its enclosing range, and an `inout` stop flag.
- The enclosing range adds the separators that follow the piece; the first one also takes in
  what precedes the first piece. Enclosing ranges do not overlap and together cover the
  enumerated range.
- `reverse` enumerates from the end. `substringNotRequired` passes `nil` instead of the piece.
  `localized` uses the current locale and is not probed.
- The Swift page says that without options the closure is called once with the given range;
  [EnumOpt] says the by-lines kind is the one equivalent to `lineRange(for:)` and gives no
  value for an empty option set. See "Unspecified".

`applyingTransform(_:reverse:)` [transform], [ST]
- Applies an ICU transform; `nil` when it cannot be applied. `StringTransform` constants are a
  subset of ICU's transforms, and a value can be made from any identifier string.
- `fullwidthToHalfwidth`, `toXMLHex`, and `hiraganaToKatakana` are reversible; `toUnicodeName`
  writes each character as its Unicode name in braces after a backslash and N.

`init(data:encoding:)`, `init(bytes:encoding:)` [initData], [initBytes]
- The text the bytes spell in the encoding; `nil` when they are not valid for it.
- `init(bytes:encoding:)` takes any sequence of bytes and does not stop at a zero byte.

Format initializers [fmt], [fmtArgs], [fmtLoc], [fmtLocArgs], [fmtSpec]
- The format string is a template whose specifiers are filled from the arguments, given as a
  variadic list or as an array, with or without a locale.
- Specifiers follow the IEEE printf specification, with `%@` for an object (its description,
  localized when the object can do that) and `n$` positional arguments. `%d`, `%u`, `%x`, `%X`,
  `%o` take 32-bit integers unless a length modifier (`h`, `hh`, `l`, `ll`, `q`, `z`, `t`, `j`)
  says otherwise; `%f`, `%e`, `%E`, `%g`, `%G`, `%a`, `%A`, `%F` take a `double`; `%c` is an
  8-bit character, `%C` a UTF-16 code unit, `%s` a zero-terminated C string read in the system
  encoding, `%%` a percent sign.
- The page of `init(format:arguments:)` says its values are substituted by the user's default
  locale, while the page of `init(format:_:)` names no locale. See "Not probed".

## Unspecified: confirm with a probe

Each item is followed by the public probes that record it.

Lossy `data(using:allowLossyConversion:)` after a successful composition
- The simulator writes the composed byte for decomposed é, one question mark
  for the following overline U+0305 or Hebrew point sheva U+05B0, and then the
  byte for `x`. The bytes are `E9 3F 78` in ISO Latin 1 and Windows-1252 and
  `8E 3F 78` in Mac Roman for each of the four receiver forms in
  `data_lossy_composed_then_overline_isoLatin1`,
  `data_lossy_composed_then_overline_windows1252`,
  `data_lossy_composed_then_overline_macRoman`,
  `data_lossy_composed_then_sheva_isoLatin1`,
  `data_lossy_composed_then_sheva_windows1252` and
  `data_lossy_composed_then_sheva_macRoman`.
- When circumflex U+0302 follows the overline or sheva, the same bytes are
  recorded for both sequences and all four receiver forms in
  `data_lossy_composed_outside_latin_isoLatin1`,
  `data_lossy_composed_outside_latin_windows1252` and
  `data_lossy_composed_outside_latin_macRoman`. The two marks after the
  composed letter contribute one question mark together.

`range(of:options:range:locale:)` with `regularExpression` on a slice
- The precomposed pattern matches the decomposed text at base-relative UTF-16
  offsets 5..<10. Either tested range start works without anchoring. With
  anchoring, only the start at 5 works. The uppercase pattern requires
  `caseInsensitive` (`range_regex_substring_precomposed_pattern`).
- A dot spans the decomposed grapheme at 8..<10 in all four option combinations.
  The lowercase pattern ending in a dot and an exclamation point spans 5..<11
  in all four. The uppercase prefix followed by a dot spans 5..<10 only with
  `caseInsensitive` (`range_regex_substring_dot_grapheme`).

`range(of:options:range:locale:)` with `regularExpression`, `anchored`,
`caseInsensitive` and a folding option on a slice
- Y18. Adding `diacriticInsensitive` or `widthInsensitive` leaves every
  recorded result unchanged in the anchored case-insensitive searches with
  nil and `en_US` locales (`range_regex_anchored_diacritic_substring`,
  `range_regex_anchored_width_substring`). The unaccented pattern on
  decomposed text gives nil with a nil locale and returns 14..<18 with
  `en_US`, excluding the combining mark in base-relative UTF-16 units.
  The other accent and width mismatches give nil. Matching forms give the
  recorded ranges, and a range starting before the match gives nil.
  The swift-foundation regex branch in `String+Comparison.swift` consults
  only `anchored` and `caseInsensitive`.
- Adding both folding flags leaves all the recorded ranges unchanged in
  `range_regex_folding_slice_unanchored`, with nil and `en_US` locales,
  both in the case-insensitive searches and in the anchored searches. In
  the case-insensitive search with an upper bound inside a decomposed
  grapheme, the plain pattern misses with nil locale and returns 4..<8
  with `en_US`.

`range(of:options:range:locale:)` with `regularExpression` and bounds or context that
split the text
- Anchored, case-insensitive search of a nonzero-origin slice, alone and with both folding
  flags and `backwards`, in a range that starts on a combining mark and ends inside a
  grapheme, with nil, `en_US` and `tr_TR` locales:
  `range_regex_anchored_split_grapheme_backwards`. Starting at the first of two combining
  marks, `.` takes both with nil locale and one with either explicit locale. The first mark
  alone matches only with explicit locales. The marks followed by lowercase `i` match the
  marks and `I` in all three locales. Adding the folding flags and `backwards` leaves the
  recorded results unchanged, including the misses for patterns at the far end.
- Anchored, case-insensitive ICU set intersections, one of them after a variable-length
  lookbehind, with and without `backwards`, with a nil locale on a nonzero-origin slice, in
  ranges that start on the first or second combining mark of a grapheme and end after two
  following letters: `range_regex_icu_only_anchored_backwards_split_grapheme`. Patterns
  for the contiguous marks match 4..<6 from the first mark and 5..<6 from the
  second. The mark after the lookbehind matches 4..<5 from the first mark only.
  The base and the patterns for letters after the grapheme give nil at both bounds.
  Adding `backwards` leaves every result unchanged.
- A case-insensitive lookbehind, positive and negative, whose preceding character is just
  outside the search range, inside or outside the slice, with and without `anchored`, with
  nil and `en_US` locales: `range_regex_lookbehind_outside_range`. In both locales the
  positive pattern matches 4..<5 when the preceding `x` is in the slice. The negative
  pattern then matches 6..<7 without anchoring and gives nil with anchoring. When the
  slice starts at the search range, the positive pattern gives nil and the negative
  pattern matches 4..<5 with either anchoring option. Nashi uses the ICU region within
  the receiver when Swift Regex rejects the pattern. The split-grapheme results above
  still require the Swift Regex path for patterns it accepts with nil locale.
- Anchored, case-insensitive `(?<=x).` with nil and `en_US` locales on a nonzero-origin
  slice, in a range that starts on a decomposed é after the `x` and ends before its mark,
  after it, or one unit further: `range_regex_lookbehind_split_grapheme`. With every
  tested upper bound and either locale, the match spans 4..<5 in base-relative
  UTF-16 units, excluding the combining mark.
- Anchored, case-insensitive `(?<=e).` and `(?<=\u{301}).` and their negations with nil and
  `en_US` locales on a nonzero-origin slice, where the range starts on the first or second
  combining mark of a grapheme, so the unit the lookbehind asks about precedes the lower
  bound inside the same grapheme:
  `range_regex_lookbehind_lower_bound_inside_grapheme`. In both locales the
  positive lookbehind matches at 4..<5 from the first mark and 5..<6 from the
  second, in base-relative UTF-16 units. Both negative patterns give nil.
  The positive matches show that the assertion can see the preceding unit
  inside the receiver.
- Anchored, case-insensitive lookbehinds over two and three preceding UTF-16 units,
  fixed-width and variable-length, each with a positive or negative lookahead that
  reads at or past the upper bound, where the lower bound splits a grapheme, with nil
  and `en_US` locales, on a nonzero-origin slice that holds the whole prefix and on
  one that starts after its first character:
  `range_regex_lookbehind_multiunit_lookahead`. In both locales, the
  positive-lookahead searches give nil. The negative-lookahead searches
  match at base-relative UTF-16 offsets 4..<5 with the two-unit prefix
  and 5..<6 with the three-unit prefix, provided the slice includes the
  leading hyphen. All searches on the slice that omits the hyphen give
  nil. The fixed-width and variable-length forms record identical results.
- Anchored, case-insensitive dot and character classes (`[a-z]`, a negated class, a class of
  precomposed letters and `\w`) with nil, `en_US` and `tr_TR` locales on a nonzero-origin
  slice, with no lookaround, in ranges that start on a base letter and end inside its
  decomposed grapheme, just after it, or one unit further:
  `range_regex_explicit_locale_grapheme_end`. Both explicit locales match only the base
  with dot, `[a-z]`, the negated class and `\w`, and give nil for the precomposed class.
  With nil locale, dot, the negated class and `\w` match the portion of the first grapheme
  inside the range. `[a-z]` matches only when the range ends before the first mark.
  The precomposed class matches `a` plus diaeresis when the range ends before the dot below,
  and `I` plus dot above whenever the range includes the dot. Its other results are nil.
- Anchored, case-insensitive ICU set intersections with a nil locale on a nonzero-origin
  slice, using `\p{Block=...}` and `\p{Word_Break=...}` properties, which Swift Regex in the
  Linux 6.4.3 toolchain refuses to compile and ICU accepts, in ranges that start on a base
  letter and end before its combining mark, after it, or one unit further:
  `range_regex_set_intersection_slice`. With all three upper bounds, the Basic Latin
  and `Word_Break=ALetter` intersections match the base letter at 3..<4 in base-relative
  UTF-16 units. The Greek block intersection and the literal `A` control give nil for
  all three bounds. The vendored swift-foundation search in `String+Comparison.swift`
  propagates Swift Regex compilation errors. Nashi tries ICU when Swift Regex rejects
  the pattern, as it does for the lookbehind cases above.
- Anchored, case-insensitive `a(?=y)` and `a(?!y)` with nil and `en_US` locales in a range
  that covers only `A`, on a slice that holds the following `y` and on one that ends after
  `A`: `range_regex_lookahead_outside_range`. Both locales give nil for the positive
  lookahead and 3..<4 for the negative lookahead on both slices. The following `y`
  is invisible to the assertion in these searches even when it is inside the slice.
- Case-insensitive `\b` and `\B` before and after a match whose neighboring letters are
  outside the search range, unanchored and anchored, with nil and `en_US` locales, on a
  slice that holds those letters and on one equal to the range:
  `range_regex_word_boundary_context_slice`. In both locales and with either
  anchoring choice, both boundary patterns match at base-relative UTF-16
  offsets 4..<6 and both non-boundary patterns give nil. The results are the
  same whether the receiver holds the adjacent letters or equals the range.
- Unanchored, case-insensitive `a(?=x)` and `a(?!x)`, forward and `backwards`, with nil
  and `en_US` locales, where the range ends before the `x` of the last candidate, on a
  slice that holds the `x` and on one that ends with the range:
  `range_regex_lookahead_unanchored_outside_range`. The positive assertion
  gives nil and the negative assertion matches at base-relative UTF-16
  offsets 3..<4 in every recorded search.

- Anchored, case-insensitive ICU set intersection combined with lookbehind, lookahead or
  both, with a nil locale on a nonzero-origin slice, in ranges that start on a base letter
  after an `x` and end before its combining mark, after it, or one unit further:
  `range_regex_set_intersection_lookaround_slice`. For the Basic Latin class, positive
  lookbehind sees the preceding `x` at every upper bound. Positive lookahead sees the
  diaeresis only when the range includes it. The negative assertions give the opposite
  results, and the combined assertions match only when both conditions hold. Each
  successful match is 4..<5 in base-relative UTF-16 units. The Greek class with positive
  lookbehind gives nil at all three bounds. Nashi uses ICU with the receiver as context
  when Swift Regex rejects the whole pattern. The vendored swift-foundation
  `String+Comparison.swift` path propagates the parse error.
- Anchored, case-insensitive variable-length lookbehinds with nil and `en_US` locales:
  an optional character and an alternation of different lengths, each positive and
  negative, and an unbounded repetition, on nonzero-origin slices holding all, part or
  none of the preceding text, which is always outside the search range:
  `range_regex_lookbehind_variable_length`. Swift Regex in the Linux 6.4.3 toolchain
  rejects these patterns, and ICU accepts all but the unbounded one. The oracle
  gives the same results for both locales. Positive optional lookbehind returns
  5..<6 when the slice holds either all or part of the preceding text. Positive
  alternation returns 5..<6 only when the slice holds all of it. Each negative
  assertion returns 5..<6 exactly where its positive counterpart gives nil.
  The unbounded repetition gives nil in all six searches.
- Case-insensitive variable-length lookbehinds and ICU set intersections after a lookbehind,
  positive and negative, without `anchored`, forward and `backwards`, with nil and `en_US`
  locales, on nonzero-origin slices. The range starts at a match candidate whose preceding
  text is outside it and also holds a later candidate whose preceding letter is inside:
  `range_regex_lookbehind_unanchored`. Both locales and both search directions give
  the same results. Positive optional lookbehind and positive intersection return
  5..<6 if the slice holds the preceding x and 8..<9 otherwise. Their negative
  counterparts return nil if the slice holds x and 5..<6 otherwise. Positive
  alternation returns 5..<6 only if the slice holds both q and x. Negative alternation
  returns 8..<9 in that case and 5..<6 otherwise. These are base-relative UTF-16
  offsets.

- Unanchored, case-insensitive lookbehind combined with lookahead, each positive and
  negative, with a nil locale, forward and `backwards`, in a range whose first candidate
  has its preceding letter before the lower bound and whose last candidate has its
  following letter at the upper bound, on a slice that holds both letters and on one
  equal to the range: `range_regex_lookaround_both_bounds_unanchored`. The patterns use
  a variable-length lookbehind or an ICU set intersection, to reach patterns that Swift
  Regex rejects. Both pattern forms and both directions give the same results.
  With context in the slice, positive lookbehind matches 4..<5 with positive
  lookahead and 10..<11 with negative lookahead. Negative lookbehind gives nil
  with either lookahead. When the slice equals the range, the positive-lookahead
  matches are 7..<8 with positive lookbehind and 4..<5 with negative
  lookbehind. With negative lookahead, positive lookbehind matches 10..<11
  and negative lookbehind gives nil. Offsets are base-relative UTF-16.
- Case-insensitive, variable-length lookbehind combined with `\b` or `\B` at the lower
  bound of a search range, unanchored and anchored, with nil, `en_US` and `tr_TR` locales,
  on a nonzero-origin slice that holds the preceding letter and on one equal to the range:
  `range_regex_lookbehind_word_boundary_slice`. With the preceding letter in the
  slice, positive lookbehind matches on its own and with `\b`. When the slice equals
  the search range, only negative lookbehind with `\b` matches. Every `\B`
  variant gives nil. All successful matches are 4..<6 in base-relative UTF-16 units,
  with identical results across the three locales and both anchoring choices.
- Case-insensitive, variable-length lookbehind combined with `$`, with positive and negative
  lookahead, and with both, anchored, with nil, `en_US` and `tr_TR` locales, in ranges that
  end before the combining mark of a decomposed grapheme, after it, or one unit further, on
  a slice that holds the text after the range:
  `range_regex_lookbehind_end_anchor_grapheme`. All three locales record the same
  results. Ending before the mark gives 4..<5 for the base or dot followed by `$`,
  and for negative lookahead for the mark with or without `$`. With either later
  upper bound, only positive lookahead for the mark without `$` matches the base.
  For the pattern consuming the base and mark, negative lookahead for the hyphen
  matches 4..<6 when the range ends just after the mark. Positive lookahead for the
  hyphen matches 4..<6 when the range includes it. The other searches give nil.

- Case-insensitive ICU set intersections with Block properties, forward, `backwards`, and
  anchored `backwards`, with a nil locale on a nonzero-origin slice, in ranges whose upper
  bound falls before, between the halves of, or after a supplementary scalar:
  `range_regex_icu_only_backwards_split_surrogate`. The patterns ask whether the split
  scalar, or one of its surrogates, can match, what `$` and a lookahead see at the bound,
  and which of two candidates `backwards` returns. Forward and backward searches
  record the same offsets, even when the range includes both candidates. The
  Deseret class matches 4..<6 as soon as the upper bound includes its leading
  surrogate. The high-surrogate class always gives nil. The Basic Latin class
  matches 3..<4 in every range. With `$` it matches only before the first pair,
  and with the Deseret lookahead it matches in each of the later ranges.
  Anchoring preserves the Basic Latin results and removes the Deseret matches.
  The target extends the ICU search region to the scalar boundary at such an
  upper bound.
- Unanchored, case-insensitive search for a literal spelled canonically differently from the
  text, combined with `\b` or `\B`, with nil, `en_US` and `tr_TR` locales on a
  nonzero-origin slice, in ranges that start on the base letter or on the first or second
  mark of a decomposed grapheme:
  `range_regex_explicit_locale_inside_grapheme_word_boundary`. The literals are
  precomposed or decomposed é, and a grapheme's two marks in their stored and reversed
  orders. With nil locale, both spellings of é match 7..<10 with a word boundary
  before or after the literal, for all three lower bounds. With either explicit
  locale, precomposed é matches 11..<13 and decomposed é still matches 7..<10.
  With nil locale, both marks orders followed by a word boundary match 4..<6
  only when the range starts on the first mark. With either explicit locale,
  only the stored order followed by a word boundary matches 4..<6, and only
  when the range starts on the base letter. The remaining variants give nil.

- Case-insensitive `replacingOccurrences` with `regularExpression`, with and without
  `anchored`, on a nonzero-origin slice, in ranges that start on a base letter or inside
  its decomposed grapheme. The patterns spell a literal canonically differently from the
  text (precomposed é, reordered marks, U+0341 for U+0301), combine it with `\b` or `\B`,
  and the template refers to captures. The probe records UTF-16 units:
  `replacing_regex_range_inside_grapheme_word_boundary`. The method takes no locale.
  The unanchored precomposed patterns replace only the precomposed occurrence.
  The unanchored decomposed pattern replaces the decomposed occurrence when its
  base is still in range. A trailing word boundary permits replacement of the
  marks in stored order only when the range begins at their base. The reordered
  marks and the U+0341 patterns leave the receiver unchanged. With anchoring,
  only the decomposed literal with a leading word boundary replaces text, when
  the range begins exactly at its base.
- Case-insensitive search with `\b` and `\B` before and after combining marks, a
  following letter and the dotted I itself, where a decomposed or precomposed dotted I
  carries further marks, with `tr_TR`, `az_AZ` and `en_US` locales, on a nonzero-origin
  slice, in ranges that start on the I or on a mark:
  `range_regex_turkic_dotted_i_marks_word_boundary`. All three locales record the
  same UTF-16 offsets. When the range includes the dotted I, the following marks
  and letter match with `\B`. When the range starts on a mark, a boundary after
  the remaining marks or before the following letter matches. The tested dotted
  I literals match with a leading `\b` or a trailing `\B` when their base is in
  range.

`range(of:options:range:locale:)` with patterns that are equal as strings
- Whether a case-insensitive search with a nil locale, starting inside a grapheme, depends
  on an earlier search for a canonically equivalent pattern with other scalars. The
  swift-foundation `RegexPatternCache.swift` keys compiled expressions by `String`
  equality. A class range ending in a precomposed é and one ending in `e` plus U+0301 are
  equal strings, but Swift Regex in the Linux 6.4.3 toolchain compiles only the first:
  `range_regex_equivalent_class_range_inside_grapheme` searches the second, the first and
  the second again, anchored and unanchored. Two orders of two combining marks, each
  searched before and after the other:
  `range_regex_equivalent_mark_order_inside_grapheme`.
  Oracle answer: the initial decomposed class pattern matches at 4..<5 in both modes.
  The precomposed pattern matches at 5..<6 unanchored and gives nil anchored. Searching
  again with the decomposed pattern gives those same two results
  (`range_regex_equivalent_class_range_inside_grapheme`). In the combining-mark probe,
  both spellings match at 4..<6 for each of the two subjects, in either recorded order
  (`range_regex_equivalent_mark_order_inside_grapheme`).
- Whether that dependence crosses case-sensitivity settings. `RegexPatternCache.swift` in
  swift-foundation keys each entry by the pattern and the case-insensitivity flag
  (https://github.com/swiftlang/swift-foundation/blob/main/Sources/FoundationEssentials/String/RegexPatternCache.swift),
  so the source predicts no sharing between the two settings.
  `range_regex_equivalent_class_case_setting_inside_grapheme` searches a precomposed class
  ignoring case and then its decomposed spelling with case, and the reverse on a second pair,
  anchored and unanchored, with a case-sensitive decomposed control whose precomposed
  spelling is never searched. A final search under the first setting of each pair shows
  whether that setting's entry is shared. Oracle answer: in each case setting that
  first searched the precomposed spelling, both spellings match at 5..<6 unanchored
  and give nil anchored. In the other case setting, the decomposed spelling matches
  at 4..<5 both ways, as does the case-sensitive decomposed control
  (`range_regex_equivalent_class_case_setting_inside_grapheme`).
- Whether, after the precomposed spelling has been searched, the decomposed class still
  matches the mark on a subject where nothing else can match, in either search order, with
  and without anchoring, in each case setting:
  `range_regex_equivalent_class_icu_only_subject`. Oracle answer: with either case setting,
  the initial decomposed spelling matches the mark at 4..<5 in both modes. After searching
  the precomposed spelling, both spellings give nil on the mark-only subject in both modes.
  The precomposed spelling finds the following letter at 5..<6 on the control subject only
  when unanchored. When the precomposed spelling is searched first, the subsequent
  decomposed spelling also gives nil on the mark-only subject.
- Whether the spellings show the same order dependence with an explicit locale when a range
  bound is inside a surrogate pair: `range_regex_explicit_locale_equivalent_class_split_surrogate`
  uses `en_US`, a lower bound on a trailing surrogate and an upper bound between surrogates,
  in both orders and both case settings. Oracle answer: with the split lower bound, the
  decomposed spelling matches 5..<6 and the precomposed spelling matches 6..<7 unanchored.
  Both give nil anchored. With the split upper bound, the decomposed spelling matches
  4..<5 in both modes and the precomposed spelling matches 5..<6 unanchored and gives
  nil anchored. These results are the same in both orders and case settings.
- Whether alternating canonically equivalent spellings of a pattern with a variable-length
  lookbehind changes later searches when a range bound is inside a grapheme and the locale
  is nil: `range_regex_equivalent_lookbehind_inside_grapheme` alternates a precomposed and
  decomposed class range, and two orders of two combining marks. Each spelling goes first
  on its own patterns, in both case settings, anchored and unanchored, with the upper bound
  after the following letters or between the marks. The golden records the
  same result each time a spelling is repeated, in either order and with
  either case setting. On the acute-first receiver the decomposed class
  matches 4..<5 for both upper bounds. The precomposed class has no match.
  Each mark-order pattern matches 4..<6 on the receiver with the same order
  when the upper bound includes the following letters. Both mark-order
  patterns give nil with the upper bound between the marks. Anchoring leaves
  these results unchanged.

`rangeOfCharacter(from:options:range:)` on a slice with split bounds
- An empty range at the trailing surrogate of a supplementary scalar, with a set holding
  the scalar and with a set that inverts one BMP letter, in all four combinations of
  `backwards` and `anchored`, on a nonzero-origin slice and on a `String`:
  `rangeOfCharacter_surrogate_empty_substring` and
  `rangeOfCharacter_surrogate_empty_string`. Every recorded result is nil (Y10).
- With backwards search and split surrogate pairs at both bounds, the lower-pair
  set matches 3..<5 and the upper-pair set gives nil in both inputs. The inverted
  set matches 3..<5 for adjacent pairs and 6..<7 with BMP letters between them
  (`rangeOfCharacter_surrogate_both_ends_backwards`).
- With backwards anchoring and a lower bound inside the pair, an upper bound
  at 4 yields 2..<4 for the scalar and inverted sets. At 5, inside the grapheme,
  the marks and inverted sets match 4..<5. The marks set at 4 and the scalar
  set at 5 give nil (`rangeOfCharacter_surrogate_start_grapheme_end`).

- With a search range that starts at a trailing surrogate and ends inside the following
  decomposed grapheme, after its base or between its two marks, a set holding the
  supplementary scalar and the base, and its inverse, each searched forward, anchored,
  backwards and both: `rangeOfCharacter_surrogate_start_base_end`. The
  scalar-and-base set matches 4..<5 in either unanchored direction, gives nil
  when anchored forwards, and matches 4..<5 when anchored backwards only
  if the range ends just after the base. The inverse matches 2..<4 in
  both forward searches. In a backwards search the inverse matches 5..<6
  with either anchoring choice when the range ends between the marks. When
  the range ends just after the base, it matches 2..<4 unanchored and
  gives nil anchored. Offsets are base-relative UTF-16.
  The vendored swift-foundation
  `StringProtocol+Essentials.swift` path slices first and searches the resulting scalar view.
- A receiver requested from the trailing surrogate of the lower pair, searched anchored
  and backwards in a range from there to inside the upper pair, with adjacent pairs and
  with BMP letters between them: `rangeOfCharacter_surrogate_receiver_in_pair`. The probe
  also records where the receiver starts, because the Linux 6.4.3 standard library rounds
  a substring bound inside a pair down to the scalar boundary. The oracle
  records receiver start 2 in both cases. With adjacent pairs, the lower-pair
  and inverted sets match 2..<4 and the upper-pair set gives nil. With BMP
  letters between the pairs, only the inverted set matches, at 5..<6.
- The same kind of receiver, searched forward and backwards without anchoring, in a range
  that ends after the base of a decomposed grapheme or between its two marks, with a set
  of the supplementary scalar and the base, its inverse, the base and the marks:
  `rangeOfCharacter_surrogate_receiver_in_pair_unanchored`. The receiver starts at
  base-relative UTF-16 offset 2. With either upper bound and direction, the
  scalar-and-base set and the base-only set both match 4..<5. The inverse matches
  2..<4 in both directions when the range ends after the base. When the range ends
  between the marks, it matches 2..<4 forwards and 5..<6 backwards. The marks-only
  set gives nil at the first upper bound and matches 5..<6 in both directions at
  the second.
- Unanchored search, forward and `backwards`, on a slice that holds a whole surrogate
  pair, with the lower bound at the leading and at the trailing surrogate, the upper bound
  just after the pair or two letters further, and a set of the supplementary scalar and its
  inverse: `rangeOfCharacter_surrogate_lower_bound_unanchored`. The scalar
  set matches 2..<4 for both lower bounds, both upper bounds and both
  directions. The inverse gives nil with upper bound 4. With upper bound 6
  it matches 4..<5 forwards and 5..<6 backwards, regardless of the lower
  bound. Offsets are base-relative UTF-16.
- A slice whose lower bound is the trailing surrogate of a supplementary scalar, with the
  upper bound inside a following regional-indicator grapheme (inside either indicator's
  surrogate pair or between the two), with and without a letter before the grapheme.
  An explicit scalar set and its inverse are searched anchored, forwards and backwards:
  `rangeOfCharacter_surrogate_start_regional_indicator` records the first whole pair
  at 2..<4 for every forward search with the explicit set and nil with its inverse.
  Backwards anchoring with the explicit set returns 2..<4 only when the upper
  bound splits the immediately adjacent indicator's pair. In that case its
  inverse gives nil. When a letter intervenes and the upper bound splits the
  first indicator's pair, the inverse returns the letter at 4..<5. At the
  two later upper bounds the inverse returns the first indicator, at 4..<6
  without the intervening letter and 5..<7 with it. These are base-relative
  UTF-16 offsets. The vendored swift-foundation slices before matching scalars
  (`StringProtocol+Essentials.swift`).
- The same slices are searched unanchored, forwards and `backwards`, with sets of every
  scalar but q, the lower supplementary scalar, and each indicator:
  `rangeOfCharacter_surrogate_start_regional_indicator_unanchored` records 2..<4
  for the lower pair in both directions at every bound. The first indicator matches
  in both directions once its full pair is included. The second indicator never matches
  at the sampled bounds. The inverted set finds the lower pair forwards and the last
  complete scalar backwards.

`lengthOfBytes(using: .nonLossyASCII)`
- All four receiver forms count 25 bytes for the mixed ASCII, Latin-1, BMP,
  backslash and supplementary sample. The slice and both generic calls produce
  the same 25 escaped bytes with either loss setting. Concrete `String` returns
  nil for strict conversion and five bytes with three question-mark
  substitutions for lossy conversion (`lengthOfBytes_non_lossy_ascii_receivers`).

`capitalized`
- The simulator splits more words than [cap] suggests. It gives `Well-Known`, `A.B`,
  `Foo_Bar`, `Either/Or` and `(Inside) [Bracket]`, but `It's O'neil`
  (`capitalized_punctuation`). Digits also start a new run (`3Rd Place`, `A1B C2D`
  in `capitalized_digits`). U+00A0, U+2028 and U+3000 separate words
  (`capitalized_unicode_spaces`).
- Initial ß becomes `Ss`. U+01C6 becomes U+01C5 while initial U+01C4 stays U+01C4
  (`capitalized_non_ascii`). The slice in `capitalized_substring` gives `Llo World`.

`components(separatedBy:)`
- An empty receiver gives one empty piece, and an empty separator or set leaves one
  piece containing the receiver (`components_string_empty_receiver`,
  `components_set_empty_string`, `components_string_empty_separator`, `components_set_empty_set`).
- Matches proceed from the left without overlap. Splitting `aaaaa` on `aa` leaves two
  empty pieces and `a`. Splitting `ababa` on `aba` leaves an empty piece and `ba`
  (`components_string_overlapping`, `components_string_odd_overlap`).
- A decomposed separator matches precomposed é (`components_string_canonical`).
  A string separator misses the base alone (`components_string_partial_grapheme`).
  A character set splits there, leaving the mark in the next piece (`components_set_combining`).
- The set distinguishes U+1F600 from U+1F601 (`components_set_non_bmp`). Two U+1F680
  separators give three empty pieces (`components_set_non_bmp_only`). CR LF leaves
  an empty piece between the two breaks (`components_set_crlf`).

`trimmingCharacters(in:)`
- `whitespacesAndNewlines` trims U+00A0, U+2003, U+3000 and U+200B from the edges,
  stopping at U+FEFF and U+180E (`trimming_unicode_spaces`).
- Trimming the base leaves the combining mark and preserves precomposed é
  (`trimming_combining`). Trimming U+1F600 keeps the interior U+1F600 and adjacent
  U+1F601 (`trimming_non_bmp`).

`replacingOccurrences(of:with:options:range:)`
- With default options either half of CR LF can match independently. For `a\r\nb`,
  `replacing_crlf_cr` gives `a|\nb` and `replacing_crlf_lf` gives `a\r|b`. When the target
  is the whole pair, `replacing_crlf_crlf_in_crcrlf` turns `\r\r\nb` into `\r|b`, leaving
  the first CR intact. The Base64 line-ending probes in [ValueClasses](ValueClasses.md)
  also use this behavior (E2).
- An empty target leaves `abc` unchanged (`replacing_empty_target`). Matches consume
  pairs from the selected end, giving `bba` forwards and `abb` backwards
  (`replacing_overlapping`, `replacing_backwards`), and `xy` for `xx` replaced by `y`
  backwards in `xxx` (`replacing_backwards_odd`).
- Insertions are not rescanned (`replacing_no_rescan` gives `aabaa`). Anchored
  replacement continues across adjacent matches from the chosen end. Both directions
  give `XX` on `abab` and leave the text alone when that end fails to match
  (`replacing_anchored`, `replacing_anchored_backwards`).
- A match must fit entirely inside the range. Searching the first five units of
  `abcabc` for `abc` replaces only the first occurrence, giving `#abc`. An empty range
  leaves the receiver unchanged (`replacing_range_boundary`).
- With `regularExpression`: template references in the replacement, an expression that matches
  the empty string, and a pattern that does not compile: `replacing_regex_template`,
  `replacing_regex_empty_match`, `replacing_regex_invalid_pattern`. The first records
  `value<-key` for `$2<-$1` and `a[b]c` for `[$0]` around the middle letter.
  The second gives `-a-b-c-` for `x*` on `abc`, and the third leaves `a(b` unchanged
  for the invalid pattern `(`. `replacing_regex` replaces each digit run, and
  `replacing_regex_case_insensitive` replaces all three case variants.
  `replacing_regex_anchored` replaces the initial run only and preserves `-aaa` intact.
- `replacing_regex_lookbehind` replaces only the first `b` in `ab cb` for `(?<=a)b`,
  yielding `aX cb`. The supplied range anchors `^a` on the last two letters of `baa`
  and `a$` on the first two of `aab` in `replacing_regex_range_caret` (`bXa`) and
  `replacing_regex_range_dollar` (`aXb`).
- `replacing_regex_word_boundary` records `*b, *d-*f` and `a*, c*-e*` for replacement
  at the start and end of words, and `|été| |x|` and `|it|'|s|` for insertion at `\b`.
- With `(a)` matching `a`, `replacing_regex_template_two_digit_group` records `a0` for
  `$10` and `replacing_regex_template_absent_group` records `[]` for `[$2]`.
  `replacing_regex_template_backslash_dollar` records literal `$1` for `\$1`, and
  `replacing_regex_template_backslash_letter` records `n\` for `\n\\`.
- Without `regularExpression`, `$0\1` is inserted verbatim
  (`replacing_template_literal_without_regex`). The decomposed target matches é
  except with `literal` (`replacing_canonical`). Replacing `e` changes only the
  final letter in `e\u{301}e` (`replacing_partial_grapheme`).

`replacingCharacters(in:with:)`
- Replacement affects only the selected scalars. Replacing the base leaves U+0301 in place
  (`replacingCharacters_inside_grapheme`). Removing the base can leave U+0303 at the start,
  and removing the final U+0323 keeps the base (`replacingCharacters_remove_trailing_mark`).
  In `"pe\u{301}r"`, removing the accent yields `"per"` and replacing it with U+0300 leaves
  separate U+0065 and U+0300 (`replacingCharacters_remove_leading_mark`).
- A closed range gives `aXd` (`replacingCharacters_closed_range`). The partial
  ranges up to, from and through the selected index give `Xcd`, `abX` and `Xd`
  (`replacingCharacters_partial_ranges`). Base indices work on a slice, giving
  `3_67` (`replacingCharacters_substring_receiver`).

`range(of:options:range:locale:)`
- An empty search gives nil even in an empty receiver (`range_empty_search`).
- The base, the combining mark alone and the first person of a ZWJ sequence
  all miss by default. With `literal` the base matches `0..<1` and the first
  person `0..<2` (`range_partial_grapheme`, `range_zwj_sequence`).
- Regex search with `backwards` still finds the first digit run at `1..<2`
  (`range_regex_backwards`). An empty match gives `0..<0` (`range_regex_empty_match`).
- `range_regex_composed_literal_vs_decomposed` records a full match in both
  directions between composed and decomposed spellings of é. A dot spans both
  scalars of the decomposed grapheme, and a literal base character alone misses.
  These results differ from matching those patterns with ICU's scalar semantics.
- `range_regex_substring_subrange_options` records base-relative UTF-16 offsets
  for a slice with an explicit search range. The match at the range start is
  `6..<9` with regex alone, case-insensitive regex, and anchored case-insensitive
  regex. Moving the range start back onto a space causes the anchored search to
  miss. The caret matches at the range start.
- Regex search in an explicit subrange for dotted and dotless I with nil,
  `en_US`, `tr_TR` and `az_AZ` locales: `range_regex_locale_turkish_i_subrange`.
  Turkic casing and root casing find the patterns at different offsets.
- `\b` next to ASCII and typographic apostrophes in a slice with decomposed
  accents, with nil and `en_US` locales, including a range that ends or starts
  beside one: `range_regex_word_boundary_apostrophe_slice`. A boundary at the
  apostrophe and a whole-word rule give different ranges. The holdout has one
  probe each of this and of the Turkic item on other text.
- Adding `literal`, `numeric` or `forcedOrdering` separately to
  `regularExpression` leaves every recorded range unchanged in
  `range_regex_option_literal_numeric_forced`. The pattern `a+` still
  matches at UTF-16 offsets 2..<3 in `x a+ aa`.
- With `numeric`, `7` matches `6..<7` in `file007` and `file7` misses (`range_numeric_option`).
- Two options omitted by [range] change a miss into a match. `diacriticInsensitive`
  finds `naive` in `naïve` at `0..<5` (`range_diacritic_insensitive`), and
  `widthInsensitive` finds `AB` in `xＡＢy` at `1..<3` (`range_width_insensitive`).
- Both nil and `en_US` miss dotless i in `DIYARBAKIR` and plain i in `İZMİR`
  (`range_locale_turkish`, `range_locale_turkish_capital_dot`, E7 and E18).
- With `caseInsensitive`, a search for U+0131 in `I` finds UTF-16 range `0..<1` for `tr`,
  `trv_TW`, `azb_IR` and `az`, and no match for `tk` or `en_US` (`range_locale_turkic_codes`, E18).
- In `abcabc`, searching for `abc` in `1..<5` finds neither cut occurrence. Searching
  for `a` in `3..<3` also gives nil (`range_search_range_excludes`).

`rangeOfCharacter(from:options:range:)`
- A supplementary scalar occupies two units (`2..<4` in `rangeOfCharacter_non_bmp`).
  The base and the mark match separately at `1..<2` and `2..<3`
  (`rangeOfCharacter_decomposed_base`). An empty set or receiver gives nil
  (`rangeOfCharacter_empty_set`, `rangeOfCharacter_empty_string`).

`padding(toLength:withPad:startingAt:)`
- Length counts UTF-16 units. The emoji and decomposed é each take two
  (`padding_counts_utf16`). Cutting after the base leaves `e` (`padding_truncate_combining`).
  A cut surrogate becomes U+FFFD (`padding_truncate_surrogate`).
- Starting at the last position of `xyz` gives `abzxyzx` (`padding_multi_character_pad`).

`addingPercentEncoding(withAllowedCharacters:)`
- Escapes use uppercase hex (`percent_add_utf8`). Decomposed é gives `%65%CC%81`
  and precomposed é `%C3%A9` with an empty set (`percent_add_no_normalization`).
- Query and fragment keep `/` and `?` and escape `#` (`percent_add_query`,
  `percent_add_fragment_set`). Path keeps `;` and escapes `?` and `#` (`percent_add_path`).
  User and password escape `:`, `@`, `/` and `?` (`percent_add_user_set`, `percent_add_password_set`).
- Both path and host sets contain `:` (Y4). Path escapes it before the first slash
  and host keeps it only inside a bracketed host (E4). Host escapes `/` in both
  `ex ample.com:80/p` and `[a/b@c]` (`percent_add_host`, `percent_host_bracketed`).
- NUL, LF and DEL give `%00`, `%0A` and `%7F` (`percent_add_control_characters`).
  See “Not probed” for nil.

`removingPercentEncoding`
- Non-hex digits, incomplete escapes including a lone percent sign, a lone high
  byte and a truncated UTF-8 sequence give nil (`percent_remove_invalid_hex`,
  `percent_remove_truncated`, `percent_remove_invalid_utf8`).
- Lowercase hex works (`percent_remove_lowercase_hex`). Plus stays plus, `%00`
  gives U+0000 and existing é and U+1F600 survive (`percent_remove_plus`,
  `percent_remove_nul`, `percent_remove_non_ascii_kept`). Decoding stops after
  one pass with `%41` (`percent_remove_single_pass`).

`data(using:allowLossyConversion:)`
- UTF-16 and UTF-32 write little-endian data with a leading mark. Explicit byte
  orders omit it (`data_utf16_byte_order_mark`, `data_utf16_explicit_endianness`,
  `data_utf32`). For empty input UTF-16 and UTF-32 still write their marks while
  UTF-8 and ASCII write no bytes (`data_empty`).
- Lossy ASCII writes one byte FF for each of é, U+4E2D and U+1F600
  (`data_ascii_lossy`, `data_ascii_lossy_non_bmp`). Decomposed é gives 65 FF
  (`data_ascii_lossy_decomposed`). In particular the accented letter in the
  probe receives a substitution, unlike the example in [data].
  In `data_ascii_lossy_latin_combining`, the base survives and each mark
  contributes one FF. In hex, q with acute gives 71 FF, e with acute and
  dot below gives 65 FF FF, x with diaeresis followed by y gives 78 FF 79,
  and a leading acute before a gives FF 61.
- Both Japanese encodings write one 3F for é between ASCII letters or kana
  and two for U+1F600 between ASCII letters (`data_lossy_euc_jp`,
  `data_lossy_shift_jis`, E15).
- Lossy ISO Latin 1 substitutes `?` even for an accented letter outside the encoding
  (`data_iso_latin1_lossy`, E6).
- Strict `data(using: .nonLossyASCII)` returns nil for `"a\u{E9}\u{3042}"`
  (`data_non_lossy_ascii`). This differs from convertibility (X2).
- `unicode` and `utf16` have equal raw values and produce equal data
  (`data_unicode_same_as_utf16`). UTF-8 preserves both spellings of é
  (`65 CC 81` and `C3 A9` in `data_utf8_no_normalization`).

`init(data:encoding:)`, `init(bytes:encoding:)`
- Empty UTF-8 data or bytes, and empty UTF-16 and ASCII data, give the empty
  string (`init_data_empty`, `init_bytes_empty`).
- Unmarked UTF-16 reads `00 41` as U+0041 and `41 00` as U+4100
  (`init_data_utf16_no_mark`). Both byte order marks select the order and
  disappear (`init_data_utf16_byte_order_mark`, `init_bytes_utf16_byte_order_mark`).
  Explicit little-endian UTF-16 keeps U+FEFF (`init_data_utf16_explicit_keeps_mark`).
  UTF-8 consumes its signature (`init_data_utf8_byte_order_mark`).
- Little-endian UTF-16 drops the final byte of `41 00 42` but rejects a high
  surrogate followed by A (`init_data_utf16_odd_length`, `init_data_utf16_lone_surrogate`).
- Truncated, overlong, surrogate and out-of-range UTF-8 sequences, a lone high
  byte and a stray continuation give nil (`init_data_utf8_malformed`,
  `init_data_invalid_utf8`, `init_bytes_invalid`).
- ASCII rejects `61 C3` (`init_data_ascii_high_bit`). Latin-1 maps `41 80 E9 FF`
  to scalars of the same values (`init_data_latin1`). Windows-1252 maps
  `80 93 E9` to U+20AC U+201C U+00E9 and rejects `81` (`init_data_windows_1252`).
  An embedded NUL survives between `a` and `b` (`init_data_embedded_nul`).

`lengthOfBytes(using:)`, `maximumLengthOfBytes(using:)`, `canBeConverted(to:)`
- For `abc` the maxima are 9, 6 and 12 for UTF-8, UTF-16 and UTF-32, and 3 for
  ASCII and Latin-1 (`maximumLengthOfBytes_utf8`, `maximumLengthOfBytes_utf16`,
  `maximumLengthOfBytes_utf32`, `maximumLengthOfBytes_single_byte`). UTF-8 gives
  9 for both the ASCII and CJK samples and 6 for the supplementary scalar
  (`maximumLengthOfBytes_content_independent`). ASCII gives 2 for two
  unencodable kana (`maximumLengthOfBytes_unconvertible`).
- `"e\u{301}"` converts to ISO Latin 1 in one byte and cannot convert to ASCII
  (`canBeConverted_decomposed`, `lengthOfBytes_decomposed`).
- `"\u{3042}\u{1F600}"` is convertible to non-lossy ASCII
  (`canBeConverted_non_lossy_ascii`). The maximum byte count is six per UTF-16 unit
  for the ASCII inputs of `maximumLengthOfBytes_every_encoding` (X2).

`caseInsensitiveCompare(_:)`, `compare(_:options:range:locale:)`
- With no options or locale, `a` follows `A` and `B`, `1` precedes `a`, and
  underscore follows `A` (`compare_case_order`). Both `Z` and space precede `a`
  (`compare_case_order_other`).
- `caseInsensitiveCompare` equates `straße` with `STRASSE` and é with E followed
  by U+0301 (`caseInsensitiveCompare_sharp_s`, `caseInsensitiveCompare_canonical`).
- `numeric` ignores leading zeros including within text (`compare_numeric_leading_zeros`).
  `-2` follows `-1` and `1.5` precedes `1.10` (`compare_numeric_signs_and_points`).
  Both comparisons beyond 64 bits give ascending order (`compare_numeric_large`).
- Three options omitted by [cmp] affect the result. `résumé` follows `resume` and
  `Ａ１` follows `A1` by default. Ignoring diacritics and width respectively gives
  equality (`compare_diacritic_insensitive`, `compare_width_insensitive`).
  `forcedOrdering` breaks the case-insensitive tie by putting `aaa` after `AAA`
  (`compare_forced_ordering`).
- An empty range equals the empty string and precedes a letter (`compare_range_empty`).
- With `caseInsensitive`, `I` compares equal to U+0131 for `tr`, `trv_TW`, `azb_IR` and `az`,
  and sorts before it for `tk` and `en_US` (`compare_locale_turkic_codes`, E18).
- Without a locale, ä sorts after z as it does in Swedish (`compare_locale`, E7).
- U+1F600 follows U+FFFD by default and U+FF5E with `literal` (`compare_non_bmp`).

`commonPrefix(with:options:)`
- The prefix of `e\u{301}x` and `ex` is empty by default and `e` with `literal`
  (`commonPrefix_partial_grapheme`). A shared high surrogate gives an empty
  prefix (`commonPrefix_shared_high_surrogate`).
- `literal` stops at `M` before decomposed and precomposed ä (`commonPrefix_literal`).

`folding(options:locale:)`
- With no options `MiXed` and both scalar spellings of é survive unchanged
  (`folding_no_options`). Together `numeric`, `backwards`, `anchored` and
  `literal` leave `File10 ABC` intact (`folding_other_options_ignored`).
- Width folding maps `Ａｂ１` to `Ab1` and U+FF76 to U+30AB, keeping U+3000
  (`folding_width`).
- Case folding maps `Straße` to `strasse` and both word-final Σ and ς to σ
  (`folding_sharp_s`, `folding_final_sigma`).
- Diacritic folding maps U+0419 to U+0418 and U+03AC to U+03B1 while preserving
  U+3069 (`folding_diacritic_non_latin`). `Éé` gives `Ee` (`folding_diacritic_keeps_case`).
- Both nil and `en_US` fold I to `i` and U+0130 to `i` followed by U+0307
  (`folding_locale_turkish`, `folding_locale_turkish_capital_dot`, E7 and E18).
- With `caseInsensitive`, `I` folds to U+0131 for `trv_TW` and `azb_IR` and to `i` for `tk`
  (`folding_locale_turkic_codes`, E18).

`appending(_:)`
- Appending U+0301 to `e` leaves two scalars in one character equal to é
  (`appending_combining_mark`). Two regional indicators form one character
  spanning four UTF-16 units (`appending_regional_indicators`).

`enumerateLines(invoking:)`, `lineRange(for:)`, `paragraphRange(for:)`
- A trailing newline adds no extra line. Empty input gives no calls and a lone
  newline gives one empty line (`enumerateLines_trailing_newline`,
  `enumerateLines_empty_string`, `enumerateLines_only_newline`).
- LF followed by CR produces an intervening empty line (`enumerateLines_lf_then_cr`).
  Vertical tab and form feed stay in one line (`enumerateLines_vertical_tab_form_feed`).
- An empty range at a line start selects that line. At the terminator it selects
  the line containing the terminator (`lineRange_empty_range`, `lineRange_at_terminator`).
  Between CR and LF the result spans both (`0..<4` in `lineRange_between_cr_and_lf`).
- At the end of an unterminated line the result spans that line. After a final
  newline both line and paragraph give `3..<3` (`lineRange_end_index`,
  `paragraphRange_end_index`). Empty input gives `0..<0` (`lineRange_empty_string`,
  `paragraphRange_empty_string`).
- U+0085 splits the line but leaves the paragraph intact (`paragraphRange_next_line_character`).
  A slice clips the first line to `4..<6` (`lineRange_substring_receiver`).

Normalization
- Canonical composition gives U+0915 U+093C for both U+0958 and the pair
  (`precomposedCanonical_composition_exclusion`). Canonical decomposition puts
  U+0323 before U+0301 and keeps U+0301 before U+0300 for equal combining classes
  (`decomposedCanonical_mark_order`).
- Canonical composition keeps U+AC00 and a trailing jamo separate. Canonical
  decomposition splits the syllable and keeps the trailing jamo (E16).
- Compatibility decomposition gives U+30AB U+3099 for both forms of voiced kana
  (`decomposedCompatibility_voiced_kana`). Compatibility composition gives `IV`
  for U+2163 and `MHz` for U+3392 (`precomposedCompatibility_roman_and_squared`).
- The canonical decomposition of `é한` compares equal despite different scalars.
  The compatibility decomposition of U+FB01 compares unequal (`normalization_swift_equality`).

`enumerateSubstrings(in:options:_:)`
- An empty option set enumerates lines (`enumerateSubstrings_no_options`, E1).
- `can't`, `a_b` and `3.5` each form one word. The hyphen splits `re-do` and the at sign
  splits `x@y.z` into `x` and `y.z` (`enumerateSubstrings_words_apostrophe_hyphen`).
  Input without words gives no calls (`enumerateSubstrings_no_words`).
- Sentences include trailing whitespace in both ranges (`enumerateSubstrings_sentences`, E2).
- The range can cut words at both ends (`enumerateSubstrings_range_cuts_word`). An empty
  range or empty string gives no calls (`enumerateSubstrings_empty_range`,
  `enumerateSubstrings_empty_string`).
- Under `reverse` the enclosing ranges still include following separators
  (`enumerateSubstrings_reverse_words`, E2).
- CR and LF form separate pieces (`enumerateSubstrings_composed_characters`).

`applyingTransform(_:reverse:)`
- Unknown identifiers return nil in either direction (`transform_unknown_identifier`,
  `transform_unknown_identifier_reverse`). The ICU identifier `Any-Upper` keeps that raw value
  and maps `mixed Case` to `MIXED CASE` (`transform_icu_identifier`).
- In reverse, `stripDiacritics` leaves `cafe` unchanged and `stripCombiningMarks` maps
  U+0065 U+0301 to U+00E9 (`transform_reverse_of_one_way`).
- `toLatin` maps `Αθήνα` to `Athḗna`, `Москва` to `Moskva` and `スシ` to `sushi`
  (`transform_to_latin`). `latinToKatakana` maps `sushi` to `スシ` and back
  (`transform_latin_to_katakana`).
- The four direct string results in E9 complement the checks in `transform_strip_diacritics`,
  `transform_to_xml_hex`, `transform_fullwidth_to_halfwidth` and `transform_hiragana_to_katakana`.

Format initializers
- The four String format initializers and NSLog share the formatter in
  `Sources/Foundation/Bridge/StringFormat.swift`. NSLog supplies the argument words
  and object descriptions through callbacks. The formatter uses the vendored
  CFString adaptation for localized numbers and ICU for locale symbols.
- The public `format_locale_long_precision` and `format_locale_long_width` goldens
  on main each record a length of 802 in de_DE. The precision result is
  `1,5` followed by zeros. The width result ends in `1.234,50]`.
  The localized formatter retries with the capacity reported by ICU on overflow.
- The public `format_locale_hex_float` golden on main records a comma for
  de_DE and fr_FR and U+066B for ar_EG, including when `#` leaves a bare
  radix point. The corresponding nil-locale fields use a period.
- Width 6 on `%@` adds no padding to either two-letter string with or without
  left alignment (`format_object_width`). A final percent sign disappears
  (`format_trailing_percent`).
- `%d` of 0x1_0000_0002 prints 2 (`format_int_as_32_bit`). A positional argument
  can be reused (`format_positional` records `5 5 6`). Star widths 6 and 4 give
  `[    42][7   ]` (`format_star_width`).
- `%d` of 1234567 prints `1234567` with nil, `1,234,567` with en_US and
  `1.234.567` with de_DE (`format_locale_integer_grouping`). With ar_EG, 123 and
  4.5 print as `١٢٣ ٤٫٥` (`format_locale_digits`). An NSNumber holding 1234.5
  prints as `1.234,5` with de_DE and `1234.5` with nil (`format_locale_object_number`).
  `format_locale_decimal_separator` records `1234.50` with en_US_POSIX, `1.234,50` with de_DE,
  and `1 234,50` with fr_FR (U+202F grouping).
- Localized decimal and scientific conversions use the ICU setup from `__CFStringFormatLocalizedNumber` in Apple's
  [CFString.c](https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/CoreFoundation/CFString.c).
- With nil locale, rounding 0.5 through 3.5 in steps of one to zero decimal
  places gives `0 2 2 4` (`format_float_rounding`). The lowercase forms include
  `nan inf -inf -0.000000`, the uppercase ones `NAN INF -INF`
  (`format_float_special_values`). A Float holding 0.1 prints as `0.1000000015`
  at ten decimal places (`format_float_single_precision`).
- What the flags, width and precision give together with a locale's separators. Each probe asks
  `de_DE` and `fr_FR`. `+` and space on either sign: `format_locale_sign_flags`; negative values
  without a flag: `format_locale_negative_values`; whether a width counts the grouping
  separators, with and without `-`: `format_locale_width`; whether the zeros of the `0` flag are
  grouped: `format_locale_zero_padding`. In `format_locale_star_width`, a width of 12 passed to
  `%*d` pads the grouped result and a width of −12 leaves it unpadded in both locales.
  The explicit `%-12d` in `format_locale_width` pads on the right.
  `#`: `format_locale_alternate_form`.
- Precision with a locale, and whether the digits it pads an integer with are grouped:
  `format_locale_integer_precision`; rounding, halves included, of `%f`:
  `format_locale_float_precision`.
- `%e`, `%E`, `%g` and `%G` with a locale (the separator, the exponent's form, the switch between
  the two forms): `format_locale_exponent`, `format_locale_general`; NaN, the infinities and
  negative zero: `format_locale_special_values`.
- Whether `%a` and `%A` under a locale take its decimal separator (also the bare one that `#`
  leaves) and its digits, or keep the printf text that a `nil` locale gives:
  `format_locale_hex_float`.
- Whether `%u` and the length modifiers group, and whether `h` and `hh` still truncate:
  `format_locale_unsigned`, `format_locale_length_modifiers`; `%x`, `%X`, `%o`, `%c` and `%C`
  under a locale: `format_locale_hex_octal_character`.
- `%s` of `bytes` with width 8 adds three spaces on the requested side and
  precision 2 gives `by` (`format_c_string`). Two `%C` fields for U+3042 and
  U+00E9 give `あé` (`format_characters`).
- The decimal and grouping separators of Swiss French with Latin digits
  (`fr_CH@numbers=latn`), recorded with their scalar values:
  `format_locale_swiss_french_separators`.
- The localized unsigned results match sign extension after narrowing, followed by
  interpretation as an unsigned 64-bit value. `format_locale_unsigned` records
  `18.446.744.073.414.584.320` for `%u` of `UInt32(4000000000)` in `de_DE`.
  `format_locale_unsigned_negative` records `18,446,744,073,709,551,615` for each of
  `%hhu`, `%hu` and `%u` of `Int32(-1)` in `en_US`. With a nil locale it records
  `255`, `65535` and `4294967295`, respectively. Against the toolchain's Foundation on
  Linux, which judges this area while `conformance/TARGET_AREAS.txt` does not list it, both
  probes FAIL (`tools/conform --filter Foundation/String/<name>`): `%u` there prints a signed
  value (`-294.967.296`, `-1`). The goldens are the simulator's and the probes stand; the
  difference is the toolchain's and says nothing about the Nashi target.
- Whether a localized number longer than 768 UTF-16 code units keeps the locale's separator or
  takes the printf text. Apple's
  [CFNumberFormatter.c](https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/CoreFoundation/CFNumberFormatter.c)
  moves such a result to a larger buffer and formats it again, and each probe asks for one in
  `de_DE`: `format_locale_long_precision`, `format_locale_long_width`.

Conversion with a supplementary combining mark between two marks
- Strict conversion gives nil for both receivers in each of the three encodings
  (`data_strict_composed_then_musical_mark_isoLatin1`,
  `data_strict_composed_then_musical_mark_windows1252` and
  `data_strict_composed_then_musical_mark_macRoman`). For decomposed é followed
  by U+1D185, U+0302 and `x`, lossy conversion gives [233, 63, 63, 120] in
  ISO Latin 1 and Windows-1252 and [142, 63, 63, 120] in Mac Roman for both
  `String` and `Substring` (`data_lossy_composed_then_musical_mark_isoLatin1`,
  `data_lossy_composed_then_musical_mark_windows1252` and
  `data_lossy_composed_then_musical_mark_macRoman`).

Shift JIS `data(using:allowLossyConversion:)` of half-width katakana with a combining mark
- `data_shift_jis_strict_halfwidth_mark_receivers` and
  `data_shift_jis_lossy_halfwidth_mark_receivers` convert U+FF76 U+3099, alone and before
  U+1F600, and U+FF8A U+309A before U+20BB7, on `String`, `Substring` and both generic
  `StringProtocol` calls. Strict conversion gives nil for every recorded call.
  Lossy conversion gives [63] for the marked katakana alone and [63, 63, 63]
  for each sample with a trailing supplementary scalar, across all four
  receiver forms. The vendored swift-foundation framework path passes the
  protocol overload for this encoding to `NSString`
  (`StringProtocol+Essentials.swift`).
- `data_shift_jis_lossy_repeated_halfwidth_mark_receivers` puts two or three of U+3099
  and U+309A, alike and mixed, after U+FF76 or U+FF8A and before an ASCII suffix, with one
  single-mark control, on the same four receiver forms. The marked half-width
  katakana and the entire run of combining voicing marks produce one byte, 63,
  and the ASCII text survives on both sides where present.

`rangeOfCharacter(from:options:range:)` from a trailing surrogate into a ZWJ grapheme
- From the trailing surrogate of the first grapheme to either side of the
  ZWJ in the next multiscalar grapheme, the set containing the first scalar
  returns 2..<4 for forward searches with or without anchoring and for
  unanchored backwards searches. It returns nil with backwards anchoring.
  Its inverse returns nil with forward anchoring. With backwards anchoring,
  its inverse selects the scalar before the ZWJ when the upper bound is
  before the ZWJ, and selects the ZWJ when that bound follows it.
  This holds with or without a letter between the graphemes
  (`rangeOfCharacter_surrogate_start_zwj_end_forward` and
  `rangeOfCharacter_surrogate_start_zwj_end_backwards`).

Set intersections with a supplementary lookahead under an explicit locale
- The anchored, case-insensitive intersection gives the same results in
  `en_US` and `tr_TR`. Positive lookaheads for the supplementary scalar
  and its other case match at 3..<4 when the upper bound splits or follows
  the pair, and return nil when it precedes the pair. Negative lookahead
  for the scalar and positive lookahead for the end match only when the
  bound precedes the pair. The lone-surrogate lookahead returns nil at all
  three bounds (`range_regex_set_intersection_split_lookahead_english` and
  `range_regex_set_intersection_split_lookahead_turkish`).

Swiss French separators with explicit Latin numbering or a region override
- With `fr-CH-u-nu-latn`, both separator properties return nil. The recorded
  integers have no grouping, the fixed and scientific fields have no
  radix, and the first scientific field uses lowercase e
  (`format_locale_grouping_swiss_latin_numbering`). With
  `fr-FR-u-rg-chzzzz`, the properties report a period and U+2019.
  The signed, unsigned and fixed fields use U+2019 for grouping, the fixed
  and scientific fields use a period for the radix, and all three scientific
  fields use uppercase E (`format_locale_grouping_swiss_region_override`).
  The two goldens distinguish explicit Latin numbering from a region override
  even though both use Latin digits.

Format symbols of each locale identifier
- The pages give no table of the separators, digits and exponent symbol a
  format string takes from a locale, and no rule generates them. Each probe
  here records, per identifier, `groupingSeparator`, `decimalSeparator`
  (the text `nil` for none) and the result of `%ld|%.1f|%e`.
- `format_locale_symbols_domain_1` through `format_locale_symbols_domain_6`
  cover one fixed list of 1034 identifiers with their default numbering: the
  value of `Locale.availableIdentifiers` in the Linux Swift 6.4.3 toolchain,
  sorted and written into the probes so that both platforms are asked the
  same questions. Identifiers only the simulator lists are not covered.
- `format_locale_symbols_explicit_latin` records nil separators, no grouping or
  radix, and lowercase e in the five samples whose ICU native numbering
  uses Latin digits. The Arabic, Persian and Bengali samples keep comma
  grouping, a period radix and uppercase E, with the grouping widths and sign
  marks shown in that golden. The default Bengali sample also formats with
  Latin digits (`format_locale_symbols_domain_1`), so the displayed default
  digits alone do not distinguish these cases.
- `format_locale_symbols_numbering_systems` records U+066C and U+066B for
  Arabic and extended Arabic numbering in the sampled locales. Devanagari and
  Thai numbering keep the default grouping and radix symbols in those same
  samples, including U+2019 and a period for Swiss French.
- `format_locale_symbols_region_override` records U+2019 and a period for
  German and Italian with a Swiss region override, but ASCII apostrophe and a
  period for English with the same override. The French override samples
  use U+202F and a comma. The English override to India gives 3-then-2 digit
  grouping, and the English override to Germany gives period grouping and
  a comma radix.
- In the default list, `format_locale_symbols_domain_3` records U+202F
  grouping and a comma radix for `ff_Latn_BF`, and a comma and period for
  `ff_Latn_GH`. `format_locale_symbols_domain_4` records 3-then-2 grouping in
  `kok_Deva_IN`. Under ADR-0156 the target takes
  every symbol and grouping width from the toolchain's ICU, not from the
  recorded list. A golden that ICU does not reproduce is a known gap
  ("Classification under ADR-0155").

Locale spelling, explicit numbering and grouping widths
- Both spellings in `format_locale_script_spellings_overrides` give identical
  recorded separators and fields. With the Swiss override, sr-Latn uses U+2019
  and a period for Latin numbering, and U+066C and U+066B for Arabic numbering.
  With the German override, zh-Hant with extended Arabic numbering uses U+066C
  and U+066B. With the Indian override, pa-Arab with Latin numbering uses a
  comma and period and groups the sampled integer in 3-then-2 widths.
- In `format_locale_default_non_latin_override`, explicit extended Arabic
  numbering preserves the recorded Persian fields and separators, with and
  without the Swiss region override. Explicit Myanmar numbering produces nil
  separators, Latin digits, no radix and lowercase e, with and without the
  German region override. Implicit Myanmar numbering uses Myanmar digits.
- In `format_locale_grouping_run_lengths`, four digits are grouped in en_US,
  hi_IN and kok_Deva_IN. In es_ES, pl_PL and pt_PT grouping starts at five
  digits in the recorded samples. The two Indian locales repeat secondary
  two-digit groups, and the other four repeat three-digit groups.
- With explicit Latin numbering and nil separators, the narrow unsigned fields
  print their truncated unsigned values and the signed fields keep their signs
  (`format_locale_explicit_latin_narrow`). The fixed fields honor the sampled
  zero and space padding before dropping the radix
  (`format_locale_explicit_latin_padding`). The radix also disappears for
  `%a` and `%A` with the sampled width, precision and sign flags
  (`format_locale_explicit_latin_hex_float`).

Trailing-surrogate lower bounds ending inside another grapheme
- In `rangeOfCharacter_surrogate_start_conjunct_end`,
  `rangeOfCharacter_surrogate_start_modifier_end` and
  `rangeOfCharacter_surrogate_start_supplementary_mark_end`, an explicit set
  containing the first scalar returns the whole pair in both unanchored
  directions and with forward anchoring. Its inverse gives nil under forward
  anchoring. Backwards anchoring checks the last complete scalar in the range,
  excluding the split upper pair in the modifier sample. Y8 covers the
  decomposed-letter cases where composition changes the following starter.

Shift JIS voicing marks
- `data_shift_jis_lossy_unvoiceable_halfwidth_mark_receivers` records one
  0x3F for the sampled half-width kana followed by one or more combining
  voicing marks, including bases with no corresponding voiced kana. The strict
  control returns nil for all receiver forms
  (`data_shift_jis_strict_unvoiceable_halfwidth_mark_receivers`).
- In `data_shift_jis_lossy_standalone_fullwidth_mark_receivers`, the sampled
  ASCII and full-width kana bases with a voicing mark run use one replacement
  byte and preserve the unmarked suffix. The mark-only String produces one
  replacement byte, and the slice from dropping its neighboring Characters
  emits no bytes.

Split bounds, Japanese marks, native numbering, lookbehind and folding
- In `rangeOfCharacter_surrogate_start_noncomposing_end`, the explicit set matches the BMP
  starter in either unanchored direction and never matches forward anchored. Its inverse
  matches the whole lower pair in forward searches. Backwards anchoring checks the last
  included scalar, giving the starter before the first mark and the mark before the second.
  An intervening grapheme does not change these results. In an unanchored backwards search
  the inverse can match that grapheme before reaching the pair.
- In `data_japanese_lossy_mark_boundaries`, a supplementary base followed by one voicing mark
  gives three `0x3F` bytes in lossy Shift JIS and Japanese EUC. Slices beginning with two or
  three voicing marks give two `0x3F` bytes followed by the ASCII suffix, if present. Strict
  Shift JIS returns nil for every sample.
- In `format_locale_native_numbering_fields`, Punjabi and Uzbek in Arabic script use extended
  Arabic-Indic digits, U+066C grouping, U+066B radix, and a localized scientific exponent.
  Hindi and Traditional Chinese use Devanagari and Han decimal digits respectively, with a
  period radix. Serbian Latin uses a period for grouping and a comma for the radix. The
  English, German and French samples with region overrides use Latin digits and a period
  radix. The German sample groups with U+2019 and the other two group with commas. Hexadecimal
  fields keep ASCII digits and use the same locale radix in the sampled floating-point fields.
- In `replacing_regex_lookbehind_before_lower_bound`, case-insensitive search and replacement
  both see lookbehind context before the lower bound when it lies in the receiver slice.
  Context in the base alone is invisible. The fixed, variable-length and negated samples
  record this with and without anchoring. Anchored replacement makes only the initial
  replacement in the positive samples. The swift-foundation search in `String+Comparison.swift`
  runs its regex on the bounded slice, while Nashi's ICU fallback can see receiver context.
- In `compare_locale_numeric_forced_fold_slices`, unequal digit values after folds preserve
  their relative order with and without `forcedOrdering`. The sampled equal-value digit
  sequences compare equal without `forcedOrdering`; with it the leading-zero, accent and
  expansion combinations produce nonzero results, reversed when the operands are swapped.
  X16 distinguishes the swift-foundation comparison from the CF collation path.

Bounds, mark runs and dotted I ordering
- In `data_japanese_lossy_long_leading_mark_runs`, both Shift JIS and Japanese EUC
  emit two question marks for the sampled runs of 4, 5, 7 and 12 leading
  voicing marks, whether the receiver is a String or a slice beginning after
  the removed starter. Both emit one question mark when the slice includes
  the ASCII starter and preserve the ASCII suffix where present. The
  standalone swift-foundation path delegates Japanese EUC to ICU
  (`StringProtocol+Essentials.swift`).
- In `range_regex_replacing_word_boundary_agreement`, the sampled nil-locale,
  case-insensitive searches and replacements see a word boundary at either
  edge of the bounded range, even where the receiver holds an adjacent letter.
  The corresponding non-boundary patterns do not match. The String and both
  slice forms agree with and without anchoring. Nashi uses a bounded
  Swift Regex search when possible, as in swift-foundation's
  `String+Comparison.swift`, and uses ICU's bounded region for replacement.
- In `rangeOfCharacter_surrogate_start_extended_grapheme_end`, forward searches
  for the pair alone match the whole pair, including under anchoring. Its
  inverse matches the next starter without anchoring and gives nil with
  forward anchoring. With the pair and starter in the set, a forward
  unanchored search matches the starter and an anchored search gives nil.
  The inverse of this mixed set matches the whole pair in both forward
  searches. Backwards anchoring checks the last included scalar.
- In `compare_locale_turkish_dotted_digit_slices`, the bounded comparisons
  give equality for every recorded pair with numeric, case-insensitive and
  diacritic-insensitive comparison. Adding forced ordering makes every pair
  unequal and reversing the operands reverses the result. The lowercase
  decomposed sample reverses its order between tr_TR and en_US. The other
  sampled pairs have the same order in both locales. The swift-foundation
  standalone comparison slices the receiver before passing it to the
  platform comparator (`StringProtocol+Stub.swift`). Nashi resumes collation
  within the bounded UTF-16 input as described in X16.

Mixed sets, starter mark runs, adjacent marks and width folding

- In `rangeOfCharacter_surrogate_start_plane_mixed_sets_grapheme_end`, the set
  containing the initial supplementary scalar matches it at UTF-16 offsets
  2..<4 in either direction without anchoring, even with other supplementary
  scalars in either tested plane. Adding a BMP member outside the search
  range removes the match. The inverse of that mixed set matches 2..<4
  going forward, including with anchoring, and the last BMP scalar in the
  range going backward. Both grapheme endings in the probe give this result.
- In `data_japanese_lossy_starter_mark_collapse`, Shift JIS and Japanese EUC
  record the same rules for String and the tested slices. Lossy conversion
  emits one replacement for the ASCII starter and its voicing mark run,
  and two for an unencodable Thai letter or snowman and its run. A preceding
  supplementary scalar adds two replacements when included in the receiver.
  Katakana KA followed by a combining voiced mark encodes as voiced GA.
  The tested run beginning with that mark and continuing with a semivoiced
  mark gives nil even in lossy mode. The tested run beginning with an
  uncomposable semivoiced mark gives one replacement for the kana and run
  in lossy mode. Strict conversion gives nil in the samples with an
  uncomposable pair, a trailing mark after a composed pair, or a
  supplementary prefix.
- In `range_regex_replacing_word_boundary_combining_adjacent`, U+0301 and
  U+200D give the same sampled results. When the lower bound excludes the
  scalar, search and replacement both find a word boundary at the start
  of the range. When it includes the scalar, unanchored nil-locale search
  finds a non-boundary before the letters. Explicit en_US search and
  both labeled replacements find a boundary there. Anchoring requires
  a match to start at the lower bound. With the scalar just beyond the
  upper bound, nil-locale search gives nil for both boundary patterns
  after the letters. Explicit-locale search and replacement find a boundary
  there.
- In `compare_locale_numeric_width_dotted_fold_slices`, the sampled equal-value
  digit runs allow comparison to continue to dotted I or the following
  expansion. With case, width and numeric options, İ after that run compares
  equal to plain i in tr_TR and sorts after it in en_US. Adding
  diacritic insensitivity makes them equal in both locales, while forced
  ordering puts dotted I after plain i with or without that option. The
  sampled sharp S expansion compares equal to its full-width spelling when the rest is
  equal. The sampled ligature compares equal to its expansion in en_US and
  sorts before it in tr_TR. The en_US sample with a larger second digit run
  orders by that run even when the first runs compare equal.

## Ended the process

The oracle's process ended in a probe of
`data(using: .isoLatin1, allowLossyConversion: true)`. The probe listed
`q\u{301}`, `e\u{301}`, `e\u{323}\u{301}` and `z\u{30C}` in that order.
The run gave no individual results. No precondition for the end is known.
It is bounded by the shorter probes below, which completed. Nashi therefore keeps the conversion rule under
“Not probed” (E6 and E19) without adding a trap.

The shorter probes `data_latin1_lossy_precomposed` and
`data_latin1_lossy_base_only` succeeded (E6). The separate ASCII conversion
also succeeded with combining marks (`data_ascii_lossy_latin_combining`).

## Not probed

A probe that ends the process gets no golden (PROMPT.md §7.2), and a probe may not depend on
the current locale (PROMPT.md §7.1), so these stay open; the implementation may do whatever the
documentation permits (PROMPT.md §3):

- For both `range(of:)` and `replacingOccurrences`, try `^a` on `Aa` with `regularExpression`,
  `caseInsensitive` and `anchored` together. Nashi applies both modifiers as described in [CmpOpt].
- Ranges outside the receiver, for which the `NSString` pages name a range exception.
- `padding` with an empty pad string when the result is longer, with a start index outside the
  pad string, or with a negative length.
- A format string with more specifiers than arguments, or with a specifier of the wrong kind
  for its argument.
- Floating-point specifiers in `init(format:_:)` and `init(format:arguments:)`: whether they
  read the current locale is exactly what the two pages disagree about, and the current locale
  is not an input a probe may use. All floating-point probes pass `locale:` explicitly.
- `addingPercentEncoding` returning `nil`: the page allows it, but no valid Swift string is
  known to cause it.
- `enumerateSubstrings` with `localized`, and mutation of the string during enumeration.
- `compare` and `range(of:)` with `Locale.current`.
- `NSString.EnumerationOptions.byCaretPositions` and `byDeletionClusters`: their raw values,
  and the substrings `enumerateSubstrings` gives with each for `"e\u{301}"`,
  `"\u{1F468}\u{200D}\u{1F469}"` and `"a\r\nb"`. Nashi does not implement them
  (`nashiUnimplemented`).

## Probes

Public probes cover the encoding tables (`shift_jis_*`, `euc_jp_*`, `windows_1252_*` and
`macOSRoman_*`) and byte count bounds (`maximumLengthOfBytes_every_encoding`). E6, E15 and E19
give the lossy conversion results.

The public set has 701 probes (495 when the area was first written; the later ones record
the encodings, transforms and percent sets the memo cites by name, locale-dependent casing,
comparison, search, number formatting, the input classes the holdout covered alone, and the
localized format conversions listed above).

On the item branch, `make conform FILTER=Foundation/String` reported **637/637 PASS** on the
Nashi target on 2026-12-12. Later that day,
`tools/conform --filter Foundation/String --results .build/StringLocaleCheck/results --no-write`
reported **667/667 PASS** for public probes run by ProbeHost on the Nashi target. On
2026-12-13, `tools/conform --filter Foundation/String --results .build/StringX23/results --no-write`
reported **672/672 PASS** for public probes run by ProbeHost on the Nashi target. Later on
2026-12-13, `tools/conform --filter Foundation/String --results .build/StringRebaseY4/results --no-write`
reported **684/684 PASS** for public probes run by ProbeHost on the Nashi target.
After rebasing onto `27161b9b6`, the run rebuilt Foundation, ProbeKit, the public
probes and ProbeHost with the worktree's existing target value type modules.
The twelve additions since the 672-probe run check the
six URL sets directly (Y4). The previous five additions cover CR LF
replacement and case expansions without a locale (X23). The preceding 30 additions
cover supplementary alphanumeric membership (Y5), Japanese EUC decoding (X13),
emoji modifiers (X14),
localized comparison (X16), Japanese conversions and Turkic folding on slices (X21),
and format fields (X17, X19, X20 and X22). All four runs came before the localized format probes
from `main` joined the set; the full set has not been judged together since.

After the E6, E16 and E19 follow-ups on 2026-12-13, the same public ProbeHost
and stage ran against a rebuilt Foundation with the worktree's target value types.
`tools/conform --filter Foundation/String --results .build/StringComposition/results --no-write`
reported **684/684 PASS**.

After rebasing onto `93d365c12`, ProbeKit, the public stage and ProbeHost
were rebuilt against the existing `.build/StringComposition` target frameworks.
`tools/conform --filter Foundation/String --results .build/StringFollowups/results --no-write`
reported **689/689 PASS** on 2026-12-13. The five additions cover Hangul
composition and decomposition (E16), lossy ASCII with combining marks and
lossy ISO Latin 1 with plain and precomposed letters (E6).

After the regex option guards were restored in `d2aea7aed`,
`make conform FILTER=Foundation/String` reported **689/689 PASS** on the Nashi target.

After the public combination probes were added and `punctuationCharacters` was
implemented (Y6), the same command reported **858/858 PASS** on the Nashi target.

After the additional punctuation membership and regex range probes were added,
`make conform FILTER=Foundation/String` reported **880/880 PASS** on the Nashi target.

With the next public combination probes and the Swiss French grouping correction (X4),
the same command exited 0 and reported **901/901 PASS** on the Nashi target.

With the receiver, range and locale changes in Y7–Y9, the same command
exited 0 and reported **908/908 PASS** on the Nashi target. After the plane 1
letter exclusions, split-surrogate bounds and protocol non-lossy ASCII changes
(Y5, Y10–Y11), it exited 0 with **922/922 PASS** on the Nashi target.
With the oracle goldens for Y15–Y17, the same command exited 0 with
**933/933 PASS** on the Nashi target. With the five additional slice search
and byte-count goldens in `3d03ed4e3`, the same command exited 0 and reported
**938/938 PASS** on the Nashi target. With the two anchored regex folding
probes and the search change in Y18, the same command exited 0 and reported
**940/940 PASS** on the Nashi target.
After the regex folding, locale and option probes in `44d7aee82` and the
regex option handling change in `587343a7f`, the same command exited 0 and
reported **950/950 PASS** on the Nashi target.

With the split-grapheme and lookbehind probes in `f23c4bfee` and the
regex search change in `ef6c616fd`, the same command exited 0 and reported
**952/952 PASS** on the Nashi target.
With the later regex bounds and set-intersection goldens, the same command
exited 0 and reported **956/956 PASS** on the Nashi target.

With the Swiss French symbols, split-surrogate range changes, and later
public combination goldens, `make conform FILTER=Foundation/String` exited 0
and reported **1002/1002 PASS** on the Nashi target.

With the locale-symbol data, split-surrogate search and lossy Shift JIS
changes above, `make conform FILTER=Foundation/String` exited 0 and reported
**1028/1028 PASS** on the Nashi target. That includes the 26 String probes
listed under the toolchain Foundation baseline in `docs/known-gaps.md`.

With the explicit numbering, Shift JIS voicing and character range changes
above, `make conform FILTER=Foundation/String` exited 0 and reported
**1040/1040 PASS** on the Nashi target.

With the five later oracle answers and the split-bound and leading-voicing-mark
changes, `make conform FILTER=Foundation/String` exited 0 and reported
**1045/1045 PASS** on the Nashi target.

With the extended grapheme bounds and Japanese EUC voicing changes,
`make conform FILTER=Foundation/String` exited 0 and reported
**1049/1049 PASS** on the Nashi target.

With the Japanese starter and voicing conversion change and all four new
combination goldens, `make conform FILTER=Foundation/String` exited 0 and
reported **1053/1053 PASS** on the Nashi target.

With the mixed character-set and regex replacement bounds changes,
`make conform FILTER=Foundation/String` exited 0 and reported
**1058/1058 PASS** on the Nashi target.

The target run after the switch to ICU and the vendored algorithms reported
**917/1063 PASS (146 FAIL)**. All 477 probes on the branch’s public passing list
for this area passed. [Known gaps](../../known-gaps.md#foundationstring) lists
each of the 146 enabled failures by member and kind of text difference.

The String change adds no whole-domain oracle tables. Japanese legacy encodings
share the ICU decoder used by property lists, and locale separators and grouping
widths come from the ICU number formatter. Unlocalized comparison and search
call the vendored swift-foundation algorithms. The String API supplies ranges
and options to those algorithms and uses the shared Core Foundation text
helpers and ICU for localized comparison and search.
`replacingOccurrences(of:with:options:range:)` shares the `NSString` replacement
implementation for non-regex searches, including `.literal`. The Swift wrapper
converts the requested range to UTF-16 offsets in the receiver.

Percent encoding and decoding use the vendored `URLEncoder` operations and
`URLComponentAllowedMask`. The StringProtocol adapter selects the path or host
operation for those predefined sets and builds an ASCII mask for a custom set.
Line and paragraph enumeration use the vendored `_lineBounds` and
`_paragraphBounds` on the requested slice and report its ranges in the receiver.

Main at `bd9328b78ae2` lists 496 protected String probes. The item branch has
byte-identical sources and goldens for 477. The comparator judged all 19
additional main fixtures as PASS against the Nashi target after the star-width
fix, using main's original sources and goldens. The flow verifies the holdout.

Every one of the 41 entries has one compile
probe (`compile_*`, PROMPT.md §7.5 item 2; `api-docs` names it under `compileProbe`). A member
of `StringProtocol` is bound to a function type or key path on `String` and on `Substring`,
with a `Substring` argument where the declaration is generic over the argument, which only a
declaration on the protocol with that generic parameter accepts; a member with default
arguments is also called without them. Each of the 35 members and initializers has at least
three behavior probes (normal, boundary, interaction with another API such as `Substring`,
`CharacterSet`, `Data`, or `Locale`). The six type entries have only their compile probe.

The holdout repeats the groups of the public set with other inputs: every holdout probe has a
public probe of the same member and the same kind of case. It also holds two compile probes
that use several members together.

Conventions of the probes:

- A compile probe records at least one value because a probe that records nothing stops the run.
- Text outside ASCII is usually written with `\u{...}` escapes, and results whose normalization form or
  code points matter are recorded as the list of their scalar values in hexadecimal, so that
  neither the source file nor the JSON document can change the form.
- A `Range<String.Index>` is recorded as its two UTF-16 offsets in the whole string, `nil` as
  JSON null; `Data` as a list of byte values; a `ComparisonResult` as its raw value.
- Locales are always given by identifier (`en_US_POSIX`, `en_US`, `de_DE`, `fr_FR`, `sv_SE`,
  `tr_TR`, `ar_EG`, and a few more in the holdout) or as `nil`; no probe reads the current
  locale, the time zone, the clock, or the file system.

## Declarations

### Linux baseline

Before the move to the target, this was a baseline area (PROMPT.md §7.6). With no
`Foundation` target in `Package.swift`, the probes judged the Linux toolchain's Foundation.
The oracle's build checks the names and types in the compile probes.

The 26 String failures in the 2026-11-25 baseline in `docs/known-gaps.md` were on the
toolchain's Foundation. The target run under “Probes” includes all 26 cases with
`Foundation/String` listed in `conformance/TARGET_AREAS.txt`.

### The target (item `Foundation/String`, 2026-12-08)

On the target, `Foundation` is Nashi's module, which exports swift-foundation (ADR-0041,
`ThirdParty/swift-foundation`, tag swift-6.4.3-RELEASE, Apple's official OSS) built without
`FOUNDATION_FRAMEWORK` and without `FOUNDATION_ICU_STRING_COMPARE`
(`Sources/ObjCRuntime/build-frameworks`, the options it passes). What each of the 84 entries (and the 11 added later, above)
resolves to there:

- From swift-foundation, read in its sources and not declared again (a second declaration would
  make a call ambiguous): `StringProtocol.capitalized`, `data(using:allowLossyConversion:)` (also
  on `String` itself, from iOS 18), `components(separatedBy:)` with a string, `lineRange(for:)`,
  `paragraphRange(for:)` (`FoundationEssentials/String/StringProtocol+Essentials.swift`);
  `String.init(data:encoding:)`, `init(bytes:encoding:)` (`String+IO.swift`); `String.Encoding`
  (`String+Encoding.swift`); `String.CompareOptions` (`String+Essentials.swift`), where it is a
  struct and not the typealias of [S]; `NSString.CompareOptions` is Nashi's alias of it
  (`Foundation/NSString`, K3 of that memo). The members of `rangeOfCharacter`,
  `addingPercentEncoding`, `removingPercentEncoding` and the `CompareOptions` alias in those
  files are behind `FOUNDATION_FRAMEWORK`, and the public `compare(_:options:range:locale:)` of
  `StringProtocol+Stub.swift` behind `FOUNDATION_ICU_STRING_COMPARE`; they are not built.
- Already Nashi's: `init(format:_:)` and `init(format:arguments:)`
  (`Sources/Foundation/Bridge/StringFormat.swift`), and `CharacterSet` with `init()`,
  `init(charactersIn:)`, `whitespaces`, `whitespacesAndNewlines`, `decimalDigits`, `letters`
  (`Foundation/NSString`, D74 of that memo). Canonical decomposition
  (`decomposedStringWithCanonicalMapping`) comes from
  `ThirdParty/swift-foundation/Sources/Foundation/StringNormalization.swift` (Foundation/URL, N-E).
- Declared and implemented by this item (`Sources/Foundation/String/StringProtocolMembers.swift`,
  `CharacterSet.swift`, `CFStringMembers.swift` and `StringPercentEncoding.swift`):
  - on `StringProtocol`: `components(separatedBy:)` with a `CharacterSet`,
    `trimmingCharacters(in:)`, `replacingCharacters(in:with:)`,
    `rangeOfCharacter(from:options:range:)`, `padding(toLength:withPad:startingAt:)`,
    `addingPercentEncoding(withAllowedCharacters:)`, `removingPercentEncoding`,
    `caseInsensitiveCompare(_:)`, `compare(_:options:range:locale:)`,
    `commonPrefix(with:options:)`, `folding(options:locale:)`, `lengthOfBytes(using:)`,
    `maximumLengthOfBytes(using:)`, `canBeConverted(to:)`, `appending(_:)`,
    `enumerateLines(invoking:)`, the other three normalization properties,
    `enumerateSubstrings(in:options:_:)`, `applyingTransform(_:reverse:)`;
  - on `String`: `init(format:locale:_:)`, `init(format:locale:arguments:)`;
  - `NSString.EnumerationOptions`, a struct conforming to `OptionSet`, `Sendable` and
    `BitwiseCopyable` (with them `Equatable`, `RawRepresentable`, `SetAlgebra`,
    `ExpressibleByArrayLiteral`, `SendableMetatype`, as [EnumOpt] lists), `@frozen` as an
    imported C option set is (a resilient struct that states `BitwiseCopyable` makes the
    compiler of a client fail), with a stored `rawValue: UInt`, `init(rawValue:)` and the eight
    constants of [EnumOpt]; and the alias `String.EnumerationOptions` of it. The page of each
    constant gives iOS 2.0 and no value (E1 below).
    Completed 2026-12-14 from [EnumOpt] (its JSON form, then each member's page at
    `https://developer.apple.com/documentation/foundation/nsstring/enumerationoptions/<name in lowercase>`,
    one request a second): the page lists ten more members. Seven are the generic option-set
    operations of the standard library, listed with this type as their receiver:
    `init(_:)` from a sequence of options, `contains(_:)`, `formIntersection(_:)`,
    `formSymmetricDifference(_:)`, `formUnion(_:)`, `insert(_:)`, `isSubset(of:)` and
    `remove(_:)` (iOS 2.0). `OptionSet` and `SetAlgebra` already give them, so Nashi declares
    none of them again. The other two are constants of iOS 14.0 (macOS 11.0, watchOS 7.0):
    `byCaretPositions` and `byDeletionClusters`. The page of each names the unit it enumerates
    (positions a caret can take, and clusters one delete removes) but gives no raw value.
    They are declared in `StringProtocolMembers.swift` with `nashiUnimplemented` bodies.
    Unspecified: confirm with a probe: the raw value of each of the two constants, and which
    substrings `enumerateSubstrings` passes with each. A probe of the raw values tells them
    apart from the eight [EnumOpt] constants and from each other. A probe of the substrings of
    a text with a combining mark, an emoji ZWJ sequence and CR LF tells caret units apart from
    deletion units and from composed character sequences. No probe exists, and this item adds
    none (see "Not probed").
  - on `StringProtocol` also `range(of:options:range:locale:)` and
    `replacingOccurrences(of:with:options:range:)`, which `Bridge/StringMembers.swift` held
    without options before.
  - `StringTransform`, a struct conforming to `Hashable`, `RawRepresentable` and `Sendable`,
    with a stored `rawValue: String`, `init(_:)`, `init(rawValue:)` (both iOS 2.0, no
    description) and the eight constants the probes use: `stripDiacritics`,
    `stripCombiningMarks`, `toLatin`, `toXMLHex`, `toUnicodeName`, `latinToKatakana`,
    `hiraganaToKatakana`, `fullwidthToHalfwidth` (iOS 9.0; each page names the Core Foundation
    transform constant it equals, and those of `toXMLHex`, `latinToKatakana`,
    `hiraganaToKatakana` and `fullwidthToHalfwidth` say the transform can be reversed). The
    pages declare the constants as `static let`; Nashi declares them as read-only static
    properties, which a client uses the same way. The other eight constants of [ST]
    (`latinToArabic`, `latinToCyrillic`, `latinToGreek`, `latinToHangul`, `latinToHebrew`,
    `latinToHiragana`, `latinToThai`, `mandarinToLatin`; iOS 9.0, each page at
    `https://developer.apple.com/documentation/foundation/stringtransform/<name in lowercase>`,
    fetched 2026-12-08) are declared the same way, with the raw value and ICU identifier of
    their Core Foundation constant in `__CFStringTransformNameMap` (the raw values the oracle
    records, Y2). [ST], fetched 2026-12-08,
    lists sixteen constants; it has no `toNumericName`, and its page
    `.../stringtransform/tonumericname` does not exist, so Nashi does not declare it.
  - on `CharacterSet`: `urlQueryAllowed`, `urlPathAllowed`, `urlUserAllowed`,
    `urlPasswordAllowed`, `urlHostAllowed`, `urlFragmentAllowed`, `alphanumerics`, `newlines`
    (static), `inverted` and `contains(_:)` (iOS 8.0).
    `punctuationCharacters` (static, iOS 8.0; page
    `https://developer.apple.com/documentation/foundation/characterset/punctuationcharacters`,
    fetched 2026-12-13 in its JSON form, since the HTML rendering came back empty), which the
    page describes as the characters of Unicode general category P* (Pc, Pd, Ps, Pe, Pi, Pf,
    Po); Y6 records what the oracle answers. Pages, fetched 2026-12-08, each at
    `https://developer.apple.com/documentation/foundation/characterset/<name in lowercase>`:
    the six URL sets are the characters a URL allows in the query, path, user, password, host
    and fragment component. The page gives L*, M* and N* for `alphanumerics`, but the
    simulator excludes the Todhri letters and Tangut ideographs (Y5). `newlines`
    is the newline characters (the page's list of them did not survive the page's rendering);
    `inverted` is a copy holding every character the receiver does not; `contains(_:)` tells
    whether the set holds a scalar.

Pages fetched 2026-12-08 for the declarations above, one per request:
`https://developer.apple.com/documentation/foundation/nsstring/enumerationoptions` and each of
its constants and `init(rawValue:)`; `https://developer.apple.com/documentation/foundation/stringtransform`,
its `init(_:)`, `init(rawValue:)` and the eight constants; `https://developer.apple.com/documentation/foundation/characterset`
and the ten members. `StringTransform.rawValue` and `NSString.EnumerationOptions.rawValue` have
no page of their own; api-docs cites the requirement of `RawRepresentable`.

How the target's members work (2026-12-08). Each member works on the UTF-16 code units of the
receiver, and its indexes are UTF-16 offsets from the receiver's start, as Apple's overlay of
the string class has it (swiftlang/swift, `stdlib/public/Darwin/Foundation/NSStringAPI.swift`,
release 5.4); `THIRD_PARTY_NOTICES.md` records the sources. The shared comparison code,
`CFStringMembers.swift` and `StringICU.swift` live under `ThirdParty/swift-corelibs-foundation/Sources/Foundation/`.
The unlocalized comparison and percent-encoding files live under `ThirdParty/swift-foundation/Sources/Foundation/`.

- The string class shares the engines for `components(separatedBy:)` with a set,
  `trimmingCharacters(in:)` and `replacingCharacters(in:with:)`. Splitting uses the Swift
  sets' categories, while trimming uses the string class's membership rules as recorded
  by `trimming_unicode_spaces`. `rangeOfCharacter` searches the
  sliced Unicode scalar view as in swift-foundation's `StringProtocol+Essentials.swift`
  and calls the vendored Unicode scalar view helper in `String+Comparison.swift`.
  The string class also supplies the engines for
  `commonPrefix(with:options:)` (composed character sequences, or
  Unicode scalars with `literal`), `folding` (CFStringFold: the clusters folded with only the
  case, diacritic and width options), `replacingOccurrences` without `regularExpression`, and
  `compare` and `range(of:)` with a locale.
- swift-foundation's comparison and search (`Substring._unlocalizedCompare(other:options:)`
  and `Substring._range(of:options:)` in `String+Comparison.swift`): `compare` and
  `range(of:)` without a locale. `caseInsensitiveCompare(_:)` calls `compare` with
  `.caseInsensitive`. Foundation supplies the width, decomposition and case-folding
  operations those helpers need. The string class's order contradicts two goldens and its
  search two more, which this order and search give: `compare_locale` (`noLocale`: `"\u{E4}"`
  after `"z"`), `compare_non_bmp` (`literalEmojiVsBMP`: U+1F600 after U+FF5E), and
  `range_partial_grapheme` (`markOnly` null), `range_zwj_sequence` (`firstPerson` null).
- ICU (`StringICU.swift`, linked from `_FoundationICU`): `applyingTransform` (each constant's
  raw value is its Core Foundation constant name and stands for the ICU identifier of
  `__CFStringTransformNameMap`), word and sentence pieces of `enumerateSubstrings`, the
  collator of a comparison with a locale (`__CompareTextDefault`), regex search and replacement,
  and NFC and NFKD over the entire string. NFKC uses ICU within canonical segments,
  preserving the Core Foundation behavior recorded by `precomposedCompatibility_voiced_kana`
  and `normalization_idempotent`. Localized formatting uses the vendored
  `CFStringLocalizedFormat.swift` and the ICU formatter's locale data.
- Encodings: swift-foundation shares data conversion across String and
  StringProtocol receivers. The single-byte conversion on the target retries
  a failed strict conversion with ICU canonical composition. The byte-count
  and convertibility queries use that same conversion. The simulator's ISO
  Latin 1 queries accept `"e\u{301}"` and count one byte
  (`canBeConverted_decomposed`, `lengthOfBytes_decomposed`). E19 records the
  same result for Mac Roman. Lossy ISO Latin 1 and Mac Roman substitute `?` for
  unrepresentable UTF-16 units after composition. Windows-1252 uses ICU for
  its byte mapping and substitutes one `?` per unrepresentable UTF-16 unit
  (`data_lossy_windows_1252`). Lossy ASCII preserves the scalar substitutions recorded
  by `data_ascii_lossy_decomposed` and `data_ascii_lossy_non_bmp`.
  For non-lossy ASCII, the simulator reports `"\u{3042}\u{1F600}"` as convertible
  (`canBeConverted_non_lossy_ascii`). A separate receiver probe records a byte
  count of 25 for a mixed string whose concrete `String.data(using:)` returns
  nil with strict conversion (`lengthOfBytes_non_lossy_ascii_receivers`). The
  queries use the Core Foundation escape representation described in X2.
  Swift-foundation supplies Mac OS Roman and dispatches Japanese EUC through
  its ICU hooks. The pinned sources leave those hooks without replacements on
  the target, so Nashi connects them to the toolchain's ICU through `StringConversion`.
  The Core Foundation encoding hooks use the same bridge for Windows Latin 1 and Shift JIS. The byte queries for these four encodings
  use strict `data(using:allowLossyConversion:)`. The strict ICU decoder used by the
  Core Foundation hooks is shared with `PropertyListText.swift` (ADR-0134). Windows Latin 1 uses ICU's `windows-1252` converter in both directions.
  The bridge rejects ICU's C1 control mappings for unassigned bytes
  (`windows_1252_decode_single_bytes`). Lossy encoding substitutes for the undefined controls
  sampled by `data_lossy_windows_1252`.
  ICU reports maximum widths of two bytes for Shift JIS and three for Japanese EUC.
  E13 to E15 record Japanese EUC samples of ASCII, JIS X 0201 kana and JIS X 0208,
  and a rejected sequence beginning with 0x8F. Differences are listed
  in [known gaps](../../known-gaps.md#foundationstring).
- `String` conforms to `CVarArg` by the string object it bridges to, autoreleased.

Answered by the oracle run (public goldens), as the implementation uses them:

- E1. `NSString.EnumerationOptions` raw values: those of swift-corelibs-foundation
  `Sources/Foundation/NSString.swift` (by lines 0, paragraphs 1, composed sequences 2, words 3,
  sentences 4, reverse 1 << 8, substring not required 1 << 9, localized 1 << 10), which the
  oracle records (Y1: `enumerationOptions_raw_values`, `enumerationOptions_raw_empty`,
  `enumerationOptions_raw_combination`). So `[]` is by lines: `enumerateSubstrings_no_options` records two lines,
  and `enumerateSubstrings_default_options` one call with the line `"b c"`; the Swift page's
  "once with the range" is the by-lines piece of a text without a terminator.
  `compile_option_typealiases_other_members` compiles with both namespaces in use alongside
  `String.Encoding.utf16` and `StringTransform.toLatin`. It records 68 for `[.numeric, .backwards]`
  and 516 for `[.bySentences, .substringNotRequired]`.
- E2. Pieces are found in the text of the range alone, and the enclosing range of the first
  piece starts at the range's start, of a word ends at the next word
  (`enumerateSubstrings_range`, `_range_cuts_word`, `_words_enclosing`, `_paragraphs_range`,
  `_closed_range`); `reverse` gives the forward pieces backwards with the same enclosing ranges
  (`enumerateSubstrings_reverse_words`); a sentence keeps its trailing space
  (`enumerateSubstrings_sentences`); CR LF is two composed character sequences
  (`enumerateSubstrings_composed_characters`); words are ICU's words, numbers and `a_b` included
  (`enumerateSubstrings_words_apostrophe_hyphen`).
  - In `enumerateSubstrings_words_punctuation_other` the words are `one`, `two`, `three` and
    `four`. The enclosing ranges are `0..<7`, `7..<13`, `13..<23` and `23..<28`. The first includes
    the opening bracket, the second includes the quote before `three` and the third includes
    the hyphen before `four`.
  - The sentence and enclosing ranges coincide. Both include the full runs of one, two and
    three spaces after `!`, `?` and `.` respectively (`enumerateSubstrings_sentences_exclaim`)
    and the newline after `?` (`enumerateSubstrings_sentences_blank_runs`).
  - Setting `stop` in reverse order ends enumeration with that call. The first sentence
    alone is `"Three."` and the first two words are `"Three"` and `"Two"`
    (`enumerateSubstrings_stop_reverse_sentences`).
- E3. With `regularExpression`, `range(of:)` ignores `backwards` (`range_regex_backwards`
  returns the first match) and finds an empty match (`range_regex_empty_match`).
  `replacingOccurrences` replaces every empty match
  (`replacing_regex_empty_match`), with `anchored` replaces only matches that follow on from the
  start (`replacing_regex_anchored`), leaves the string as it is for a pattern ICU refuses
  (`replacing_regex_invalid_pattern`), and reads `$n` in the template
  (`replacing_regex_template`).
- E4. `urlPathAllowed` holds `;` (`percent_add_path`), as swift-foundation's mask says and
  `kURLPathAllowedCharacters` of `CFURLComponents_URIParser.c` does not: the simulator follows
  swift-foundation. Nashi uses its masks for encoding all six components (Y4).
  The path set's mask allows `:`, but a lone `:` becomes `%3A`
  (`percent_path_colon_without_slash`). Nashi takes the rule of
  `URLEncoder.percentEncode(path:)` in swift-foundation `URLEncoder.swift`, which escapes every
  `:` before the first `/` and writes the rest by the mask. The host set, for a string that
  starts with `[` and ends with `]`, keeps the two brackets and writes what is between them by
  the user set and `:` (`percentEncode(host:)`, `hostIPvFuture` of `URLParser.swift`). The oracle
  confirms both rules (formerly X11). `a:b/c:d` becomes `a%3Ab/c:d`, `a/b:c` stays unchanged
  and `a:b:c` becomes `a%3Ab%3Ac` (`percent_path_colon_before_slash`,
  `percent_path_colon_after_slash`, `percent_path_colon_without_slash`). The host set keeps
  `[::1]`, turns `[[x]]` into `[%5Bx%5D]` and turns `a[::1]` into `a%5B%3A%3A1%5D`.
  An unmatched opening bracket gives `%5B%3A%3A1` for `[::1`
  (`percent_host_bracketed`, `percent_host_brackets_unpaired`).
- E5. `precomposedStringWithCompatibilityMapping` does not compose U+FF76 U+FF9E to U+30AC and
  is not idempotent (`precomposedCompatibility_voiced_kana`, `normalization_idempotent`).
- E6. Lossy ISO Latin 1 writes `?` for U+0159 and U+4E2D (`data_iso_latin1_lossy`), U+0416
  and U+FB01 (`data_isoLatin1_lossy_cyrillic_ligature`). In `data_latin1_lossy_other`
  `"\u{153}x\u{2122}\u{E9}"` gives bytes [63, 120, 63, 233], preserving the encodable
  characters and substituting once each for U+0153 and U+2122. Strict conversion of
  `"\u{153}x"` returns nil. Lossy ISO Latin 1 writes 71 for q and 65 7A for ez
  (`data_latin1_lossy_base_only`, hex), E9 for é and FC 78 for üx
  (`data_latin1_lossy_precomposed`). Windows Latin 1 also writes `?` for the unencodable BMP
  characters and two for the emoji (`data_lossy_windows_1252`). See E15 for Japanese encodings.
- E7. With `tr_TR`, capital I folds to dotless small i and a case-insensitive search for U+0131
  finds the I at UTF-16 offset 1 of `"DIYARBAKIR"`; with `en_US` and without a locale it does neither
  (`folding_locale_turkish`, `range_locale_turkish`). See E18 for other language codes.
  Both ä and å sort after z with no locale or with `sv_SE`, and before z with `en_US`
  (`compare_locale_swedish_a_umlaut`, `compare_locale_swedish_a_ring`). With `de_DE`,
  ä sorts before z (`compare_locale`).
- E8. A format with a locale groups the integer digits and uses the locale's digits and
  separators (`format_locale_integer_grouping`, `format_locale_digits`,
  `format_locale_decimal_separator`), and `%@` of a number uses the locale
  (`format_locale_object_number`). With `de_DE`, both the argument array and the
  variadic initializer give `0,50|12` for `%.2f|%d` with 0.5 and 12
  (`format_locale_arguments_matches_variadic`).
  - For 1234.5 with `%.2f`, `en_US_POSIX` gives `1234.50`, `de_DE` gives `1.234,50`
    and `fr_FR` groups with U+202F before `234,50` (`format_locale_decimal_separator`).
    The same field in `sv_SE` groups with U+00A0. In `es_ES`, 0.5 with `%.3f`
    gives `0,500` (`format_locale_other_separators_public`).
  - For 9876543 with `%ld`, `de_AT` gives `9.876.543` and `en_IN` gives `98,76,543`
    (`format_locale_other_separators_public`).
- E9. With `reverse: false`, `stripDiacritics` maps `café Zoë` to `cafe Zoe`
  (`applyingTransform_stripDiacritics_basic`), `toXMLHex` maps `aé` to `a&#xE9;`
  (`applyingTransform_toXMLHex_basic`) and `fullwidthToHalfwidth` maps `ＡＢＣ１２３`
  to `ABC123` (`applyingTransform_fullwidthToHalfwidth_basic`). With `reverse: true`,
  `hiraganaToKatakana` maps `カタカナ` to `かたかな` (`applyingTransform_hiraganaToKatakana_reverse`).
  This agrees with the reverse scalar sequence in `transform_hiragana_to_katakana`, where
  the forward call comes first. Nashi initializes the ICU registry before opening a
  transliterator because the toolchain's ICU can refuse a first reverse call otherwise.
- E10. (first listed as X3) `caseInsensitiveCompare(_:)`, `commonPrefix(with:options:)` and
  `replacingOccurrences` without `regularExpression` use the string class's engines, `compare` and `range(of:)` without
  a locale swift-foundation's; a probe recording `"\u{E4}".caseInsensitiveCompare("z")` and
  `"e\u{301}x".replacingOccurrences(of: "\u{301}", with: "-")` tells which engine each uses.
  Oracle answers: `"\u{E4}".caseInsensitiveCompare("z")` is `-1` and the reverse `1`
  (`caseInsensitiveCompare_umlaut_before_z`); `"e\u{301}".caseInsensitiveCompare("E")` is `1`
  and the reverse `-1` (`caseInsensitiveCompare_partial_grapheme`);
  `"e\u{301}x".commonPrefix(with: "E\u{302}y", options: .caseInsensitive)` is empty
  (`commonPrefix_partial_grapheme_case_insensitive`); `"e\u{301}x".replacingOccurrences(of:
  "\u{301}", with: "-")` is `e - x` (`replacing_lone_mark_target`); replacing U+1F468 in
  U+1F468 U+200D U+1F469 gives `- U+200D U+1F469` (`replacing_zwj_sequence_part`); replacing
  `"e\u{301}"` in `"a\u{E9}b"` gives `a - b` (`replacing_canonical_equivalent`);
  `"e\u{301}".compare("e")` is `1` and the reverse `-1` (`compare_partial_grapheme_receiver`);
  `"\u{E4}".compare("z")` is `1` and the reverse `-1` (`compare_umlaut_no_locale`). Nashi's
  engines named above give the same answers, so it keeps them.
- E11. (first listed as X9) `%u` (and `%hu`, `%hhu`, `%lu`) with a locale:
  `__CFStringAppendFormatCore` of `CFString.c` reads every integer argument as signed and hands the signed 64-bit value to the
  number formatter; without a locale `%u` stays the C library's unsigned conversion
  (`format_32_bit_limits`).
  Oracle answers: the simulator contradicts the signed reading. With `en_US`, `%u` of
  `-1 as Int32` and `%lu` of `UInt.max` are both written `18,446,744,073,709,551,615`, grouped
  by the locale; `%u` of `7 as Int32` is `7`; without a locale `%u` of `-1 as Int32` is
  `4294967295` (the cases now in `format_locale_unsigned_negative_and_max`).
  For `-1 as Int32`, the simulator writes `18,446,744,073,709,551,615` for each
  of `%hhu`, `%hu` and `%u` with `en_US`. With a nil locale the same fields
  write `255`, `65535` and `4294967295` respectively
  (`format_locale_unsigned_negative`).
  With `en_US`, both `%hu` and `%hhu` write `-1` as `18,446,744,073,709,551,615` and
  `-2` as `18,446,744,073,709,551,614`. With arguments 65537 and 257 respectively they
  write `1 1` (all arguments `Int32`, `format_locale_short_unsigned`). Nashi truncates
  to the modifier's width, sign-extends to 64 bits and formats those bits as unsigned.
- E12. (first listed as X10) `maximumLengthOfBytes(using:)` for Shift JIS and Windows Latin 1:
  Nashi first took the length in UTF-16 code units, the default of
  `CFStringGetMaximumSizeForEncoding` in `CFString.c`.
  Oracle answers: the simulator contradicts that for Shift JIS. It is twice the UTF-16 length
  for Shift JIS (`"\u{3042}a"` gives 4, `"abc"` 6) and the UTF-16 length for Windows Latin 1
  (`"\u{3042}a"` gives 2) (`maximumLengthOfBytes_shift_jis`). Nashi uses ICU's converter
  widths for these encodings.
- E13. `canBeConverted(to: .japaneseEUC)`: Oracle answers: true for `"\u{3042}\u{30AB}"`
  (JIS X 0208 kana), U+03B1 (JIS X 0208 Greek) and `"abc"`, false for U+00E9
  (`canBeConverted_euc_jp_kana`). U+30A2 and `"abc"` are convertible, U+1F600 is not
  (`canBeConverted_japanese_euc_other`). U+00E9 is the tested JIS X 0212 example.
  E14 records convertible samples in code set 2 (JIS X 0201 kana, byte 0x8E).
  The target takes its repertoire from ICU's EUC-JP converter.

- E14. (first listed as X12) Japanese EUC beyond E13: Oracle answers: U+FF71 alone and
  `"\u{FF71}\u{FF72}\u{FF73}"` can be converted, as can U+30A2
  (`canBeConverted_euc_jp_halfwidth_kana`); `Data([0x8F, 0xAB, 0xB1])` reads as nil, while
  `A4 A2` reads as U+3042 and `8E B1` as U+FF71 (`init_data_euc_jp_code_set_3`);
  `maximumLengthOfBytes(using: .japaneseEUC)` is 6 for `"\u{3042}a"`, 9 for `"abc"` and 0 for
  `""` (`maximumLengthOfBytes_euc_jp`), three times the UTF-16 length, where the simulator
  contradicts the default of 1 of `CFStringGetMaximumSizeForEncoding`. The target uses
  the ICU converter's three-byte maximum and its own code-set mappings. The code-set
  differences are listed in [known gaps](../../known-gaps.md#foundationstring).
- E15. Shift JIS and Japanese EUC. The oracle recorded all single bytes
  (`shift_jis_decode_single_bytes`, `euc_jp_decode_single_bytes`) and all 65,536 ordered byte
  pairs per encoding (`shift_jis_decode_pairs_full_*`, `euc_jp_decode_pairs_full_*`). In both
  encodings, if the first byte decodes alone, the result is the two individual characters
  when the second byte also decodes alone, and nil otherwise. For other first bytes, a pair
  gives one scalar or nil.
  - Shift JIS has 191 single bytes and 9,864 pairs that give one scalar. All those pairs
    fall within the rows and columns of `shift_jis_decode_pairs_lead_81_9f` and
    `shift_jis_decode_pairs_lead_e0_fc`.
  - Japanese EUC has 128 single bytes (ASCII) and 14,786 pairs that give one scalar.
    For leads 0xA1 through 0xFE, setting or clearing the high bit of the trail leaves the
    result unchanged, including nil. The 7,137 mappings of `euc_jp_decode_pairs_lead_a1_cf`
    and `euc_jp_decode_pairs_lead_d0_fe` each occur twice. Lead 0x8E gives U+FEC0 plus
    the unsigned trail byte over the entire range 0x00 through 0xFF
    (`euc_jp_decode_pairs_full_80_9f`, extending `euc_jp_decode_pairs_lead_8e`).
    Lead 0xA0 gives U+00A9 for every trail (`euc_jp_decode_pairs_full_a0_bf`).
    No other lead gives a character. With 0x8F followed by two bytes each in 0xA1 through
    0xFE, all 8,836 triples give nil (`euc_jp_decode_code_set_3_lead_a1_cf`,
    `euc_jp_decode_code_set_3_lead_d0_fe`).
  - The oracle also recorded the bytes each BMP scalar is written as, or that it is not
    written (`shift_jis_encode_scalars_*`, `euc_jp_encode_scalars_*`). ICU's converters
    differ for Shift JIS bytes 0x1A, 0x1C and 0x7F, pairs with trail 0x7F, and lead 0x85.
    The two directions are not inverses. Shift JIS writes U+00A2 as 81 91, which reads as
    U+FFE0. Japanese EUC reads 8E 80 as U+FF40 and writes U+FF40 as A1 AE. Under ADR-0156 Nashi keeps
    no table of these. It converts with the toolchain's ICU converters (ADR-0134), and each
    golden that ICU does not reproduce is a known gap ("Classification under ADR-0155").
  - A lossy conversion writes one `?` for each UTF-16 code unit the table does not write,
    two for a character outside the BMP (`data_lossy_shift_jis`, `data_lossy_euc_jp` record
    78 3F 3F 79 for `x\u{1F600}y`). `init_data_shift_jis_extensions` records consecutive
    pairs in order, including 87 40 87 54 as U+2460 U+2160.
- E16. `precomposedStringWithCanonicalMapping` composes two characters of combining class zero
  that compose canonically: U+09C7 U+09BE gives U+09CB, U+0B47 U+0B3E gives U+0B4B, U+0BC6
  U+0BBE gives U+0BCA (`precomposedCanonical_starter_pair`). A Hangul syllable with a trailing
  consonant takes no second one (`precomposedCanonical_hangul_syllable_trailing`).
  Both syllable inputs in that probe start with U+D55C, which already has a final
  consonant. The sequence U+1112 U+1161 U+11AB composes to U+D55C
  (`precomposedCanonical_hangul`). By contrast, U+AC00 already encodes a
  leading consonant and vowel. Canonical composition leaves it unchanged
  with U+11A8, U+11AB or two U+11A8 following it, preserving the trailing
  units separately (`precomposedCanonical_hangul_lv_trailing`). This differs
  from [nfc]. Nashi keeps it as a [K] difference ("Classification under ADR-0155"), not as a
  known gap. Canonical decomposition gives U+1100 U+1161 for U+AC00 alone
  and U+1100 U+1161 U+11A8 for U+AC00 U+11A8
  (`decomposedCanonical_hangul_lv_trailing`).
- E17. `compare` with a locale and `forcedOrdering` (X5): Oracle answers: with `en_US`, `"a"` and
  `"A"` under `caseInsensitive` are the same without `forcedOrdering` and -1 (the reverse 1)
  with it; `"e"` against `"e\u{301}"` under `diacriticInsensitive` and `forcedOrdering` is -1
  (`compare_locale_forced_ordering`). Nashi follows `CFStringCompareWithOptionsAndLocale` of
  `CFString.c`: with a locale `forcedOrdering` drops `diacriticInsensitive`, and a forced order
  found where the texts are otherwise the same is the locale's collator's from where it was
  found (not after a numeric run); an ASCII difference with a locale is the collator's.
- E18. A search with `tr_TR` and `caseInsensitive` finds `"di"` in `"DI\u{307}Z"` at UTF-16
  offsets 0 to 3, and `"d\u{131}"` nowhere; without a locale neither
  (`range_locale_turkish_i_combining_dot`). Nashi does not stop at two ASCII characters that
  differ where the case of the locale is Turkic, as `CFStringFindWithOptionsAndLocale` does
  not, so capital I with U+0307 after it folds to small i.
  In `İZMİR` the search for `i` matches at `0..<1` with `tr_TR` or `az_AZ` and has no match with
  `en_US` or nil (`range_locale_turkish_capital_dot`). Both U+0130 in that word and
  I followed by U+0307 fold to `i` with `tr_TR` and to `i` plus U+0307 with `en_US` or nil
  (`folding_locale_turkish_capital_dot`, `folding_locale_turkish_i_combining_dot`).
  With `az_AZ` and `az`, `I` folds to U+0131 and U+0130 to `i`. With `az_Latn_AZ`, `I` also
  folds to U+0131 (`folding_locale_azerbaijani`).
  For `tr`, `trv_TW`, `azb_IR`, `az` and `az_Latn_AZ`, case-insensitive folding maps
  `I` to U+0131. For `tk` it gives U+0069 (`folding_locale_turkic_codes`, formerly X8).
  For `trv_TW` and `azb_IR`, `I` and U+0131 compare equal and match over the full string with
  `caseInsensitive` (`compare_locale_turkic_codes`, `range_locale_turkic_codes`, formerly X8).
  Nashi uses a language code starting with `tr` or `az` to select Turkic casing in all three
  operations, following the shared locale handling in Core Foundation's `CFString.c`.
- E19. The Mac OS Roman tables cover every single byte (`macOSRoman_decode_single_bytes`)
  and BMP scalar (`macOSRoman_encode_scalars_0000_02ff`, `macOSRoman_encode_scalars_0300_ffff`).
  Both `é` and `e\u{301}` encode as byte 142, and U+20AC as 219. Strict encoding returns nil
  for U+3042, a lone U+0301 and `q\u{301}` (`data_mac_roman`, `data_mac_roman_precomposed`).
  The byte length is 1 for `e\u{301}` and 0 for U+3042 (`lengthOfBytes_mac_roman`).
  Both `ü` and `u\u{308}` are convertible, as is U+20AC, while U+0416 is unconvertible
  (`canBeConverted_mac_roman_values`). Lossy conversion writes one byte 63 for U+4E2D or
  U+3042 and two for U+1F600 (`data_lossy_mac_roman`).

Not probed (target; X3, X10 and X12 are now E10, E12 and E14), each the documented-permitted choice that
assumes least, and the probe that would settle it:

- X1. `padding` with a negative length, a pad index outside the pad string, or an empty pad
  string where the result is longer: the page names an exception; Nashi traps with
  `nashiUnimplemented`. Settled by no probe (a trap gets no golden).
- X5. For supplementary marks Nashi steps back by whole scalars within the
  comparison range. Check `"z\u{1D165}a"` from UTF-16 offset 1 against
  `"\u{1D165}b"` in `en_US`.
- X6. `enumerateSubstrings` with `localized` uses `Locale.current` for the boundaries of words
  and sentences; kinds other than the five declared trap.
- X7. `newlines` holds U+000A to U+000D, U+0085, U+2028 and U+2029 (`isNewline` of
  `CFUniChar.c`), `alphanumerics` follows Y5, and `inverted` takes the complement, a
  lone surrogate included. The oracle confirms `newlines` over U+0000 to U+FFFF (Y3).
- X15. E3's `replacing_regex_template` records `value<-key` for reversed groups and
  `a[b]c` for a bracketed whole match. For other templates Nashi follows
  `NSRegularExpression.replacementString` in swift-corelibs-foundation's
  `Sources/Foundation/NSRegularExpression.swift` (swift-6.4.3-RELEASE). The largest
  group number sets the digit count, an absent group contributes nothing and a trailing
  backslash disappears. Check `$02`, `$3` and a final backslash with two groups and
  `$10$01$11` with ten.
- E16 follow-up. Check U+AC00 U+11A8 under compatibility composition.
  Nashi leaves the two scalars separate following `CFStringNormalize`
  in [CFString.c](https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/CoreFoundation/CFString.c).
  The jamo rule starts with a leading consonant. The separate rule that joins a
  composable character of class zero requires a non-base character.
- Backwards search from inside a pair to inside an ideograph with a variation selector.
  [rangeChar] does not say what a backwards search finds then. swift-foundation's
  [String+Comparison.swift](https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/String/String%2BComparison.swift)
  holds its scalar-view search. Probe:
  `rangeOfCharacter_surrogate_start_ideograph_variation_backwards` (`.letters`, a mixed set
  and both inverses; anchored and not; a BMP and a supplementary selector).
- Spacing then combining voiced mark in Japanese EUC. [data] does not say what
  U+309B followed by U+3099 encodes to at the start of a slice. swift-foundation's
  [StringProtocol+Essentials.swift](https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/String/StringProtocol%2BEssentials.swift)
  hands this encoding to ICU. Probe: `data_japanese_euc_spacing_voicing_slices` (concrete
  and protocol calls, strict and lossy).
- Supplementary digits before dotted I. [cmp] does not say how Osmanya, bold and ASCII
  digit runs of equal value order when dotted I and a second run follow. Probe:
  `compare_locale_numeric_supplementary_digits_dotted_slices` (tr_TR and en_US; every
  combination of `caseInsensitive`, `numeric` and `forcedOrdering`).
- E6 and E19 follow-up. The ISO Latin 1 run under “Ended the process”
  did not establish which combining sequences convert successfully. Check
  `e\u{301}` and `q\u{323}` separately and compare with Windows Latin 1 and
  Mac Roman on those inputs, `q\u{301}`, `I\u{307}` and `e\u{301}\u{301}`.
  Check both modes with `e\u{301}\u{301}x` in
  ISO Latin 1, Windows Latin 1, and Mac Roman. One probe per mode and encoding
  does so, so that a conversion ending the process does not hide the others:
  `data_strict_stacked_acute_isoLatin1`, `data_lossy_stacked_acute_isoLatin1`,
  `data_strict_stacked_acute_windows1252`, `data_lossy_stacked_acute_windows1252`,
  `data_strict_stacked_acute_macRoman` and `data_lossy_stacked_acute_macRoman`.
  All six oracle records give nil. The simulator also gives nil in lossy
  mode for the sampled diaeresis followed by acute in all three encodings
  (`data_lossy_stacked_diaeresis_acute_isoLatin1`,
  `data_lossy_stacked_diaeresis_acute_windows1252` and
  `data_lossy_stacked_diaeresis_acute_macRoman`).
- X18. Nashi applies [range] and [replOcc] to embedded U+0000 like any other
  unit. Check localized search and replacement of `a\0` in `ba\0` both over
  the whole receiver and over just the first two UTF-16 units.
- X23 follow-up. Nashi uses the same buffer rule for an anchored search on a
  slice and resumes comparison when the expansion ends. Check both ends of
  the slice `StSSst` in `😀StSSst!` with `ß`, compare `sTx` to `ßy`, and search
  for `foo` in `ﬃ` with `caseInsensitive`, with and without `literal`.

Oracle results for the target:

- Japanese voicing runs. In `data_japanese_hiragana_voicing_runs`, a single
  voiced mark on hiragana ka or ha writes the composed kana in Shift JIS and
  Japanese EUC. When a first mark composes to an encodable kana, the tested
  additional marks give nil even with lossy conversion. The tested Shift JIS
  runs on hiragana a write one question mark in lossy mode. The two
  supplementary starters write three question marks for the starter and mark
  run together, before the ASCII suffix.
- Japanese EUC slices. `euc_jp_decode_slices_alternate_trails` records each
  nonempty slice of a byte sequence containing alternate trails and half-width
  kana. The first four bytes decode to U+FF71 and U+3042. Its first three bytes
  give nil. Nashi decodes the slice's bytes from its start with ICU's converter (ADR-0156).
- Mixed sets and supplementary graphemes.
  `rangeOfCharacter_surrogate_start_supplementary_grapheme_mixed_sets` splits
  the lower pair and ends within a supplementary-starting grapheme. Across
  the sampled mark, ZWJ and flag graphemes, an explicit supplementary-only
  set can match the whole lower pair. The sampled sets that mix BMP and
  supplementary members do not match the lower pair, while their inverses
  can return the pair's whole range. For the mixed set that includes the
  supplementary starter but omits the lower pair, the starter does not
  match either. The inverse can match the starter across both UTF-16 units.
  An included BMP combining mark or joiner can still match.
- Split supplementary marks.
  `range_regex_replacing_word_boundary_split_supplementary_mark` records
  replacement through the entire scalar for an upper bound inside its pair.
  Before either tested combining mark, the recorded replacement matches
  `AB\B` and `AB.\b`. Before the emoji it matches `AB\b` and `AB.\B`.
  With the upper bound before the scalar, only `AB\b` replaces for all
  three inputs. With a lower bound splitting the pair, a replacement starting
  at the trailing surrogate can leave U+FFFD on each side of the opening bracket.
  For the split-upper tremolo with no locale, the four search patterns
  return nil. With en_US, the two patterns that produce replacements
  also return search ranges.
- Digit scripts before folds. In
  `compare_locale_numeric_digit_scripts_fold_slices`, the sampled equal-valued
  digit runs without a following fold compare equal without forced ordering in
  all three locales. Without a locale the sampled dotted-I and sharp-S pairs
  with equal numeric runs also compare equal, while a greater second run
  orders after its counterpart. The sampled sharp-S pairs with equal runs
  order after their counterparts in both tr_TR and ar_EG.

- X2. The recorded non-lossy ASCII length matches the UTF-16 escape widths in
  `__CFStringEncodeByteStream` in swift-corelibs-foundation's
  `Sources/CoreFoundation/CFStringEncodings.c` at swift-6.4.3-RELEASE. Printable
  ASCII, tab, LF and CR cost one byte, except a backslash costs two. The remaining
  UTF-16 units cost four below 256 and six otherwise, including each surrogate.
  `lengthOfBytes_non_lossy_ascii_receivers` confirms the same 25-byte count for
  the four tested receiver forms. See the result under “Unspecified” for the
  conversion bytes on that input and Y11 and Y16 for related inputs.
- X4. The locale formatting probes confirm the reading of `__CFStringFormatLocalizedNumber`.
  For `de_DE`, `%-6d` gives `[42    ]` inside brackets, `%05d` gives `00.042` and `%+d`
  gives `+42` (`format_locale_width_flags`). Integer precision also pads before grouping
  (`%8.5d` gives `[  00.042]` in `format_locale_integer_precision_and_width`). Main's
  `format_locale_star_width` records left padding with a positive star width and
  no padding with a negative star width for grouped decimal integers in German
  and French. Nashi omits negative star widths in the localized numeric formatter.
  For 1234.5,
  `%e` gives `1,234500E+03` and `%g` gives `1.234,5` (`format_locale_exponent_general`).
  For `fr_FR`, `%05d` groups `00` and `007` with U+202F, while nil locale gives `00007`
  (`format_locale_flags_mixed`). See E8 for `%@` with an `NSNumber`.
  For `fr_CH` and `de_CH`, `%ld|%ld` groups both signs with U+2019
  (`format_locale_integer_grouping_swiss`). Nashi takes locale symbols and grouping
  widths from ICU. The probes
  `format_locale_swiss_separators_french`, `format_locale_swiss_separators_german`
  and `format_locale_swiss_separators_italian` record both properties and the
  formatted text for each language's default, `arab` and `arabext` numbering.
  In all three locales both properties match the separators in the formatted
  text. Default numbering uses U+2019 and a period. Both alternate numbering
  systems use U+066C for grouping and U+066B for the radix, with their
  respective digits. Formatting reads the same symbols as the separator
  properties.
- X5. Nashi follows `__extendLocationBackward` in Core Foundation's `CFString.c`
  to include the preceding character and back up over marks and punctuation.
  It applies `__CompareSpecials` with `literal`. The probes record the resulting
  orders. X16 describes where this backward step starts.
  - `aäb` precedes `az` in de_DE and en_US and follows it in sv_SE and with
    no locale (`compare_locale_marks_before`). With `literal` the German and
    Swedish orders persist, and in de_DE precomposed ä follows its decomposed
    spelling where the default comparison gives equality (`compare_locale_literal`).
  - In de_DE, `co-op` precedes `coop`, `a b` precedes `ab` and a leading U+0301
    puts `a` after plain `a` (`compare_locale_punctuation_before`). Ignoring case
    equates `Straße` with `STRASSE` (`compare_locale_case_insensitive`). Ignoring
    diacritics equates `äbc` with `abc` in both de_DE and sv_SE
    (`compare_locale_diacritic_insensitive`).
  - In en_US, `item10` precedes `item2` by default and follows it with `numeric`,
    which also equates `a007` with `a7` (`compare_locale_numeric`). See E17 for
    `forcedOrdering`.
- X13. In `data_euc_mixed_sequence`, Japanese EUC reads `41 A0 42 A4 22 8E 01 43`
  as U+0041 U+00A9 U+3042 U+FEC1 U+0043. The first five bytes give just the first
  three scalars. Appending an unpaired 8E to the full input gives nil. This agrees
  with applying E15 from left to right, consuming both bytes of a pair even when
  the trail alone is ASCII.
- X14. In `replacing_emoji_modifier_literal`, searching for U+1F44B in U+1F44B
  U+1F3FD finds nothing by default and replacement leaves both scalars intact.
  With `literal` the match spans UTF-16 offsets 0..<2 and replacing it leaves
  the modifier after the replacement. With `diacriticInsensitive` the match
  spans 0..<4 and the texts compare equal. Nashi includes emoji modifiers in
  Grapheme_Extend following swift-foundation's `BuiltInUnicodeScalarSet.graphemeExtends`.
- X16. In en_US, `compare_locale_fold_resume_accents` records 1 for `côté` against
  `cote` and 1 for `fîle2` against `file10`. The latter becomes -1 with `numeric`.
  With `caseInsensitive`, `compare_locale_fold_resume_expansion` records 1 for
  `zß` against `zst` and, adding `numeric`, 1 for `ß7é` against `ss07è`. Each
  reverse comparison negates the result. For the starting positions before X5's
  backward extension, Nashi follows `CFStringCompareWithOptionsAndLocale` in
  [CFString.c](https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/CoreFoundation/CFString.c).
  An ASCII mismatch uses the current source positions, even during an expansion.
  A mismatch in the folding step uses positions saved after the last character
  match that left both fold buffers empty. Equal digit runs advance the current
  positions and leave the saved positions unchanged.
- X17. `format_utf16_char_fields` records U+1F600 for D83D DE00 in adjacent
  `%C` fields. With those units followed by 0061 0000, `format_utf16_string_precision`
  records `[  😀]` for `[%4.2S]` and `[😀a]` for `[%S]`. Width and precision count
  UTF-16 units. `format_star_positional` records three spaces followed by `3.50`
  for `%3$*1$.*2$f` with 7, 2 and 3.5. In `format_locale_left_zero_flag`,
  `[%-05d]` with 7 gives `[7    ]` with en_US or nil locale, while `[%05d]`
  with en_US gives `[00,007]`.
- X19. In `format_char_field_bytes`, zero in `%3c` leaves two spaces, zero in
  `%-3c` leaves nothing and zero in `%C` gives U+0000. Separate `%c` fields with
  C3 A9 give U+00C3 U+00A9. In `format_c_string_mac_roman`, 41 8E 42 00 gives
  `[  Aé]` for `[%4.2s]` and `[AéB]` for `[%s]`. A null pointer gives `[(null)]`
  even for `[%4.2s]`. Nashi follows `__CFStringAppendFormatCore` in
  swift-corelibs-foundation's `Sources/CoreFoundation/CFString.c` for byte fields,
  using Mac Roman for C strings.
- X20. `format_float_hex_locale` records `[ 0x1,40p+0][-0X1,8P+0]` in de_DE
  for `[%10.2a][%A]` with 1.25 and -1.5. In ar_EG both commas become U+066B
  with all other scalars unchanged. In de_DE `%a %a` with infinity and NaN
  gives `inf nan`.
- X21. In `data_slice_japanese_encodings`, the slice `éあ😀ア` of `前éあ😀ア後`
  gives nil for both strict conversions. Lossy Japanese EUC gives
  `3F A4 A2 3F 3F A5 A2` and Shift JIS gives `3F 82 A0 3F 3F 83 41`, in line
  with E15. In `folding_locale_turkic_slice`, the slice `II\u{307}` of
  `😀II\u{307}!` folds to `ıi` with `caseInsensitive` in trv_TW and azb_IR.
  Searching for `ıi` with that option gives UTF-16 offsets 2..<5 in the original
  string in both locales.
- X22. `format_locale_narrow_unsigned` confirms E11 at the sign boundaries.
  For `%hhu|%hu|%u` with 128, 32768 and Int32.min, en_US gives
  `18,446,744,073,709,551,488|18,446,744,073,709,518,848|18,446,744,071,562,067,968`
  and nil locale gives `128|32768|2147483648`. For 127, 32767 and Int32.max,
  en_US gives `127|32,767|2,147,483,647` and nil gives `127|32767|2147483647`.
- X23. Without a locale, `compare_nolocale_case_expansion_mismatch` records
  `caseInsensitive` equality for `sT` against `ß`, but −1 for `ß` against `sT`.
  `SS` and `ß` compare equal in both orders. `FFI` compares equal to `ﬃ` and
  `ﬃ` sorts before `FFO`. In `range_nolocale_case_expansion`, searching for
  `ß` in `StSSst` gives UTF-16 offsets 0..<2 forwards and 4..<6 backwards.
  Searching for `ﬃ` gives 0..<3 in both `foo` and `ffi`, with or without
  `literal`, and 1..<4 in `aFFIb` with `caseInsensitive` alone.
  These matches go beyond the case differences described by [CmpOpt].
  In particular, adding `literal` still allows `foo` to match `ﬃ`.
  Nashi follows swift-foundation's `String+Comparison.swift` (swift-6.4.3-RELEASE,
  `_compare` and `_range`). When the argument still has buffered elements and
  the receiver folds into a buffer too, comparison resumes at the next positions
  in both buffers. The difference at the current position can thus go unchecked.
  X16 covers comparisons with an explicit locale.

`replacingOccurrences` with `regularExpression` and an option [CmpOpt] does not list for it
- X24. Adding `literal`, `numeric`, `forcedOrdering`, `diacriticInsensitive`,
  `widthInsensitive` or `backwards` separately gives the same replacements
  as regex alone in `replacing_regex_option_literal`,
  `replacing_regex_option_numeric`, `replacing_regex_option_forced_ordering`,
  `replacing_regex_option_diacritic`, `replacing_regex_option_width` and
  `replacing_regex_option_backwards`. The case-insensitive variants still
  apply case matching, as in the literal probe where `A+` becomes `X+`.
  In the backwards probe, overlaps are resolved from the start, and adding
  `anchored` replaces the contiguous matches at the start of the range.
  This records behavior for combinations outside the options listed by [CmpOpt].

Unspecified: confirm with a probe (target declarations; probes named per item):

- Y1. The raw values of the eight `NSString.EnumerationOptions` constants: Nashi takes those of
  E1; a probe recording `rawValue` of each constant, of `[]`, and of `[.byWords, .reverse]`
  confirms them.
  Oracle answers: `byLines` 0, `byParagraphs` 1, `byComposedCharacterSequences` 2, `byWords` 3,
  `bySentences` 4, `reverse` 256, `substringNotRequired` 512, `localized` 1024
  (`enumerationOptions_raw_values`); `[]` is 0 (`enumerationOptions_raw_empty`);
  `[.byWords, .reverse]` is 259 and `[.localized, .bySentences]` 1028
  (`enumerationOptions_raw_combination`). They are E1's values.
- Y2. The `rawValue` of each of the sixteen `StringTransform` constants: Nashi takes the Core
  Foundation constant names of `CFStringTransform.c` (`")kCFStringTransformToLatin"` and the
  like). A probe recording `StringTransform.<name>.rawValue` for each settles it.
  Probe: `stringTransform_raw_values` records all sixteen constants of [ST], so the domain is
  recorded whole (R68). It does not name `toNumericName`: [ST] (fetched 2026-12-08) does not
  list it.
  Oracle answer: each `rawValue` is the Core Foundation constant name with its leading `)`:
  `")kCFStringTransformFullwidthHalfwidth"`, `")kCFStringTransformHiraganaKatakana"`,
  `")kCFStringTransformLatinArabic"`, `")kCFStringTransformLatinCyrillic"`,
  `")kCFStringTransformLatinGreek"`, `")kCFStringTransformLatinHangul"`,
  `")kCFStringTransformLatinHebrew"`, `")kCFStringTransformLatinHiragana"`,
  `")kCFStringTransformLatinKatakana"`, `")kCFStringTransformLatinThai"`,
  `")kCFStringTransformMandarinLatin"`, `")kCFStringTransformStripCombiningMarks"`,
  `")kCFStringTransformStripDiacritics"`, `")kCFStringTransformToLatin"`,
  `")kCFStringTransformToUnicodeName"` and `")kCFStringTransformToXMLHex"`
  (`stringTransform_raw_values`). They are the names Nashi takes.
- Y3. Which characters `newlines` holds beyond those of X7: a probe recording, for each scalar of
  U+0000 to U+FFFF, whether `"<scalar>".rangeOfCharacter(from: .newlines)` is nil, records the set
  whole (R68).
  Oracle answer: the members of U+0000 to U+FFFF (surrogates left out) are exactly U+000A to
  U+000D, U+0085, U+2028 and U+2029, through `rangeOfCharacter(from:)`
  (`characterSet_newlines_range_of_whole_bmp`) and through `contains`
  (`characterSet_newlines_whole_bmp`); U+10000, U+1F600, U+E0001 and U+10FFFF are not members
  (`characterSet_newlines_astral_sample`). The last two probes call `CharacterSet.contains(_:)`
  (iOS 8.0, https://developer.apple.com/documentation/foundation/characterset/contains(_:),
  fetched 2026-12-08: whether the set holds the scalar), which Nashi declares and api-docs lists.
- Y4. For all of ASCII, `characterSet_contains_ascii_<set>` records the members of each
  URL set. Query, fragment, path, user and password match their respective swift-foundation
  `URLComponentAllowedMask` values. The path set includes `:` and `;`. The host set contains
  the host mask plus `:`, `[` and `]` (`characterSet_contains_ascii_urlHostAllowed`).
  None of the six sets contains any of the ten non-ASCII scalars sampled in
  `characterSet_contains_high_<set>`.
  For single characters from U+0020 through U+007E, `percent_set_ascii_<set>` leaves
  exactly the members unchanged except for a path colon and the three extra host
  delimiters. E4 gives the rules for these characters in context.
  `percent_set_high_<set>` records no unchanged inputs for any set over U+0080
  through U+00FF, U+3042, U+20AC and U+1F600. With a custom set containing
  U+00E9 and U+1F600, `percent_add_non_ascii_allowed_ignored` records the actual
  escapes `%C3%A9` and `%F0%9F%98%80` for those two scalars.

- Y5. `CharacterSet.alphanumerics.contains(_:)` agrees with the target's `letters` plus
  the number categories Nd, Nl and No for every BMP scalar
  (`characterSet_alphanumerics_whole_bmp`). Of U+105B8 through U+105F8, only U+105B8,
  U+105B9, U+105BB and U+105BC are members. This leaves out all the Todhri letters
  U+105C0 through U+105F3 despite their category Lo, as `letters` does
  (`docs/spec/Foundation/NSString.md`, A38, O-Y). U+10000, U+1D7CE and U+20000 are
  members. U+1F600, U+E0001 and U+10FFFF are absent
  (`characterSet_alphanumerics_astral_sample`). The complete supplementary
  membership runs are recorded in `characterSet_alphanumerics_plane1` through
  `characterSet_alphanumerics_plane16`, one probe for each plane. In plane 1 the
  simulator also excludes the Tangut ideographs U+17000 through U+187F7 and
  U+18D00 through U+18D08 despite their category Lo. It includes U+18800 through
  U+18CD5 and U+18CFF. The complete plane 1 run of `letters`
  (`characterSet_letters_plane1`) confirms the same two ideograph exclusions.
- Y6. `punctuationCharacters` through `trimmingCharacters(in:)`
  (`trimming_punctuation_other`): the leading and trailing runs of `!`, `(`, `)`, `?`, `.` and
  `-` go, as do U+2018, U+2019 and U+201C (categories Pi and Pf). An input made only of
  full stops leaves the empty string. `$` (category Sc) stays, so currency symbols are not
  members. This fits the documented P* and adds no member beyond it.
  Full scalar membership runs are recorded by `characterSet_punctuation_whole_bmp`
  and `characterSet_punctuation_plane1` through `characterSet_punctuation_plane16`.
  `characterSet_punctuation_ascii` and `characterSet_punctuation_latin1` record
  the runs in those subdomains. In `characterSet_punctuation_adjacent_categories`,
  all sampled punctuation scalars are members and all sampled symbols and separators
  are absent.

- Y7. The Swiss French grouping symbol of X4 is also U+2019 for the unsigned
  fields `%u`, `%lu`, `%llu` (`format_locale_grouping_swiss_unsigned`).
  In `fr_CH`, the zero-padded fixed fields `%012.2f` and `%014.1f` and the
  general fields `%.7g`, `%.10g` and `%g` use U+2019 for grouping and a
  period for the decimal separator in the recorded fractions
  (`format_locale_grouping_swiss_zero_fixed`, `format_locale_grouping_swiss_general`).
  With `fr-CH-u-nu-arab`, the signed integer field uses Arabic digits and
  the Arabic thousands separator U+066C
  (`format_locale_grouping_swiss_arabic_numbering`).
- Y8. In `rangeOfCharacter_surrogate_start_anchored` and
  `rangeOfCharacter_surrogate_start_anchored_backwards`, a nonempty
  `Substring` search range starts at a trailing surrogate and extends to
  or past the end of its pair. Both searches return the whole pair at
  base-relative UTF-16 offsets 2..<4, for both the inverted set of `b`
  and the set containing the pair's scalar.
  If the pair ends at a grapheme boundary and the upper bound lands inside
  a BMP-starting grapheme at a scalar boundary, the set containing
  both the lower pair and the starter and its inverse can test the split initial
  unit separately. The samples include mark runs and graphemes with joiners and
  emoji extenders. A set containing only the lower pair and its inverse test
  membership of the whole pair. The conjunct, supplementary-starter and
  regional-indicator samples also test membership of the whole lower pair.
  A match there maps to the whole scalar's range
  (`rangeOfCharacter_surrogate_start_base_end` and
  `rangeOfCharacter_surrogate_receiver_in_pair_unanchored`). When the range ends
  just after the pair and before its combining marks, the whole pair is still
  selectable in a backwards anchored search
  (`rangeOfCharacter_surrogate_start_grapheme_end`).
  The target follows the swift-foundation path, slicing first and searching
  the Unicode scalar view (`StringProtocol+Essentials.swift`, `String+Comparison.swift`).
  Differences in scalar boundaries are listed in
  [known gaps](../../known-gaps.md#foundationstring).
- Y9. In `data_ascii_lossy_receivers`, concrete `String` gives
  [97, 255, 101, 255, 255, 122] for ASCII surrounding precomposed and
  decomposed é and a supplementary scalar. The `Substring` and both
  generic `StringProtocol` calls give [97, 101, 101, 63, 63, 122].
  The target uses swift-foundation’s scalar substitution for all receivers.

- Y10. `rangeOfCharacter_surrogate_end_string` and
  `rangeOfCharacter_surrogate_end_substring` record the preceding BMP scalar for
  the inverted set, and nil for the supplementary scalar set, in all four
  directions and anchoring combinations. A nonempty range ending at a low
  surrogate therefore excludes the split pair. The corresponding
  `rangeOfCharacter_surrogate_empty_string` and
  `rangeOfCharacter_surrogate_empty_substring` record nil throughout for
  an empty range inside the pair.
- Y11. `data_non_lossy_ascii_receivers` records nil for strict concrete
  `String` conversion of the decomposed and supplementary inputs, and a
  question mark per non-ASCII scalar in lossy concrete conversion.
  `Substring` and generic `StringProtocol` calls emit lowercase Unicode
  escapes per UTF-16 code unit for both loss settings. The FoundationEssentials
  framework path calls into NSString for the protocol overload
  (`StringProtocol+Essentials.swift`). See X2 for the recorded byte counts.
- Y12. `data_ascii_lossy_receivers_combining` records 0xFF substitutions in
  concrete calls and question marks in protocol calls for unrelated and
  stacked combining marks and a musical symbol. `data_ascii_strict_receivers`
  records nil for both non-ASCII inputs and the original bytes for ASCII.
  `data_iso_latin1_lossy_receivers` and `data_mac_roman_lossy_receivers`
  record precomposition of the decomposed letter and two question marks for the
  supplementary scalar, across all four receiver forms.
- Y13. In `format_locale_grouping_swiss_scientific`, French Swiss `%e`,
  `%E` and scientific `%g` use a period and uppercase E. In
  `format_locale_grouping_swiss_arabic_fraction`, the Arabic numbering system
  uses Arabic digits and U+066B for the radix, including the scientific field.
- Y14. The sliced operands of `compare_locale_fold_resume_accents_slices`
  order the accent variants in opposite directions when swapped and reverse
  the order of the numbered strings when numeric comparison is added.
  `compare_locale_fold_resume_expansion_slices` records opposite results when
  the expansion and numbered operands are swapped.

- Y15. On a nonzero-origin slice whose search bounds split different surrogate
  pairs, the adjacent-pair probes return the whole lower pair at base-relative
  UTF-16 offsets 2..<4 for the inverted set and the lower-pair set, and nil
  for the upper-pair set. This holds with backwards anchoring
  (`rangeOfCharacter_surrogate_both_ends_adjacent`) and forward anchoring
  (`rangeOfCharacter_surrogate_both_ends_forward`). With a BMP scalar between
  the pairs, backwards anchoring returns that scalar at 4..<5 for the
  inverted set and its own set, and nil for either pair's set
  (`rangeOfCharacter_surrogate_both_ends_separated`).
- Y16. In `data_non_lossy_ascii_receivers_ascii`, concrete `String` copies
  the input ASCII bytes, including controls, DEL and literal backslashes,
  with either loss setting. For the mixed inputs in
  `data_non_lossy_ascii_receivers_controls_marks` and
  `data_non_lossy_ascii_receivers_latin1_marks`, strict concrete conversion
  gives nil and lossy concrete conversion substitutes a question mark for
  each non-ASCII scalar. In all three probes, `Substring` and both generic
  calls produce identical bytes with either loss setting. The recorded
  outputs include literal tab, LF and CR, doubled backslashes, octal escapes
  for the other sampled controls, DEL and Latin-1 scalars, and lowercase
  Unicode escapes for the sampled combining marks and U+0100.
- Y17. For both `String.init(data:encoding:)` and
  `String.init(bytes:encoding:)`, the recorded non-lossy ASCII results
  preserve the literal input text for octal escapes and doubled backslashes
  (`init_data_non_lossy_ascii_octal`), Unicode escapes including a paired
  surrogate (`init_data_non_lossy_ascii_unicode`), malformed escape forms
  (`init_data_non_lossy_ascii_malformed`), and escape sequences with unpaired
  surrogates (`init_data_non_lossy_ascii_lone_surrogate`). The recorded raw
  controls are preserved and both samples containing high bytes give nil
  (`init_data_non_lossy_ascii_raw_bytes`).

### Not probed

Negative star width in the localized decimal and scientific floating-point
formats and in unsigned decimal formatting follows the signed decimal rule.
A probe with positive and negative star widths and a field shorter than the
positive width would settle each of those conversions.

The three questions on split-bound backwards search, spacing voicing marks in Japanese EUC
and tr_TR ordering of supplementary digits now have probes; they are listed under
“Unspecified”.

Other open cases include `inverted` of a set other than `decimalDigits`; equality and hashing of
`StringTransform` values; `String.EnumerationOptions` values built with `init(rawValue:)` from a
value no constant has. Each would be settled by a probe recording the member's answer over the
inputs just named.

## Added for Foundation/Predicate

`StringProtocol.localizedStandardContains(_:)` is part of the Foundation/String
inventory for the predicate macro's closure type checking. Its Swift API page is
https://developer.apple.com/documentation/swift/stringprotocol/localizedstandardcontains(_:).
The page gives availability from iOS and iPadOS 9.0, Mac Catalyst 9.0,
macOS 10.11, tvOS 9.0, visionOS 1.0 and watchOS 2.0.
The generic StringProtocol receiver and argument combinations are checked by
`compile_localizedStandardContains`, whose golden records successful compilation.

Answered by the oracle: `localizedStandardContains_case_accent` records matches
across case and accent differences and false for a nonmatch.
`localizedStandardContains_empty` records false for an empty needle, empty
receiver, and both empty. `localizedStandardContains_substring` records true
for a match in the slice and false for text only outside it.

This API has no explicit locale parameter. These probes use the standing oracle
locale and timezone described in Foundation/Locale (`en_US_POSIX`, English, UTC),
and do not change process-wide settings. Nashi uses its existing locale-aware
range search with case and diacritic insensitivity. Other locale configurations
are not probed.

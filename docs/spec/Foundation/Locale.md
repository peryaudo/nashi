<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/Locale

Spec memo for the value type `Locale`, its nested types, and the class `NSLocale` (PROMPT.md
§7.6 step 2). Every statement is an own-words summary of the cited page or of Apple's official
OSS; nothing is quoted. "Unspecified" marks what the pages leave open; each item is stated so
that a probe's record tells its open answers apart. The observed answers used on the target are
recorded alongside the relevant public probe names.

## Sources

Fetched 2026-12-13 from developer.apple.com through its documentation data, one page at a time,
about one page per second. `L` stands for
`https://developer.apple.com/documentation/foundation/locale` and `N` for
`https://developer.apple.com/documentation/foundation/nslocale`.

| Tag | Page |
|---|---|
| [L] | L (topics and the conformance list) |
| [init] | L/init(identifier:), L/init(components:), L/init(languagecode:script:languageregion:), L/init(languagecomponents:) |
| [cur] | L/current, L/autoupdatingcurrent |
| [lists] | L/availableidentifiers, L/isoregioncodes, L/isolanguagecodes, L/isocurrencycodes, L/commonisocurrencycodes, L/preferredlanguages, L/preferredlocales |
| [conv] | L/canonicalidentifier(from:), L/canonicallanguageidentifier(from:), L/components(fromidentifier:), L/identifier(fromcomponents:), L/identifier(_:from:), L/identifier(_:), L/identifier(fromwindowslocalecode:), L/windowslocalecode(fromidentifier:) |
| [info] | L/identifier, L/languagecode-swift.property, L/regioncode, L/scriptcode, L/variantcode, L/collationidentifier, L/collatoridentifier, L/calendar, L/exemplarcharacterset, L/usesmetricsystem, L/currencycode, L/timezone |
| [sym] | L/decimalseparator, L/groupingseparator, L/currencysymbol, L/quotationbegindelimiter, L/quotationenddelimiter, L/alternatequotationbegindelimiter, L/alternatequotationenddelimiter |
| [new] | L/language-swift.property, L/region-swift.property, L/subdivision-swift.property, L/variant-swift.property, L/currency-swift.property, L/collation-swift.property, L/measurementsystem-swift.property, L/numberingsystem-swift.property, L/availablenumberingsystems, L/firstdayofweek, L/hourcycle-swift.property |
| [loc] | L/localizedstring(for:) and the eight L/localizedstring(for…:) pages |
| [dir] | L/characterdirection(forlanguage:), L/linedirection(forlanguage:), L/languagedirection |
| [Co] | L/components and its 15 member pages |
| [La] | L/language-swift.struct, its 15 member pages, L/language-swift.struct/components and its six member pages |
| [LC] | L/languagecode-swift.struct and the member pages named in "Scope", L/languagecode-swift.struct/identifiertype with its two cases |
| [Rg] | L/region-swift.struct and the member pages named in "Scope", L/region-swift.struct/category-swift.struct with its five constants |
| [Sc] | L/script and the member pages named in "Scope" |
| [Cu], [MS], [NS], [Col], [Va], [Sd] | L/currency-swift.struct, L/measurementsystem-swift.struct, L/numberingsystem-swift.struct, L/collation-swift.struct, L/variant-swift.struct, L/subdivision-swift.struct, each with its member pages |
| [Wd], [HC], [IT] | L/weekday, L/hourcycle-swift.enum, L/identifiertype, each with its case pages |
| [N] | N (topics, superclass and conformance list) and every member page it lists |
| [NK] | N/key and its 20 member pages |
| [ND] | N/languagedirection and its six member pages |
| [SF] | swift-foundation `swift-6.4.3-RELEASE` (the vendored copy, `ThirdParty/swift-foundation/VERSION`): `Sources/FoundationEssentials/Locale/Locale.swift`, `Sources/FoundationInternationalization/Locale/Locale_ObjC.swift` |
| [ENV] | `oracle/ORACLE_ENV.json` and `oracle/OracleHost/run.py` (the pinned simulator) |

## Scope

The `struct Locale` type entry has left `Foundation/TypeIndex` for this area. It names the
compile probe `Foundation/Locale/compile_type_Locale` and carries `membersTranscribed: true`,
since every member the topics of [L] list is transcribed here. The entries of `NSLocale` and its
nested types also belong here, including `NSLocale.localeIdentifier` (earlier held by
`Foundation/DateComponents`) and `NSLocale.Key` with `decimalSeparator`, `init(rawValue:)`,
`rawValue` and its conformances (earlier held by `Foundation/Decimal`). These entries keep the
compile probes those areas wrote.

The four `_ObjectiveCBridgeable` requirements and the conformance have no developer.apple.com
page. The entries cite the bridging probes (`bridge_locale_to_nslocale`,
`bridge_nslocale_to_locale`), which exercise them through `as` and `is` and never call them
directly.

The index assigns the `CharacterSet` and `NSNumber` type declarations to
`Foundation/NSString` and `Foundation/NumberFormatter`, respectively. The entry this area
added for `CharacterSet.contains(_:)` carries `Foundation/CharacterSet`, the area of the
members of `CharacterSet`. This area uses it only to read exemplar character sets.

The `Foundation/Locale` area has 430 entries in `api-docs/Foundation.json`, including:

- the members of `Locale` [L]: every initializer, property and method its topics list, the type
  alias `LanguageDirection`, and its 9 conformances
  (`CustomDebugStringConvertible`, `CustomReflectable`, `CustomStringConvertible`, `Decodable`,
  `Encodable`, `Equatable`, `Hashable`, `ReferenceConvertible`, `Sendable`);
- the nested types the topics of [L] name, each with the members of its page and the conformances
  it lists: `Components`, `Language`, `Language.Components`, `LanguageCode` (with
  `IdentifierType`), `Script`, `Region` (with `Category`), `Subdivision`, `Variant`, `Currency`,
  `Collation`, `MeasurementSystem`, `NumberingSystem`, `Weekday`, `HourCycle`, `IdentifierType`;
- `Locale:_ObjectiveCBridgeable` and its four requirements, named as [SF] (`Locale_ObjC.swift`)
  declares them; no developer.apple.com page documents them;
- the class `NSLocale` [N] with every member its page lists (moved here from
  `Foundation/NSNumber`, which used only the class and `init(localeIdentifier:)`), its
  conformances to `NSCoding`, `NSSecureCoding`, `NSCopying` with their requirements, `NSLocale.Key`
  [NK] with its 19 keys and `init(rawValue:)`, and `NSLocale.LanguageDirection` [ND] with its five
  cases.

Not in this area, and absent from `api-docs` until a later area adds them:

- The named constants of `Locale.LanguageCode` (105, `english` and the like), `Locale.Region`
  (about 250, `unitedStates` and the like) and `Locale.Script` (about 37, `latin` and the like):
  each page gives only a name and a type, not the code it stands for; [SF] declares them all, so
  they compile on the target, and the area that adds them must record each one's `identifier`
  whole (R68). Only `unavailable`, `uncoded`, `unidentified`, `multiple`,
  `Region.unknown`, `Region.world`, `Region.latinAmerica` and `Script.unknown` are here, because
  their pages state what they stand for.
- `Locale.CurrentLocaleDidChangeMessage` (iOS 26): its conformance is to
  `NotificationCenter.MainActorMessage`, which no area has declared; it belongs with the messages
  of `Foundation/NotificationCenter`.
- The calendar identifier constants of `NSCalendar` (`NSJapaneseCalendar` and the rest) that
  [N] lists under "Locale Calendar Identifiers", and `NSCalendar` beyond what
  `Foundation/Calendar` declares.
- `Copyable`, `Escapable`, `SendableMetatype`, `BitwiseCopyable` and `CVarArg`, which the type
  pages also list: every struct and enum has the first three; `BitwiseCopyable` of
  `NSLocale.LanguageDirection` follows from its raw type; `CVarArg`, `Equatable`, `Hashable`,
  `CustomStringConvertible` and `NSObjectProtocol` of `NSLocale` are those of `NSObject`.
- `TimeZone`, `Calendar`, `CharacterSet` and `NotificationCenter`, which probes use only to read
  results.

## Documented behavior

Creating a locale [init], [Co]
- `init(identifier:)` takes either a BCP-47 form (underscore or hyphen, with `-u-` extension
  keys, as in `en-u-nu-thai-ca-buddhist`) or an ICU form with `@key=value;key=value` keywords
  (`en@calendar=buddhist;numbers=thai`).
- `init(components:)` builds a locale from a `Locale.Components`; every property left nil takes
  the default of the language and region, every set property overrides it. The page's example:
  English with British language conventions but `region` set to US takes the US conventions for
  region-bound traits (currency, measurement).
- The `Components` page states that for `en-US` the default first day of the week is Sunday and
  the default hour cycle is one-to-twelve, and that setting `firstDayOfWeek = .monday` and
  `hourCycle = .zeroToTwentyThree` on the components overrides both.
- `Components` properties correspond to BCP-47 `-u-` keys: `calendar` ca, `collation` co,
  `currency` cu, `firstDayOfWeek` fw, `hourCycle` hc, `measurementSystem` ms, `numberingSystem` nu,
  `region` rg (overrides region-bound preferences; unset, the language's region is used),
  `subdivision` sd, `timeZone` tz, `variant` va. `init(locale:)` copies a locale's values,
  `init(identifier:)` parses either identifier form, `languageComponents` is the Unicode language
  part.
- `init(languageCode:script:languageRegion:)` and `init(languageComponents:)` build a locale from
  the language part alone.

The user's locale [cur]
- Both are the locale the app runs in: the system locale, adjusted by a per-app choice in
  Settings and by which localizations the app has (an English-only app on a Spanish device gets
  English).
- `current` is fixed when read; `autoupdatingCurrent` reflects later changes of the settings
  when read, until it is mutated. An autoupdating locale compares equal only to another
  autoupdating locale.
- `hourCycle` and `measurementSystem` of these two give the user's override when the user set
  one.
- On the oracle the app is launched with `-AppleLocale en_US_POSIX`, `-AppleLanguages (en)` and
  `TZ=UTC` on iOS 26.2 [ENV]; what `current` answers there is not stated by any page (see
  "Unspecified").

Identifiers and codes [info], [new], [conv]
- `identifier` is the locale's identifier. For "zh-Hant-HK" the pages give language code `zh`,
  script code `Hant`, region code `HK`, currency code `HKD`, currency symbol `HK$`. For
  `en_US@collation=phonebook` the collation identifier is `phonebook`; for `en_POSIX` the variant
  code is `POSIX`.
- The properties added in iOS 16 (`language`, `region`, `subdivision`, `variant`, `currency`,
  `collation`, `measurementSystem`, `numberingSystem`, `firstDayOfWeek`, `hourCycle`) report the
  value of the corresponding `-u-`/`@` key when the identifier carries one (`en-US@cu=cad`,
  `en-GB@rg=US`, `en-US@fw=mon`, `en-US@hc=h23`, `en-US@ms=metric`, `en-US@nu=jpanfin`,
  `en-US@va=posix`, `en-US@co=phonetic`) or when the locale was made from components, and the
  locale's default otherwise. `region` falls back to the language's region.
- `firstDayOfWeek` is the day a calendar view should start with; it need not follow the weekend.
- `calendar` is the locale's calendar, Gregorian when the locale names none.
- `availableNumberingSystems` for `ar-AE` holds `latn` and `arab`.
- `identifier(_:)` gives the identifier in one of three forms [IT]: `icu`
  (`th_TH@calendar=gregorian;numbers=thai`), `bcp47` (`th-TH-u-ca-gregory-nu-thai`), and `cldr`,
  which uses the parts of `icu` without the keyword list (`th_TH_u_ca_gregory_nu_thai`).
  `identifier(_:from:)` converts a string of the given form.
- `components(fromIdentifier:)` (deprecated in iOS 16) splits an identifier into a dictionary;
  `identifier(fromComponents:)` joins one. [N] gives the example: `en_US@calendar=japanese` splits
  into language `en`, country `US`, and calendar, the last as a calendar object (the
  `NSJapaneseCalendar` constant), and joining that dictionary gives back the identifier.
- `canonicalIdentifier(from:)` (deprecated in iOS 16, renamed `identifier(_:from:)`) and
  `canonicalLanguageIdentifier(from:)` map an arbitrary string to the canonical identifier.
- Windows locale codes convert both ways; `Locale`'s functions give nil when they cannot convert.

Symbols and separators [sym]
- For `en_US`: decimal separator `.`, grouping separator `,`, quotation marks U+201C and U+201D,
  alternate quotation marks U+2018 and U+2019. For `zh-Hant-HK`: quotation marks U+300C and
  U+300D, alternates U+300E and U+300F. All are optional on `Locale` and non-optional on
  `NSLocale`.

Lists of identifiers and codes [lists], [LC], [Rg], [Cu], [MS], [NS], [Col]
- `availableIdentifiers`, `isoRegionCodes`, `isoLanguageCodes`, `isoCurrencyCodes` (the last three
  deprecated in iOS 16, replaced by `Region.isoRegions`, `LanguageCode.isoLanguageCodes`,
  `Currency.isoCurrencies`), `commonISOCurrencyCodes`. [N] adds that not every code has locale
  data, and that the language list uses the ISO 639-1 code where one exists and ISO 639-2
  otherwise; `LanguageCode.isoLanguageCodes` likewise holds the two-letter codes and the
  three-letter ones without a two-letter equivalent.
- [N]'s example of common currency codes includes AED, AUD, BZD, DKK, EUR, GBP, JPY, KES, MXN,
  OMR, STD, USD, XCD, ZWD.
- `MeasurementSystem.measurementSystems` are those CLDR defines; `metric`, `us`, `uk` are named,
  and the identifiers `metric` and `ussystem` are given as examples.
- `preferredLanguages` is the user's ordered language list, which `Bundle` combines with the app's
  localizations; `preferredLocales` (iOS 26) is the list of preferred locales including per-app
  overrides. `Language.systemLanguages` holds the languages of all product localizations of the
  platform.

Localized names [loc]
- Each `localizedString(for…:)` names a code in the receiver's language. Examples in `en`:
  language `es` and identifier `es` give "Spanish", region `fr` gives "France", script `Hans`
  "Simplified Han", variant `POSIX` "Computer", currency `USD` "US Dollar", collation `phonebook`
  "Phonebook Sort Order", calendar `.buddhist` "Buddhist Calendar". [N] for `en_US`: country `GB`
  "United Kingdom", currency `JPY` "Japanese Yen", language `zh` "Chinese", identifier `fr_FR`
  "French (France)", script `Hant` "Traditional Han", calendar `gregorian` "Gregorian Calendar".
- Each `NSLocale.localizedString(for…:)` is the same as `displayName(forKey:value:)` with the
  matching key.

Language [La]
- `Language(identifier:)` takes a Unicode language identifier (`en-US`, `es-419`, `zh-Hant-TW`).
  `maximalIdentifier` always includes the script (`zh-Hant-TW`, `en-Latn-US`);
  `minimalIdentifier` may leave script and region out (`zh-TW`, `en`).
- `isEquivalent(to:)` compares after filling in the missing parts (`en`, `en-US`, `en-Latn`,
  `en-Latn-US` are equivalent; `en-GB` is not). `parent` of `en_US_POSIX` is `en_US`; nil when no
  parent is known. `hasCommonParent(with:)` says whether two languages share a parent.
- `characterDirection` is the order of characters in a line (left-to-right for English,
  top-to-bottom for Mongolian in Mongolian script); `lineLayoutDirection` the order of lines.
  The deprecated `characterDirection(forLanguage:)` and `lineDirection(forLanguage:)` point to
  them, and [N] says they give `unknown` when the direction cannot be determined.

Component types [LC], [Rg], [Sc], [Cu], [Va], [Sd], [Col], [NS]
- Each is made from its identifier string, also as a string literal. `LanguageCode` takes a
  two-letter ISO 639-1 or three-letter ISO 639-2 code or a custom one; `isISOLanguage` is true for
  `en` and false for `gibberish`. `identifier(.alpha2)` gives the two-letter and `.alpha3` the
  three-letter code (`en`, `eng`), nil when the code is not ISO or has no such form. The special
  codes: `multiple` mul, `unavailable` zxx, `uncoded` mis, `unidentified` und.
- `Region` and `Script` identifiers are case-insensitive on input (`US`; `Arab`, `Cyrl`, `Latn`).
  `Region("US").containingRegion` is `021` (Northern America); `Region("021").subRegions` are BM,
  CA, GL, PM, US; `continent` may be nil, e.g. for a non-ISO region. `Region.Category` (iOS 26)
  is world, continent (directly in world), subcontinent (directly in a continent), territory,
  grouping (a region with defined membership).
- `Script.isISOScript` says whether the script is in ISO 15924; `Script.unknown` is the uncoded
  script.
- `Currency` takes a BCP-47 currency id (`usd`, `jpy`); `isISOCurrency` says whether it is in ISO
  4217; `unknown` is the currency for transactions without one.
- `Subdivision.subdivision(for:)` gives the whole-region subdivision (`uszzzz` for US).
- `Collation.standard` is a language's default order; `searchRules` is only for deciding whether
  strings match (it suppresses Thai and Lao contractions) and not for ordering.
- `HourCycle`: `zeroToEleven`, `oneToTwelve`, `zeroToTwentyThree`, `oneToTwentyFour`. `Weekday`:
  seven cases.

`NSLocale` [N], [NK], [ND]
- `init(localeIdentifier:)` is the designated initializer; `localeIdentifier` may differ from the
  string given, since the class may canonicalize it. Examples of identifiers: `en_GB`,
  `es_ES_PREEURO`, `zh-Hant_HK_POSIX@collation=pinyin;currency=CNY`.
- Each instance property equals `object(forKey:)` with its key. The keys' values are strings
  except: `calendar` (a calendar object), `exemplarCharacterSet` (a character set),
  `usesMetricSystem` (a Boolean number; false suggests US units), and `measurementSystem` (a
  string describing the system; the page's examples are "Metric" and "U.S.").
- `languageIdentifier` (iOS 17) is the language part (`en-US` for `en_US@rg=gbzzzz`);
  `regionCode` (iOS 17) prefers the `rg` key (`GB` there) and is nil without a region.
  `countryCode` is deprecated as of iOS 27.3.
- `current`, `autoupdatingCurrent` and `system` are `Locale` values in Swift; `system` is the root
  locale with backstop values and little localization.
- `currentLocaleDidChangeNotification` is posted when the user's locale changes.
- `LanguageDirection` has `unknown`, `leftToRight`, `rightToLeft`, `topToBottom`, `bottomToTop`,
  and `Locale.LanguageDirection` is the same type [dir]. [SF] gives the raw values 0 to 4 in
  that order.

Coding [L]
- `Locale` and every nested struct are `Codable`; `Weekday` and `HourCycle` are `Codable` and
  `RawRepresentable`; `NSLocale` supports secure coding. No page gives a coded form.

## Oracle observations

Each item names the inputs used to distinguish possible behavior. `I` is the identifier set
{`en_US`, `en_GB`, `fr_FR`, `de_DE`, `ja_JP`, `zh-Hant-HK`, `ar_EG`, `ar-AE`, `hi_IN`, `en_US_POSIX`,
`es_419`, `pt_BR`, `ru_RU`, `th_TH`, `he_IL`, `""`, `root`, `xx_YY`}.

Identifiers
- U1. What `identifier` gives back for each string of: `en_US`, `en-US`, `EN_us`, `en_us`, `en`,
  `en-u-ca-japanese`, `en@calendar=japanese`, `en_US@calendar=japanese;numbers=arab`,
  `en-US-u-nu-arab-ca-japanese`, `zh_Hant_HK`, `zh-Hant-HK`, `sr_Latn`, `en_POSIX`, `iw_IL`,
  `no_NO`, `xx_YY`, `""`, `root`, `123`, `en_US_POSIX`: is it the string unchanged, canonicalized
  (case, separator, keyword order, deprecated codes), or something else. The open answers differ
  per input, so each is its own record.
- U2. `identifier(.icu)`, `identifier(.bcp47)`, `identifier(.cldr)` of the U1 locales, and
  `Locale.identifier(_:from:)` for each type on the U1 strings.
- U3. `canonicalIdentifier(from:)` and `canonicalLanguageIdentifier(from:)` of the U1 strings,
  and how each differs from `identifier` (e.g. whether `@calendar` keywords survive the language
  form).
- U4. `components(fromIdentifier:)` of `en_US@calendar=japanese`, `zh-Hant-HK`,
  `en_US_POSIX@currency=EUR`, `""`: which keys (the `kCFLocale…` style names or the BCP-47
  ones), and whether the calendar value is an identifier string; and
  `identifier(fromComponents:)` of those dictionaries and of `["kCFLocaleLanguageCodeKey": "en"]`
  with and without a country, script, variant and calendar entry.
- U5. Windows codes: `windowsLocaleCode(fromIdentifier:)` for `en_US`, `ja_JP`, `fr`, `xx`, and
  `identifier(fromWindowsLocaleCode:)` for 1033, 1041, 1036, 0, -1, 0x7FFFFFFF; the same pair on
  `NSLocale` (where a missing code must come back as some `UInt32`: 0 or another).

The user's locale (on the pinned oracle)
- U6. `Locale.current.identifier`, `autoupdatingCurrent.identifier`, `NSLocale.current`,
  `NSLocale.system.identifier` (empty, `root`, `en_US_POSIX` or other), `preferredLanguages`,
  `preferredLocales`, `Language.systemLanguages` (count and first entries): under the pin these
  are fixed, so the probe records them, and the record is valid only for the pin.
- U7. Equality and hash: `current == current`, `current == autoupdatingCurrent`,
  `autoupdatingCurrent == autoupdatingCurrent`, `current == Locale(identifier: current.identifier)`,
  `Locale(identifier: "en_US") == Locale(identifier: "en-US")`, and whether equal locales have
  equal `hashValue` within one run (only the Boolean is recorded).
- U8. `description`, `debugDescription` and the mirror of `Locale(identifier: "en_US")`, of
  `current` and of `autoupdatingCurrent` (the text names the identifier and a kind such as
  "current" or "autoupdating", or not).

Codes and properties
- U9. For each locale of `I`: `languageCode`, `regionCode`, `scriptCode`, `variantCode`,
  `collationIdentifier`, `collatorIdentifier`, `currencyCode`, `calendar.identifier`,
  `usesMetricSystem`, `timeZone`, and the iOS 16 values `language.languageCode?.identifier`,
  `language.script?.identifier`, `language.region?.identifier`, `region`, `subdivision`,
  `variant`, `currency`, `collation`, `measurementSystem`, `numberingSystem`,
  `availableNumberingSystems`, `firstDayOfWeek`, `hourCycle`. Whether the deprecated code
  properties give nil or a default for `""`, `root` and `xx_YY` is the open point.
- U10. The `-u-`/`@` keys: each of `en-US@cu=cad`, `en-GB@rg=US`, `en-GB@rg=uszzzz`,
  `en-US@fw=mon`, `en-US@hc=h23`, `en-US@ms=metric`, `en-US@ms=uksystem`, `en-US@nu=jpanfin`,
  `en-US@va=posix`, `en-US@co=phonetic`, `en-US@sd=usca`, `en-US@tz=usnyc`, `en_US@calendar=buddhist`,
  and the same keys in BCP-47 form, with an invalid value (`fw=xyz`, `hc=h99`, `ms=foo`): the
  property, `identifier`, and the dependent values (`currencySymbol`, `usesMetricSystem`,
  `calendar.identifier`, `regionCode`).
- U11. `Locale(components:)` built from `Components(identifier:)`, from
  `Components(locale:)` with one field changed, and from `Components(languageCode: "en",
  languageRegion: "GB")` with `region = "US"`: the resulting `identifier` (which form, which
  keyword order) and the values of U9. Also `Locale.Components` equality and the identifier of
  a components value with every field nil.
- U12. `exemplarCharacterSet` of `en_US`, `ja_JP`, `ar_EG` and `xx_YY`: nil or not, and
  membership of `a`, `z`, `é`, `あ`, `ا`, `1`, ` `; `NSLocale.exemplarCharacterSet` for the same.

Symbols and separators
- U13. For each locale of `I`: `decimalSeparator`, `groupingSeparator`, `currencySymbol`,
  `quotationBeginDelimiter`, `quotationEndDelimiter`, `alternateQuotationBeginDelimiter`,
  `alternateQuotationEndDelimiter`, recorded as Unicode scalar values (the grouping separator of
  `fr_FR` may be U+202F, U+00A0 or U+0020; only the record tells), and which of them are nil for
  `""`, `root` and `xx_YY`. The same for `NSLocale`, whose properties are not optional.

Localized names
- U14. Each `localizedString(for…:)` in receivers `en_US`, `fr_FR`, `ja_JP`, `en_US_POSIX`, `""`:
  for the documented examples (`es`, `fr`, `Hans`, `POSIX`, `USD`, `phonebook`, `.buddhist`,
  `GB`, `JPY`, `zh`, `fr_FR`, `Hant`, `gregorian`) and for unknown inputs (`xx`, `XX`, `Zzzz`,
  `ABC`, `""`, `en_XX`, lower-case `us` as a region, lower-case `usd` as a currency): the string, or
  nil, or the input echoed. Each code's name is one datum of a domain no rule generates, so the
  names a probe relies on must be recorded whole for each input and receiver (R68); a sample
  does not stand for the rest.
- U15. `localizedString(forIdentifier:)` on composite identifiers: `en_US@calendar=japanese`,
  `zh-Hant-HK`, `en-US-u-nu-arab`, `sr_Latn_RS`: how the parts are joined (parentheses, commas,
  keyword names).
- U16. `NSLocale.displayName(forKey:value:)` for each key of [NK] with a valid value, with a value
  of the wrong type (an `Int` for `.languageCode`, a string for `.calendar`), and for the keys
  without display names (`.decimalSeparator`, `.usesMetricSystem`): nil or a string.

Lists
- U17. `availableIdentifiers`, `isoRegionCodes`, `isoLanguageCodes`, `isoCurrencyCodes`,
  `commonISOCurrencyCodes`, `Region.isoRegions`, `LanguageCode.isoLanguageCodes`,
  `Currency.isoCurrencies`, `NumberingSystem.availableNumberingSystems`,
  `Collation.availableCollations`, `MeasurementSystem.measurementSystems`, and the `NSLocale`
  lists: count, order (sorted or not), duplicates, and membership of chosen entries (`en_US`,
  `en_US_POSIX`, `root`, `zh_Hant_HK`, `es_419`; `US`, `001`, `EU`, `ZZ`, `QO`; `en`, `eng`, `mul`,
  `und`; `USD`, `XXX`, `XTS`, `ZWD`). Each list is a domain no rule generates: a probe that
  judges membership must record the whole list (R68), not a few members.
- U18. Whether `isoRegionCodes` and `Region.isoRegions` hold the same identifiers, and whether
  `isoCurrencyCodes` equals `Currency.isoCurrencies` mapped to identifiers (the deprecated lists
  name the new ones as replacements; equal, upper/lower case, or different sets).

Component types
- U19. The `identifier` of `LanguageCode`, `Script`, `Region`, `Currency`, `Variant`,
  `Subdivision`, `Collation`, `NumberingSystem`, `MeasurementSystem` made from `"EN"`, `"en"`,
  `"latn"`, `"us"`, `"USD"`, `"usd"`, `"POSIX"`, `"metric"`, `"ussystem"`, `"UK"`, `""`: stored as
  given or normalized in case; and whether two values made from differently cased strings are
  equal and hash equal.
- U20. `isISOLanguage`, `isISORegion`, `isISOScript`, `isISOCurrency` for valid, invalid,
  differently cased and three-letter inputs (`en`, `eng`, `EN`, `zz`, `001`, `US`, `us`, `Latn`,
  `latn`, `Zzzz`, `USD`, `usd`, `XXX`); `LanguageCode.identifier(.alpha2/.alpha3)` for `en`,
  `eng`, `haw`, `zz`, `mul`.
- U21. `Region`: `containingRegion`, `continent`, `subcontinent`, `category`, `subRegions`,
  `subRegions(ofCategory:)` and `isoRegions(ofCategory:)` for `US`, `021`, `019`, `150`, `001`,
  `419`, `EU`, `ZZ`, `AQ`; the identifiers of `world` (`001` per [SF]) and `latinAmerica`.
- U22. `Language`: `maximalIdentifier`, `minimalIdentifier`, `parent`, `languageCode`, `script`,
  `region`, `characterDirection`, `lineLayoutDirection`, `hasCommonParent(with:)` and
  `isEquivalent(to:)` for `en`, `en-US`, `en-Latn`, `en-GB`, `zh-TW`, `zh-Hant`, `ar`, `he`, `mn-Mong`,
  `ja`, `xx`, `""`; and the deprecated `characterDirection(forLanguage:)` and
  `lineDirection(forLanguage:)` for `en`, `ar`, `he`, `mn-Mong`, `ja`, `xx`, `""` (raw values).
- U23. `Subdivision.subdivision(for:)` of `US`, `GB`, `001`, `ZZ`.

Coding
- U24. The JSON that `JSONEncoder` (sorted keys) makes from `Locale(identifier: "en_US")`,
  `current`, `autoupdatingCurrent`, a locale made from components with a `-u-` key, and from each
  nested type (`Components`, `Language`, `Language.Components`, `LanguageCode`, `Region`,
  `Script`, `Currency`, `Variant`, `Subdivision`, `Collation`, `NumberingSystem`,
  `MeasurementSystem`, `Weekday`, `HourCycle`, `Region.Category`); whether the decoded value of
  each equals the original, and whether a decoded `autoupdatingCurrent` is autoupdating again
  (equal to `autoupdatingCurrent`).
- U25. Decoding errors: a `Locale` from `"en_US"` (a bare string), `{}`, `{"identifier": 1}`; a
  `Weekday` from `"funday"` and from a number; a `HourCycle` from `"h23"`: the error case
  (`typeMismatch`, `dataCorrupted`, `keyNotFound`), its coding path, and whether decoding succeeds
  instead. `coding_unknown_current_discriminator` supplies an integer beyond the three
  observed discriminator values with a valid fixed-locale identifier. It records whether
  decoding rejects the payload, returns that fixed locale, or restores a current locale.
  The holdout checks the same behavior with a different identifier and integer.
- U56. Decode a Locale with the non-pinned identifier `fr_FR` and each known `current`
  discriminator in its own payload. The fixed, current and autoupdating discriminator probes
  record the resulting identifier and equality with the payload locale, the pinned current
  locale and the autoupdating locale. This distinguishes taking the identifier from the
  payload, restoring the pinned identifier and rejecting a conflicting payload. The holdout
  checks the current discriminator with a different identifier.
- U26. `NSLocale` through `NSKeyedArchiver` with secure coding: the archive's keys and class
  names (`$classes`), the decoded `localeIdentifier`, `NSLocale.supportsSecureCoding`, and
  whether `copy()` returns the same object (`===`).
  `nslocale_secure_coding_bridged_fixed`, `_bridged_current` and `_bridged_autoupdating` ask the
  same of `Locale(identifier: "en_GB@calendar=japanese")`, `current` and `autoupdatingCurrent`
  bridged to `NSLocale`: the value of every archived object, including `$classname` and
  `$classes`, and whether the decoded locale equals the original, a fixed locale of its
  identifier, `current` or `autoupdatingCurrent`, which tells whether decoding restores the
  autoupdating or current kind.

Bridge
- U27. `Locale(identifier: "fr_FR") as NSLocale`: `localeIdentifier`, class name
  (`NSStringFromClass(type(of:))`, which may be a private subclass name; record only whether it
  equals `"NSLocale"`), and back with `as Locale`: equal to the original. `NSLocale(localeIdentifier:)
  as Locale` for `""`, `xx_YY`, `en-US`. `Locale.current as NSLocale` and
  `Locale.autoupdatingCurrent as NSLocale` back to `Locale`: equal to the original or not.
- U28. `NSLocale` equality and hash: `NSLocale(localeIdentifier: "en_US")` against another of
  the same identifier, against `en-US`, and against the bridged `Locale` (`isEqual(_:)`).
  `nslocale_current_bridge_equality` compares the fixed and autoupdating bridges from
  the pinned current locale with an explicit reference using the current identifier.
  It records equality in both directions and whether the hashes match.

Further questions
- U29. `available_identifiers_many_reads`: whether 20 reads of each available-identifier API
  give more than two different orders, which separates a fixed or alternating order from a
  varying one.
- U30. `canonical_script_adding_aliases`: both canonicalizers of `Locale` and `NSLocale` for
  `sh`, `sh_RS`, `sh-RS`, `sh_BA`, `mo`, `mo_MD`, `in_SG`, `jw_ID`, `tl` and `cmn_TW`: which
  aliases are replaced, and whether and how a script is added.
- U31. `nslocale_language_identifier_separators`: `languageIdentifier` and `scriptCode` of
  `zh_Hant_HK`, `zh_Hans_HK`, `zh_Hant_TW` and `uz_Arab_AF` in underscore and hyphen forms:
  whether the separator or the region's default script decides that the script is left out.
- U32. `canonical_sh_regions_and_scripts`: both canonicalizers of `Locale` and `NSLocale` for
  `sh` with the regions `ME`, `XK`, `CS`, `YU` and `US`, with an explicit `Latn` or `Cyrl`
  script and no region, and with both: whether the replacement by `sr` depends on the region,
  and whether an explicit script is kept, dropped, or changes the replacement.
- U33. `canonical_cmn_regions_and_scripts`: the same four functions for bare `cmn`, for `cmn`
  with the regions `CN`, `HK`, `TW` and `US`, and with `Hans` or `Hant` given: whether `cmn` is
  replaced everywhere, and whether the script in the result comes from the input, from the
  region, or is left out.
- U34. `canonical_legacy_aliases_with_scripts`: the same four functions for `mo`, `in`, `jw`,
  `tl`, `iw` and `no` with further regions or an explicit script: whether the script or region
  changes which language subtag comes back, and whether the script is kept.
- U35. `canonical_scripts_by_region`: the same four functions for Punjabi, Azerbaijani,
  Serbian, Uzbek and Chinese with scripts that are or are not usual in the region: whether a
  script is left out by the language's default, by the region's default, or never.
- U36. `nslocale_language_identifier_scripts_by_region`: `languageIdentifier` and `scriptCode`
  of `NSLocale` for the same languages in underscore form, with some hyphen forms: the same
  question as U35, and whether the separator changes the script code outside U31's inputs.
- U37. `canonical_legacy_further_combinations`: both canonicalizers of `Locale` and `NSLocale`
  for `sh` with a script and the region `CS`, `no` with `Latn` or `Cyrl` in hyphen form, `id`
  with `Latn` and a region, and `iw`, `tl`, `jw` and `mo` with further script and region
  combinations: whether an alias replacement, and keeping or dropping the script, extend to
  these combinations.
- U38. `nslocale_legacy_further_combinations`: `localeIdentifier`, `languageIdentifier`,
  `languageCode`, `scriptCode` and `regionCode` of `NSLocale` for the inputs of U37: whether
  the object replaces the same aliases and leaves out the same scripts as the canonicalizers.

Input limits of the legacy canonicalizers. U44 to U46 each record both canonicalizers of `Locale`
and `NSLocale`, with every string written in ASCII escapes.

- U44. `canonical_non_ascii_inputs`: inputs holding a scalar outside ASCII, in the language,
  region, variant or keyword position, with DEL as the nearest ASCII control: whether such an
  input comes back unchanged, partly canonicalized, or empty.
- U45. `canonical_embedded_nul_inputs`: NUL at the start, inside and at the end of an
  identifier: whether the result is empty, stops at the NUL, or keeps it.
- U46. `canonical_length_boundary`: ASCII identifiers of 153 to 158, 255, 256 and 1000 bytes,
  as a bare subtag, with a variant after a region that is recased or aliased, and with a
  keyword: at which length, if any, the result stops being the canonical form, and what
  replaces it.
- U47. `nslocale_measurement_system_for_key` and `nslocale_measurement_system_by_region`:
  the string `NSLocale.object(forKey: .measurementSystem)` gives for US, UK and metric
  locales; whether the `ms`, `measure` and `rg` keywords change it, and whether a bridged
  `Locale` answers the same; and, over every two-letter region code, which regions give a
  string other than "Metric".
- U48. `canonical_length_cutoff`: the four shapes of U46 at every length from 257 to 1000
  bytes, recorded as runs of equal answers: at which length each function stops giving the
  canonical form, and whether the length depends on the shape or the function.
- U49. `canonical_bytes_after_nul`: non-ASCII scalars after the first NUL, and a 1000-byte
  suffix after it, with a non-ASCII scalar before the NUL and DEL after it as controls:
  whether the bytes after the first NUL are ignored or make the result empty.
- U50. `nslocale_measurement_system_two_letter_languages` and
  `nslocale_measurement_system_three_letter_a_h`, `..._i_p`, `..._q_z`: for every two- and
  three-letter language-only identifier, whether the legacy measurement-system key gives
  "Metric", follows a likely region of the language, or gives nothing;
  `nslocale_measurement_system_language_only`: the same with scripts, variants and keywords,
  for a direct `NSLocale` and a bridged `Locale`.
- U51. `nslocale_measurement_system_unknown_measure`: whether an unrecognized, empty or
  differently spelled `measure` or `ms` value is returned as it is, ignored in favor of the
  region's system, replaced by "Metric", or gives nothing.
- U52. `nslocale_measurement_system_measure_alphabet`: which strings the legacy key gives for
  `measure=imperial`, for unrecognized values holding hyphens, underscores or digits, and for
  values holding a period, plus sign, slash or space, on U.S., U.K. and metric regions.
  `nslocale_measurement_system_measure_ascii` inserts each printable ASCII character
  between two letters on a U.S. locale to distinguish a metric result from a regional
  fallback. `nslocale_measurement_system_measure_case` checks every capitalization of
  `ussystem` on a U.K. locale and of `uksystem` on a U.S. locale, so a recognized
  override, a metric result and a regional fallback produce distinct values.
  On `en_US`, `nslocale_measurement_system_measure_nonprintable` inserts ASCII
  controls 0x01–0x1F and 0x7F, and scalars U+00E9, U+3042, and U+1F600, between
  two letters to distinguish a metric result from the U.S. fallback.
  `nslocale_measurement_system_measure_imperial_case` compares all 256
  capitalizations of `imperial` on `en_US` to distinguish a U.K. override, a
  metric result, and the U.S. fallback.
  `nslocale_measurement_system_measure_nul` reads the legacy measurement system
  on `en_US` for a NUL between letters, a NUL followed by a suffix after
  `ussystem`, a NUL alone, and a trailing NUL after `uksystem`. The unknown
  prefix and the U.K. prefix distinguish truncation at NUL from the U.S.
  regional fallback.
- U53. `nslocale_measurement_system_long_language_codes`: the legacy key for language-only
  identifiers of more than three letters, including language names, and with a script, a
  variant, a region or a keyword added.
- U54. `nslocale_measurement_system_language_scripts`: whether a script without a region
  (Shavian, Deseret and others) keeps the language's classification, follows a likely region
  of the language and script, or gives "Metric".

- U55. `components_region_override` records the effective region after assigning an
  override to components with a language region. `components_region_clear_override` records
  the effective region before and after clearing a parsed override, distinguishing a fallback
  to the language region from retaining the override or losing the region.
  `components_region_clear_override_with_currency` records whether clearing the region
  override also clears an explicit currency.
  `components_region_clear_override_measurement` distinguishes restoring the language region's
  measurement system from retaining the override region's system.
  `components_region_clear_override_explicit_measurement` uses an explicit metric system with
  two non-metric regions to distinguish preserving the explicit system from falling back to
  either region's default. The holdout checks the currency interaction and the regional
  measurement fallback with different locale components.

Domain sweeps. U39 to U43 record the alias and script-default domains whole instead of sampling
them (R68). Most inputs come from a rule (every two- and three-letter language subtag, crossed
with scripts, regions and separators); the legacy names and multi-letter tags are those of the
tables in Apple's open-source
[`CFLocaleIdentifier.c`](https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/CoreFoundation/CFLocaleIdentifier.c),
which also supplies the complete legacy canonicalization tables and algorithm used by the target. Regions are the codes of
`iso_region_codes` plus retired and numeric ones. A canonicalizer sweep records
`input>identifier|languageIdentifier` for each input that `Locale.canonicalIdentifier(from:)`
does not return as given, or that `canonicalLanguageIdentifier(from:)` does not return as given
with `-` for `_`; an input not listed came back that way. An `NSLocale` sweep records
`input>languageIdentifier|scriptCode` for each input whose language identifier is not the input
with `-` or whose script code is not the input's script.

- U39. `canonical_sweep_two_letter_languages` and `canonical_sweep_three_letter_a_h`, `_i_p`,
  `_q_z`: which language subtags are replaced, and by what, over every subtag of two and three
  letters; for the two-letter ones also with a region, with `Latn`, and with both, in both
  separator forms.
- U40. `canonical_sweep_legacy_names` (old language names, grandfathered and multi-part tags,
  in several case and region forms), `canonical_sweep_alias_forms` (each alias with and without
  each of four scripts and a region, both separators) and `canonical_sweep_alias_suffixes`
  (upper case, variants and keywords): whether the replacement depends on the form of the input.
- U41. `canonical_sweep_alias_regions`: which regions change the replacement of the
  region-sensitive aliases, or are replaced themselves.
- U42. `canonical_sweep_script_regions_1`, `_2` and `nslocale_sweep_script_regions_1`, `_2`:
  for languages written in more than one script, which script is left out in which region.
- U43. `nslocale_sweep_scripts_a_i`, `_j_r`, `_s_z` and `nslocale_sweep_scripts_three_letter_1`
  to `_4`: for each two-letter subtag, and each known three-letter language, which of the
  scripts `NSLocale` leaves out of `languageIdentifier` and `scriptCode` without a region.

### Answers used by the implementation

All probe names in this section are under `Foundation/Locale`.

- U1, U3. `identifier_of_strings` and `canonical_identifier_from` record `EN_us` as
  `en_US`, `en-US` unchanged, and `en_POSIX` as `en-posix`. The legacy language
  conversion uses hyphens, including `en-US-POSIX`, and preserves the keyword suffix in
  `canonical_language_identifier_from`. `canonical_identifier_from` and
  `nslocale_canonical_identifiers` record `zh_HK` for `zh_Hant_HK` and preserve
  `zh-Hant-HK` for hyphenated input. The legacy language conversion produces
  `zh-Hant-HK` for both. The canonical locale and language conversions record
  `he_IL` / `he-IL` for `iw_IL` and `nb_NO` / `nb-NO` for `no_NO`.
  `canonical_aliases_and_scripts` also records `nb` for bare `no`, `he` for bare
  `iw`, `nb_SE` / `nb-SE` for `no_SE`, `he_US` / `he-US` for `iw_US`,
  and `nb_NO_NY` / `nb-NO` for `no_NO_NY`. The CoreFoundation prefix table includes the alias from Norwegian to Bokmål.
  The probe records `en_GB` / `en-GB`
  and `sr_RS` / `sr-RS` for `en_Latn_GB` and `sr_Cyrl_RS`, respectively.
  Its language-components initializer records `en_GB`, `sr_RS`, `he_US`, and
  `nb_SE` for the corresponding components.
- U2. `identifier_of_strings`, `identifier_type_from_string` and
  `identifier_types_of_locales` record the same locale normalization where they
  exercise those inputs. `language_init_forms` records `en_US` from the language
  components of `en-Latn-US` and `zh-Hant_HK` from the separate code, script and
  region initializer.
- U4. `components_from_identifier` records the `kCFLocale` keys for language, region, script
  and variant, and legacy names such as `calendar` and `currency` for keywords.
- U5. `windows_locale_code` records nil for an empty or unknown identifier, `root`
  when decoding code 0, and nil for -1 and 2147483647. `nslocale_windows_locale_code`
  records 0 when encoding an empty or unknown identifier.
- U6. `current_pinned_locale` records `en_US_POSIX` for current and autoupdating current,
  an empty system identifier, and `["en"]` for the preferred languages and locale identifiers.
  It records 55 system languages and the first five maximal identifiers in order:
  `en-Latn-US`, `en-Latn-GB`, `en-Latn-AU`, `en-Latn-IN`, and `zh-Hans-CN`.
  `system_languages_full` records all 55 maximal and minimal identifiers in order.
  The target constructs the supported languages from the language, script and region
  subtags in the full maximal sequence. ICU supplies the identifier conversions.
- U7. `current_equality` records equality and matching hashes on repeated reads of
  each current locale. The two kinds compare unequal to each other and to a locale
  rebuilt from the current identifier.
- U8. `description_and_mirror` records the same string for description and debug
  description. The mirror has `identifier` and `locale` children. The locale description
  identifies both the explicitly created locale and the pinned current locale as
  `fixed`, and the autoupdating value as `autoupdating`.
- U9. `calendar_and_timezone_of_locale` contradicts the documented Gregorian default
  for identifiers without a calendar keyword. It records Buddhist for `th_TH`,
  Islamic Umm al-Qura for `ar_SA`, and Persian for `fa_IR`.
- U9, U10. `nslocale_properties_match_locale` records `GB` for both country and region with
  `en_US@rg=gbzzzz`, with `en-US` for the language identifier. It records `zh-HK` as
  the language identifier of `zh-Hant-HK`, while the script code is `Hant`. The script
  code is nil for `en_US`, `fr_FR` and `ja_JP`. `nslocale_object_for_key`
  records a Calendar, a Boolean metric flag, a measurement-system string, and a CharacterSet
  for the corresponding keys. On `en_US`, a key constructed from `nonsense` returns nil,
  and one constructed from `kCFLocaleLanguageCodeKey` returns `en`.
  `nslocale_key_raw_values` records the raw key spellings.
  `compile_NSLocale_Key_equal` and `compile_NSLocale_Key_hash_into` confirm direct
  use of key equality and `hash(into:)`.
  `nslocale_key_custom_raw_value` records that initialization preserves the empty string
  and `Example.LocaleKey` as raw values.
  `nslocale_language_identifier_scripts` records `zh-Hans-HK`, `sr-Latn-RS`,
  `uz-Arab-AF`, and `zh-Hant` for initializer inputs `zh_Hans_HK`, `sr_Latn_RS`,
  `uz_Arab_AF`, and `zh_Hant`, respectively, with each script also returned by
  `scriptCode`. It records `en-US` and a nil
  script code for `en_Latn_US` and `en_US_POSIX`. See U31 for the effect of
  separators on the script code.
- U11. `components_to_locale` records `en_US@fw=mon;hours=h23` with Monday and a
  zero-to-twenty-three hour cycle, `fr_FR@currency=usd` with currency `usd`, and an
  empty identifier for empty components. The US region override on British English
  yields `en_GB@rg=uszzzz`, USD, and US measurements while preserving GB as the
  language region.
- U12. `exemplar_character_set` records a non-nil set for English, Japanese, Arabic and the
  unknown locale `xx_YY`. It observes membership with
  [`CharacterSet.contains(_:)`](https://developer.apple.com/documentation/foundation/characterset/contains(_:)).
  For both locale types, the English and unknown sets contain `a` and `z` among the sampled
  scalars, the Japanese set contains `あ`, and the Arabic set contains `ا`.
- U13. `nslocale_symbols_of_locales` records strings for all seven symbols and separators for
  each input, including empty and unknown identifiers.
- U14. `localized_string_for_language_code` records nil for `xx`, `XX` and the
  empty code in the sampled receivers. In `en_US`, it names both `en` and `EN`
  “English” and names `und` “Unknown language”.
- U15. `localized_string_for_identifier` records “Chinese, Traditional (Hong Kong)”
  for `zh-Hant-HK` and “English (United States, Calendar=Japanese Calendar)” for
  `en_US@calendar=japanese` in `en_US`. The full localized strings for the sampled
  receivers and inputs are in that golden.
- U16. `nslocale_display_name_for_key` records a display name for a calendar identifier
  string, nil for a Calendar object, and nil for a number passed as a language code.
- U17, U18. `iso_region_codes`, `iso_language_codes` and `numbering_system_available`
  record complete lists of 257, 620 and 124 identifiers. `list_relations` records that
  the deprecated region list differs from the modern list even after sorting. The deprecated
  currency and language lists match their modern counterparts mapped to identifiers.
  `available_identifiers_sorted` and `nslocale_available_identifiers_sorted` record
  the complete membership of both arrays. `available_identifiers_pair_counts` records
  1,040 unique identifiers in each, identical sorted arrays, and different returned
  orders. `available_identifiers_repeat_stable` records different orders on two
  consecutive reads of each API and equal counts across the APIs. The target
  shuffles the shared membership per read.
- `nslocale_language_direction_values` records the named raw values 0 through 4,
  successful initialization from unnamed raw values 5 and 6, and interpolation
  in the form `NSLocaleLanguageDirection(rawValue: 0)`.
  The target imports an open C enum for `Locale.LanguageDirection`, which
  `NSLocale.LanguageDirection` also exposes.
- A `switch` over the five named cases with no `default` does not build in the Swift 6
  mode: the oracle's compiler reported that `NSLocale.LanguageDirection` may have
  additional unknown values and asked for `@unknown default` (oracle compile diagnostic
  for `compile_switch_NSLocale_LanguageDirection` without that case). The type is
  therefore a non-frozen enum. The probe now switches with `@unknown default`.
- U19. `component_identifier_storage` records the input spelling for all nine
  component types, including the empty string. `component_case_equality` records
  equality across case changes for each type and equal hashes for the four types
  whose hashes it compares.
- U22. `language_directions` records left-to-right characters and top-to-bottom lines for
  empty and unknown identifiers, although the documentation describes an unknown result
  when direction cannot be determined.
- U23. `subdivision_for_region` records `USzzzz` and `GBzzzz` for the uppercase
  region identifiers, and `001zzzz` and `ZZzzzz` for `001` and `ZZ`. The documented
  US example spells the subdivision in lowercase.
- U24. `coding_locale_json` records just `identifier` and `current` for fixed, current,
  and autoupdating locales, with respective discriminator values 0, 1 and 2.
- U24. `coding_locale_round_trip` records equal decoded values for fixed locales
  with and without keywords and for both kinds of current locale. The decoded
  autoupdating value still compares equal to `autoupdatingCurrent`.
- U25. `coding_decode_errors` records a type mismatch for a bare Locale string
  and a missing `identifier` key for an empty object. A numeric identifier is a
  type mismatch at the identifier key. It also records data corruption for the
  weekday string `funday`, type mismatches for numeric weekdays and hour cycles,
  and successful decoding of the hour cycle string `h23`.
  `coding_unknown_current_discriminator` records `dataCorrupted` at the
  `current` key for an unrecognized integer discriminator.
- U56. `coding_fixed_discriminator_foreign_identifier` decodes the payload identifier
  `fr_FR` and yields a value equal to that fixed locale.
  `coding_current_discriminator_foreign_identifier` and
  `coding_autoupdating_discriminator_foreign_identifier` both decode the same payload
  identifier to `en_US_POSIX`, with equality only to `current` and
  `autoupdatingCurrent`, respectively, among the three locales each probe compares.
- U26. `compile_NSLocale_supportsSecureCoding` confirms that the class property is readable
  as a `Bool`. `nslocale_secure_coding` records secure coding support, identity-preserving copy,
  and the keyed archive field `NS.identifier` for an explicitly initialized reference.
  `compile_NSLocale_copy_with` and `compile_NSLocale_encode_with` confirm direct
  calls to `copy(with:)` and `encode(with:)`.
  `nslocale_secure_coding_bridged_fixed` records the class list `NSLocale`,
  `NSObject` and the identifier `en_GB@calendar=japanese`. The decoded value
  equals the original fixed locale. `nslocale_secure_coding_bridged_current`
  records the same class list and the pinned identifier `en_US_POSIX`. The
  decoded value equals a fixed locale of that identifier and differs from
  `Locale.current`. `nslocale_secure_coding_bridged_autoupdating` records the
  class list `NSAutoLocale`, `NSLocale`, `NSObject` and the same pinned
  identifier. Its decoded value equals `Locale.autoupdatingCurrent` and
  differs from both the corresponding fixed locale and `Locale.current`.
  All three archives store the identifier under `NS.identifier`, and every
  decoded reference compares equal to the original reference.
- U27, U28. `bridge_locale_to_nslocale` records a distinct reference class and preservation
  of the original value through the bridge, including autoupdating current.
  `nslocale_equality_hash` records unequal references for `en_US` and `en-US`, and
  equality between `en_US` and the corresponding bridged value.
  `nslocale_current_bridge_equality` records symmetric equality and matching hashes
  between the explicit reference and each bridge with the same identifier, including
  the autoupdating bridge. The target uses the identifier for reference equality and
  hashing. U26 records that the corresponding Locale values can still compare unequal.
- U29. `available_identifiers_many_reads` records more than two distinct orders
  across 20 reads of each API.
- U30. `canonical_script_adding_aliases` records that both classes preserve `sh`,
  `sh_BA`, `mo` and `mo_MD` as language subtags, while `sh_RS` and `sh-RS` map
  to Serbian without a script subtag. Both classes map `in` to `id`, `jw` to `jv`,
  and `tl` to `fil` for the recorded inputs. For `cmn_TW`, both return `zh_TW`
  from locale canonicalization and `zh-Hant` from language canonicalization.
  The legacy canonicalizers therefore preserve the observed legacy language
  codes where ICU would replace them, and apply the Serbian alias by region.
- U31. `nslocale_language_identifier_separators` records `zh-HK` and `zh-TW`
  for traditional Chinese in either separator form, with a nil script code
  in the underscore form and `Hant` in the hyphen form. Both forms of simplified
  Chinese in Hong Kong yield `zh-Hans-HK` and `Hans`. Both forms of Uzbek in
  Afghanistan yield `uz-Arab-AF` and `Arab`. The stored locale identifier supplies `scriptCode`. The language
  identifier also removes regional defaults after assembling the parsed subtags in locale form.

- U32. `canonical_sh_regions_and_scripts` records Serbian for RS and the older CS
  and YU codes, with region RS in the result. It retains `sh` in ME, XK, US and
  BA and for the script-only inputs. In RS, Latin stays explicit and the
  underscore form drops Cyrillic.
- U33. `canonical_cmn_regions_and_scripts` records the alias to `zh`. The language
  form turns bare underscore CN and TW into Hans and Hant, while the hyphen
  forms keep their region. An explicit script and region survive in the language
  form. The locale form drops the regional default in the underscore inputs for
  CN and HK and keeps the differing scripts in CN and TW.
- U34. `canonical_legacy_aliases_with_scripts` records that the Indonesian alias
  elides Latin in both observed separator forms while the Javanese alias keeps
  it. Moldavian retains its language code and explicit Cyrillic. Tagalog and
  Hebrew take their modern codes and drop the recorded default scripts.
  Norwegian uses Bokmål in the underscore input and retains `no` and the
  script in the hyphen input.
- U35. `canonical_scripts_by_region` records that underscore Azerbaijani,
  Serbian and Uzbek identifiers elide the language default in IR, ME and AF
  respectively. The Chinese locale forms elide regional defaults while the
  language forms preserve explicit Chinese scripts.
- U36. `nslocale_language_identifier_scripts_by_region` records language-default
  script elision in `languageIdentifier` for Punjabi, Azerbaijani, Serbian and
  Uzbek. The corresponding underscore inputs also give a nil `scriptCode`.
  Chinese uses the regional default in `languageIdentifier`, and the CN
  inputs show that the hyphen form retains Hans in `scriptCode`.

- U37. `canonical_legacy_further_combinations` records Serbian with Cyrillic
  elided for both spellings of `sh-Cyrl-CS`, and Latin retained for
  `sh-Latn-CS`. It records both explicit scripts retained in the hyphenated
  Norwegian inputs, and Latin elided for Indonesian with ID and SG. The Hebrew
  and Javanese aliases retain Latin in the recorded inputs, while the Tagalog
  alias and the Moldavian input elide it.
- U38. `nslocale_legacy_further_combinations` records the same locale
  identifiers as U37 and both explicit Norwegian scripts in the language
  identifiers. The Javanese alias `jw-Latn-SG` gives `jv-Latn-SG` as both
  identifiers, with `Latn` as the script code. For the Moldavian input it
  records `mo-RO` as the locale identifier, `ro-RO` as the language identifier,
  and `mo` as the language code.

- U39–U41. The two- and three-letter sweeps record the prefix replacements and
  preserved spellings. `canonical_sweep_legacy_names` records `Afrikaans` mapping to
  `af` but `AFRIKAANS` mapping to `afrikaans`. `canonical_sweep_alias_forms` and
  `canonical_sweep_alias_suffixes` record prefix and whole-identifier replacements
  with scripts, regions, variants and keywords. `canonical_sweep_alias_regions`
  records Croatian for `sh-HR` and Serbian for `sh-CS` and `sh-YU`, with region
  RS in the latter two results. The target uses the full CoreFoundation lookup
  tables for whole names, prefixes and region-dependent substitutions.
- U42–U43. `canonical_sweep_script_regions_1` records `zh_Hans_CN` yielding
  `zh_CN` and `zh-Hans-CN`. `nslocale_sweep_script_regions_1` records
  `zh-CN` as the language identifier of both `zh_Hans_CN` and `zh-Hans-CN`,
  with script codes nil and `Hans`, respectively. `nslocale_sweep_scripts_a_i`
  records `ab` and nil from `ab_Cyrl`. `nslocale_sweep_scripts_j_r` records
  `jv-Latn-US` and `Latn` from `jw_Latn_US`. The target reads the script
  from the stored identifier. For the language identifier it rebuilds the language
  components, applies the legacy locale defaults, and converts the result to BCP 47
  with ICU.

- U44. `canonical_non_ascii_inputs` records empty results from all four
  canonicalizers for the tested non-ASCII scalars. The DEL input is accepted
  and the results retain DEL.
- U45. `canonical_embedded_nul_inputs` records the canonical form of the
  prefix before the first NUL for all four APIs, including an empty result for
  a leading NUL. See U49 for validation of the full input.
- U46. `canonical_length_boundary` records nonempty results for all four APIs
  at the tested lengths from 153 through 256 bytes and empty results at 1000
  bytes. The locale forms retain the uppercased long variants, while the
  language forms return `en-US` or `he-IL` for those inputs. The long keyword
  value is dropped in both forms.
- U47. `nslocale_measurement_system_for_key` records the same strings for
  direct and bridged instances. The tested `ms` keywords leave the result
  unchanged, while `measure` changes it and `rg` selects the effective region.
  `nslocale_measurement_system_by_region` records "U.K." for GB, MM and UK,
  "U.S." for LR and US, and "Metric" for the other 674 two-letter regions.
- U48. `canonical_length_cutoff` records empty results for every length from
  257 through 1000 bytes across the four ASCII shapes and all four APIs.
  Together with U46, this sets the target input limit at 256 bytes.
- U49. `canonical_bytes_after_nul` records empty results for the tested
  non-ASCII scalars on either side of NUL and for the long ASCII suffix.
  With a DEL suffix the canonicalizers return the canonical prefix.
  The target validates the entire input before C string processing.
- U50. `nslocale_measurement_system_two_letter_languages` records four U.K.
  codes (`cy`, `gd`, `kw`, `my`), three U.S. codes (`en`, `ik`, `nv`), and
  669 metric codes. `nslocale_measurement_system_three_letter_a_h`, `..._i_p`,
  and `..._q_z` enumerate the U.K. and U.S. codes and give metric counts of
  5,296, 5,296, and 6,671 respectively. Together these cover every lowercase
  ASCII code of length two or three. `nslocale_measurement_system_language_only`
  records matching direct and bridged results. The tested scripts, POSIX variant,
  `currency` and `ms` preserve the language defaults, while the tested explicit
  region, `rg` and `measure` can change the result.
- U51. `nslocale_measurement_system_unknown_measure` records matching direct
  and bridged results. The tested `measure=unknown`, `measure=xyz`, and
  `measure=us` give `Metric`, including the unknown overrides with `rg` or
  `ms` also present. `measure=uksystem` gives `U.K.` and `measure=METRIC`
  gives `Metric`. For `en_US`, `measure=U.K.` and an empty `measure` give
  the regional `U.S.` result. The tested unknown `ms` values leave the
  regional result intact.

- U52. `nslocale_measurement_system_measure_alphabet` records `U.K.` for lowercase
  `imperial` and `Metric` for uppercase `IMPERIAL`. The unknown values containing
  hyphen, underscore, digits, plus sign, slash, or an interior space return `Metric`.
  The values containing a period leave the U.S. and U.K. regional results intact.
  `nslocale_measurement_system_measure_ascii` records the complete printable ASCII
  sweep with the character between two letters. The metric result occurs for letters,
  digits, space, `+`, `-`, `/`, and `_`. All other printable characters retain the
  U.S. regional result. `nslocale_measurement_system_measure_case` records that all
  256 capitalizations of each of `ussystem` and `uksystem` select their respective
  measurement systems. `nslocale_measurement_system_measure_nonprintable` records the
  U.S. regional result for every tested control and non-ASCII scalar.
  `nslocale_measurement_system_measure_imperial_case` records `U.K.` for lowercase
  `imperial` and `Metric` for all 255 other capitalizations.
  `nslocale_measurement_system_measure_nul` records `Metric` for a NUL between
  letters, `U.K.` for a trailing NUL after `uksystem`, and `U.S.` for a NUL
  alone or after `ussystem` with a suffix. The unknown and U.K. prefixes
  show that keyword lookup reads the prefix before the first NUL.
- U53. `nslocale_measurement_system_long_language_codes` records `U.S.` for the
  four-letter language-only examples, `Metric` for `abcde` and `abcdefgh`, and different
  results for `english` (`Metric`) and `English` (`U.S.`). It also records `Metric`
  for `abcd_Latn` and `qaaa_Shaw`, and the effect of explicit region and keyword overrides.
- U54. `nslocale_measurement_system_language_scripts` records `U.K.` for Shavian
  with `en` or `und`, `U.S.` for Deseret with those languages, and `Metric` for both
  scripts with `fr`. An explicit US or GB region controls the recorded `en` examples.
  The target uses the region from ICU likely subtags when there is an explicit script
  and no region override.
- U55. `compile_Components_region_writable` records that `Components.region` is writable.
  `components_region_override` records GB after assignment over language region US.
  `components_region_clear_override` records GB from the parsed override and US after
  clearing it. `components_region_clear_override_with_currency` records that the explicit
  `jpy` currency survives clearing the region override.
  `components_region_clear_override_measurement` records `uksystem` with the GB
  override and `ussystem` after clearing it back to the US language region.
  `components_region_clear_override_explicit_measurement` records `metric` both
  before and after clearing the region override when the measurement system is
  set explicitly. The vendored implementation matches these results.

- `CharacterSet.contains(_:)` is in `api-docs/Foundation.json` under `Foundation/CharacterSet`. Its behavior is not specified here.

## Collation under a locale (general text behavior)

Sources: https://developer.apple.com/documentation/foundation/nsstring/compare(_:options:range:locale:),
https://developer.apple.com/documentation/foundation/nsstring/localizedcompare(_:), and [Col].

- What the pages state: a locale given to a comparison picks the language's rules both for
  equality and for order (some languages put an accented letter right after its base letter,
  others after the last letter); a nil locale means the system locale and not the user's;
  `localizedCompare(_:)` and its case-insensitive and "standard" siblings take the current locale,
  and a caller who wants the user's settings passes `Locale.current` explicitly.
  `Locale.Collation` names the ordering (`standard`, `searchRules`, a `co` keyword such as
  `phonebook`), and `collationIdentifier` / `collatorIdentifier` report it.
- Rule for Nashi: ordering and equality of strings under a locale are general text behavior
  (PROMPT.md §3, the text row; ADR-0155), which Nashi takes from the toolchain's ICU and the
  Swift standard library. This area specifies no rule for them and changes nothing in how strings
  are compared and sorted under a locale: that code, `String+SortComparator.swift` of the vendored
  swift-foundation among it, stays as `main` has it, so every probe `conformance/PASSING.txt`
  lists (those of `Foundation/SortDescriptor` and `Foundation/String` among them) passes as it
  does on `main`. A change of collation belongs to an item of the text areas, not to this one.
- No Apple-specific difference is recorded for collation: none of the pages cited here states one,
  and this memo marks none. The only collation probes of this area are those of U57, which ask
  whether `en_US_POSIX` given explicitly orders as the pinned current locale does.
- Consequence for the probes: a public probe of this area or of another whose golden records an
  order or an equality that the toolchain's ICU answers differently stays unchanged, unskipped and
  failing, and `docs/known-gaps.md` names it under the area with its member and "collation"
  as the kind of difference.
- The identifiers, localized names and lists of collations (`Collation.availableCollations`,
  `localizedString(forCollationIdentifier:)`, `localizedString(forCollatorIdentifier:)`) are
  locale data of this area and stay judged by their goldens as recorded under
  "Oracle observations".

The target's focused `Foundation/SortDescriptor` judge reported 195/198 PASS
with the comparator source matching `main`. It flagged three failures protected
by `conformance/PASSING.txt`: `bridge_localized_standard_width_ordering`,
`string_standard_forced_ordering`, and `string_standard_width_ordering`. The
unchanged comparator uses the locale identifier to open ICU's collator. U6 pins
the target's current identifier to `en_US_POSIX`, where main's target cache
previously supplied `en_001`.

### Explicit `en_US_POSIX` against the pinned current locale

Sources: https://developer.apple.com/documentation/swift/string/comparator,
https://developer.apple.com/documentation/swift/string/comparator/init(options:locale:order:),
https://developer.apple.com/documentation/swift/string/standardcomparator,
https://developer.apple.com/documentation/foundation/nsstring/localizedstandardcompare(_:),
https://developer.apple.com/documentation/foundation/nsstring/compare(_:options:range:locale:),
and [SF] (`String+SortComparator.swift`, `SortDescriptor.swift`).

- The documentation says that `String.Comparator(options:locale:order:)` compares with the given
  options under the given locale, and that `localizedStandardCompare(_:)` and the
  `localizedStandard` comparators use the current locale. The documentation pages do not list
  the options of the "localized standard" comparison. [SF], Apple's official OSS, defines
  `String.StandardComparator.localizedStandard` as the options `numeric`, `caseInsensitive`,
  `widthInsensitive` and `forcedOrdering`, localized. It maps the `localizedStandardCompare:`
  selector of an `NSSortDescriptor` to that comparator.
- Three probes of `Foundation/SortDescriptor` in `conformance/PASSING.txt` compare under the
  current locale. Their goldens record the following `ComparisonResult` raw values:
  `string_standard_width_ordering` gives 1 for `"Ａ2"` (fullwidth A) against `"A2"`.
  `string_standard_forced_ordering` gives 1 for `"A2"` against `"a2"` and 1 for `"a02"` against
  `"a2"`. `bridge_localized_standard_width_ordering` gives 1 for `"Ａ2"` against `"A2"` through a
  `SortDescriptor` converted from an `NSSortDescriptor` with `localizedStandardCompare:`.
  On the oracle the current locale is `en_US_POSIX` (U6).
- U57. Unspecified until the oracle answers. The public probes make the same three comparisons
  with the same strings and option set under explicit `Locale(identifier: "en_US_POSIX")`. They use
  `String.Comparator(options: [.numeric, .caseInsensitive, .widthInsensitive, .forcedOrdering],
  locale: Locale(identifier: "en_US_POSIX"))` for the two `String` probes. For the bridged probe
  they use `NSString.compare(_:options:range:locale:)` with the full range. Each pair is its own
  record, the raw value -1, 0 or 1. The open answers are:
  (a) every record is 1, as under the current locale, so strings under `en_US_POSIX` are collated
  by one rule wherever the locale comes from;
  (b) some record differs from the current locale's golden, so the explicit locale and the
  current one collate differently.
  The public probes are `explicit_posix_string_standard_width_ordering`,
  `explicit_posix_string_standard_forced_ordering`, and
  `explicit_posix_nsstring_standard_width_ordering`. The holdout covers the same width,
  case and leading-zero comparisons through the same API entry points with different inputs.
- The target judge rejected the `locale:` argument of
  `NSString.compare(_:options:range:locale:)` in the explicit-locale probe.
  The comparison needs a target overload that accepts a locale before the result can be judged.
- Rule once answered. Under (a), Nashi uses one collation rule for `en_US_POSIX`, whether the
  locale is `current` or explicit. The three `Foundation/SortDescriptor` probes pass as on `main`
  with no change specific to the current locale. Under (b), the implementation reproduces the
  difference that U57's goldens show between the current locale and the explicit one, and this
  memo cites those goldens here.
- No other collation probe is added. Any other order or equality is the toolchain ICU's (the text
  row of PROMPT.md §3). If a public probe of this area differs from its golden for another
  collation reason, it stays unchanged and failing, and `docs/known-gaps.md` names it.

## Not probed

- Aliases and script defaults beyond U39 to U43: inputs of more than three letters that no
  table of U40 lists, three-letter languages outside `iso_language_codes` and that source file in
  the `NSLocale` sweeps, scripts outside the sweeps' lists, and combinations of variants and
  keywords other than U40's.
- The exhaustive switch diagnostic for the five direction cases in the Swift 5
  language mode: the oracle builds every probe in the Swift 6 mode only, and a golden
  holds no warning. Building a `switch` over
  the five named cases with no `default` in the Swift 5 mode on the oracle host would
  settle it.
- Interpolation of unnamed raw values outside 5 and 6.
- The exact order either available-identifier API returns, and how it differs between launches:
  a probe runs in one launch, and a returned order is not a repeatable value (R20). U29 asks
  only what one launch can settle.
- The values of `current`, `autoupdatingCurrent`, `preferredLanguages` and `preferredLocales`
  under any other settings than the pin of [ENV], their change after a settings change, and
  `currentLocaleDidChangeNotification` being posted: a probe cannot change the simulator's
  settings (PROMPT.md §7.1). Inputs that would settle them: a launch with another
  `-AppleLocale`, which only the oracle host could make.
- The text of the deprecation warnings of the members deprecated in iOS 16 and of
  `NSLocale.countryCode`: compiler diagnostics, which an oracle compile probe would record; until
  then the declarations carry the deprecation version without a message.
- Legacy `measure` with non-ASCII scalars beyond the three examples in U52.
  Inserting them between letters on `en_US` would distinguish an override
  from the regional fallback.
- Behavior of `NSLocale` subclasses.
- Whether any member ends the process: no page names a precondition. If a probe ends the process
  on the oracle, only that fact, its input and the bounding inputs are recorded (R66).

## Declarations

The public target judge reported 461/461 PASS for `Foundation/Locale` with the
string comparator restored to the version on `main`. The area is listed in
`conformance/TARGET_AREAS.txt`.

On the target, `Locale`, its nested types and their members are swift-foundation's [SF], built
from `ThirdParty/swift-foundation/` without `FOUNDATION_FRAMEWORK`. That build leaves out the
whole of `Locale_ObjC.swift`. Nashi supplies the reference bridge and reference class in
`Sources/Foundation/`, where Nashi’s `CharacterSet` is available:

- `Sources/Foundation/Locale/LocaleBridging.swift`: `Locale:ReferenceConvertible`
  (`ReferenceType = NSLocale`) with the four requirements of `_ObjectiveCBridgeable`;
  `isoLanguageCodes`, `isoRegionCodes`, `isoCurrencyCodes`,
  `components(fromIdentifier:)`, `characterDirection(forLanguage:)`, `lineDirection(forLanguage:)`.
  Following [SF]’s `Locale_ObjC.swift`, `_unconditionallyBridgeFromObjectiveC(_:)`
  requires a non-nil `NSLocale` and traps on nil.
- `Sources/Foundation/Locale/LocaleExemplar.swift`: `exemplarCharacterSet` uses ICU’s
  standard exemplar set with case mappings, as in [SF]’s `Locale_ICU.swift`.
- `Sources/Foundation/Number/NSLocale.swift`: the class keeps `init(localeIdentifier:)` (which
  `NSNumber.description(withLocale:)` already uses) and implements `NSSecureCoding` with
  `init?(coder:)`, `encode(with:)` and `supportsSecureCoding`.
- `Sources/Foundation/Locale/NSLocaleMembers.swift`: the conformance to `NSCopying`
  with `copy(with:)` and the remaining members of [N]. This file extends the
  `NSLocale.Key` declared in `NSDecimalFunctions.swift` with the other 18 key constants.
- `NSLocale.LanguageDirection` aliases the target's `Locale.LanguageDirection`,
  so both names denote one type as [dir] states. The target imports an open C enum so switches see the five named cases and
  the raw-value initializer can represent 5 and 6 as recorded by
  `nslocale_language_direction_values`.

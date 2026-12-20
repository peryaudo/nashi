<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/LocalizedStrings

Spec memo for looking up localized strings in the string tables of a bundle:
`Bundle.localizedString(forKey:value:table:)`, the function `NSLocalizedString`, the `String`
initializers `init(localized:table:bundle:locale:comment:)`,
`init(localized:defaultValue:table:bundle:locale:comment:)` and `init(localized:)`, the value type
`String.LocalizationValue`, the deferred reference `LocalizedStringResource` with its
`BundleDescription`, and the protocol `CustomLocalizedStringResourceConvertible`. The tables are
`.strings` files and `.stringsdict` files in the bundle's `.lproj` directories or at its resource
root; the probes make such bundles below a temporary directory.

Every statement under "Documented behavior" is an own-words summary of the cited page; nothing is
quoted. "Unspecified: confirm with a probe" items name the inputs that make the possible answers
differ and what a probe records to tell them apart. Oracle answers are stated only under "Oracle
answers", each citing its golden `conformance/goldens/Foundation/LocalizedStrings/<name>.json` as
`[G:<name>]`; what no golden records stays under "Not probed".

## Sources

Fetched 2026-12-14, one page at a time, more than one second apart, as the page data the
documentation site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json`
for the page `https://developer.apple.com/documentation/<path>`). The exact URL of each member's
page is in `api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [LS] | https://developer.apple.com/documentation/foundation/bundle/localizedstring(forkey:value:table:) |
| [NSL] | https://developer.apple.com/documentation/foundation/nslocalizedstring(_:tablename:bundle:value:comment:) |
| [SKV] | https://developer.apple.com/documentation/swift/string/init(localized:table:bundle:locale:comment:) |
| [SDV] | https://developer.apple.com/documentation/swift/string/init(localized:defaultvalue:table:bundle:locale:comment:) |
| [SR] | https://developer.apple.com/documentation/swift/string/init(localized:) |
| [LV] | https://developer.apple.com/documentation/swift/string/localizationvalue and .../localizationvalue/init(_:) |
| [LSR] | https://developer.apple.com/documentation/foundation/localizedstringresource |
| [LSRi] | the four initializer pages under .../localizedstringresource: `init(_:table:locale:bundle:comment:)-69k32` and `-8o153`, `init(_:defaultvalue:table:locale:bundle:comment:)-1apqa` and `-8jyvr` |
| [LSRl] | .../localizedstringresource/init(stringliteral:) and .../init(stringinterpolation:) |
| [LSRp] | .../localizedstringresource/key, defaultvalue, table, bundle, locale, localizedstringresource |
| [BD] | .../localizedstringresource/bundledescription and its cases `main`, `aturl(_:)`, `forclass(_:)` |
| [CLSR] | https://developer.apple.com/documentation/foundation/customlocalizedstringresourceconvertible and its `localizedstringresource` requirement |
| [SIP] | https://developer.apple.com/documentation/swift/stringinterpolationprotocol (requirements only) |
| [RG] | Resource Programming Guide, "String Resources": https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/LoadingResources/Strings/Strings.html |
| [PL] | "Localizing strings that contain plurals": https://developer.apple.com/documentation/xcode/localizing-strings-that-contain-plurals |
| [LSF] | https://developer.apple.com/documentation/swift/string/localizedstringwithformat(_:_:) |
| [SFL] | https://developer.apple.com/documentation/swift/string/init(format:locale:_:) |
| [SWC] | Apple's official OSS `swiftlang/swift`: `include/swift/AST/DiagnosticsSema.def` and `lib/Sema/TypeCheckProtocol.cpp` (main, read 2026-12-14), the compiler's check for `appendInterpolation` |
| [BM] | This repository's memo `docs/spec/Foundation/Bundle.md` (how a bundle picks its localization; its oracle answers A-N1 to A-N4 hold for the same bundles) |

(`...` stands for `https://developer.apple.com/documentation/foundation`.)

Apple's official OSS: swift-foundation (vendored under `ThirdParty/swift-foundation`) declares
none of the names of this area; its doc comments only mention `LocalizedStringResource` in
attributed-string attributes. Its `OpenStepPlist.swift` parses the old-style (OpenStep) property
list text that a `.strings` file is written in ([RG] calls a strings file a specially formatted
property list); an implementation may use it as the generic parser, but this memo takes no fact
about iOS lookups from it.

## Scope

### The declarations

Entries of `api-docs/Foundation.json` with `"area": "Foundation/LocalizedStrings"`:

- Moved from `Foundation/TypeIndex` (they keep their compile probes there):
  `NSLocalizedString(_:tableName:bundle:value:comment:)`, `LocalizedStringResource` and
  `CustomLocalizedStringResourceConvertible` (members now transcribed, so the
  `membersTranscribed: false` marker is dropped).
- `Bundle.localizedString(forKey:value:table:)` [LS].
- `String.init(localized:table:bundle:locale:comment:)` [SKV],
  `String.init(localized:defaultValue:table:bundle:locale:comment:)` [SDV],
  `String.init(localized:)` [SR].
- `String.LocalizationValue` [LV]: the structure, `init(_:)`, the requirement witnesses
  `init(stringLiteral:)`, `init(stringInterpolation:)`, `init(from:)`, `encode(to:)`, `==`, and the
  conformances [LV] lists (`Decodable`, `Encodable`, `Equatable`, the four
  `ExpressibleBy…Literal`/`…Interpolation` protocols, `Sendable`, `SendableMetatype`;
  `Copyable` and `Escapable` hold for every type and get no entry).
- `String.LocalizationValue.StringInterpolation`: the type named in the declaration of
  `LocalizedStringResource.init(stringInterpolation:)` [LSRl]; it has no page of its own, so its
  entry points at the associated-type requirement of `ExpressibleByStringInterpolation` and lists
  only the `StringInterpolationProtocol` requirements [SIP] (`init(literalCapacity:interpolationCount:)`,
  `appendLiteral(_:)`). None of its `appendInterpolation` overloads has a documented declaration
  (see "The interpolation type and its `appendInterpolation` overloads" and `docs/known-gaps.md`);
  its one further entry is the compiler's witness, unavailable to callers and not Apple's API.
- `LocalizedStringResource` [LSR]: the four initializers [LSRi], `init(stringLiteral:)`,
  `init(stringInterpolation:)` [LSRl], `key`, `defaultValue`, `table`, `bundle`, `locale`,
  `localizedStringResource` [LSRp], the witnesses `init(from:)`, `encode(to:)`, `==`, and the ten
  conformances [LSR] lists.
- `LocalizedStringResource.BundleDescription` [BD] with `main`, `atURL(_:)`, `forClass(_:)` and the
  conformances `Sendable`, `SendableMetatype`.
- `CustomLocalizedStringResourceConvertible.localizedStringResource` [CLSR].

### Not in this area

- `String.LocalizationOptions`, `String.LocalizationValue.Placeholder` and the `options:` forms
  of `String.init(localized:…)` (replacement arrays for placeholders): a later area.
- `AttributedString.init(localized:…)` and markdown in localized values: the AttributedString
  areas.
- `Bundle.localizedAttributedString(forKey:value:table:)` and string catalogs (`.xcstrings`, which Xcode compiles at build time; a bundle made at run time
  holds no compiled catalog).
- The `#bundle` macro (a macro, not a declaration of this area).
- `String.localizedStringWithFormat(_:_:)` [LSF]: its `api-docs` entry carries the area
  Foundation/String, which owns `String`'s members; this item adds that entry and its declaration
  because the target lacked it, and this memo specifies it (below) as the means of observation of
  `.stringsdict` results.

## Documented behavior

### `Bundle.localizedString(forKey:value:table:)` [LS]

- Looks `key` up in the receiver's table `tableName`; a `nil` or empty table name means the table
  `Localizable` (file `Localizable.strings`).
- When the key is not found: if `value` is `nil` or empty the answer is `key`; otherwise it is
  `value`. (The page also covers a `nil` key, which the Swift signature cannot pass.)
- The user default `NSShowNonLocalizedStrings`, when true, makes a missed lookup log a message and
  answer the key in upper case. In the tested case the simulator uppercases the supplied
  nonempty fallback (U-K follow-up).

### `NSLocalizedString` [NSL]

- Answers what `bundle.localizedString(forKey: key, value: value, table: tableName)` answers.
  Defaults: `tableName` `nil`, `bundle` `Bundle.main`, `value` `""`. `comment` only serves
  translators and tool extraction; it never affects the answer ([NSL], [RG]).

### `String(localized:…)` [SKV] [SDV] [SR]

- `init(localized:table:bundle:locale:comment:)`: the `LocalizationValue` is both the key and the
  fallback answer when no localized string is found. `table` `nil` or empty means `Localizable`;
  `bundle` `nil` means the main bundle. `locale` is used for formatting interpolated values only;
  the page says it does not choose the language of the lookup. `comment` has no effect on the
  answer.
- `init(localized:defaultValue:table:bundle:locale:comment:)`: the key is a `StaticString`; the
  `defaultValue` is the answer when the lookup fails. Other parameters as above.
- `init(localized:)` takes a `LocalizedStringResource` and looks up the key, table and bundle it
  holds. Its page shows that changing the resource's `locale` to `fr` gives the French
  localization of the same entry — so for a resource, the locale does select the language, in
  contrast to the `locale` parameter above (U-G).

### `String.LocalizationValue` [LV]

- A localizable string usable as key and development-language value, possibly made by string
  interpolation; `init(_:)` makes one without interpolated values from a `String`, which serves as
  key and default.

### `LocalizedStringResource` [LSR] [LSRi] [LSRl] [LSRp] [BD]

- Holds a key, a default value, an optional table, a locale and a bundle description, to look the
  string up later, possibly in another process and locale.
- The `keyAndValue` initializers make the key from the localization value; the `key:defaultValue:`
  initializers take the key as a static string. Defaults: `table` `nil` (meaning `Localizable`),
  `locale` `.current`, `bundle` `.main`, `comment` `nil`. Overloads take a `Bundle` instead of a
  `BundleDescription`.
- `init(stringLiteral:)` and `init(stringInterpolation:)` use the defaults of
  `init(_:table:locale:bundle:comment:)`.
- `key: String`, `defaultValue: String.LocalizationValue`, `table: String?` are read-only;
  `bundle: BundleDescription` is get-only; `locale: Locale` is settable, and changing it before
  resolving localizes in that locale.
- `BundleDescription`: `main` (the app's main bundle), `atURL(URL)` (the bundle at a file URL),
  `forClass(AnyClass)` (the bundle of a class).
- `localizedStringResource` answers a resource describing the instance [CLSR]; for a
  `LocalizedStringResource` itself, Unspecified (U-R).

### The interpolation type and its `appendInterpolation` overloads [SIP] [LV] [LSRl]

Searched again on 2026-12-14 for ADR-0225, which assumed that a documentation page lists
the overloads. That assumption was not checked when the ADR was written:

- No page documents `String.LocalizationValue.StringInterpolation`. The page data and the
  `.md` form both answer HTTP 404 at
  `https://developer.apple.com/documentation/swift/string/localizationvalue/stringinterpolation`,
  as does the same path under `foundation/string/...`. Neither the [LV] page nor the [LSR] page
  links to the type or to any of its members. `LocalizedStringResource` has no
  `StringInterpolation` page of its own (`.../localizedstringresource/stringinterpolation` is a 404).
  Its `init(stringInterpolation:)` [LSRl] takes the `String.LocalizationValue` type, so both
  conformances share one interpolation type.
- developer.apple.com still redirects two old numeric member URLs of the type,
  `.../swift/string/localizationvalue/stringinterpolation/3867976-appendinterpolation` and
  `.../3867975-appendinterpolation`. They go to
  `.../stringinterpolation/appendinterpolation(_:options:)` and
  `.../stringinterpolation/appendinterpolation(_:format:)-5arer`. Both targets are 404s.
  So Apple once documented at least an `(_:options:)` overload and more than one `(_:format:)`
  overload (the `-5arer` suffix tells same-named overloads apart). No current source gives
  their parameter types, generic constraints or availability.
- The vendored swift-foundation and its upstream `main` branch (tree read 2026-12-14) declare
  no `String.LocalizationValue`. The upstream string-formatting code only names an internal
  `String.LocalizationValue.FormatArgument`.
- [SIP] says a conforming type supplies `appendInterpolation` methods, which must be mutating
  instance methods that return nothing or have a discardable result. The Swift compiler (Apple's
  official OSS: `swiftlang/swift`, `include/swift/AST/DiagnosticsSema.def`
  `missing_append_interpolation`, and `lib/Sema/TypeCheckProtocol.cpp`) rejects the conformance
  with an error unless the type has at least one such method that is not static and is at least
  as accessible as the type. A public `StringInterpolation` therefore needs at least one public
  `appendInterpolation`. The compiler does not accept an internal or fileprivate witness; it
  rejects that too.

As a result, no source this memo may use gives the declaration of any Apple overload, and
none is declared; they are listed in `docs/known-gaps.md` as open for want of a page. The
documented conformance stays. Following ADR-0225 as corrected on 2026-12-14, the type carries
the single witness the compiler requires and nothing more:
`appendInterpolation(_ values: Never...)`. It is public because the compiler needs that, has no
`@_spi`, and is marked `@available(*, unavailable)`, so no caller can use it. Its body is
`nashiUnimplemented("String.LocalizationValue.StringInterpolation.appendInterpolation")`. Its
entry in `api-docs/Foundation.json` cites [SIP], gives no availability on any platform, and says
in `note` that the declaration is not Apple's. A `Never` variadic parameter can only be called
with no arguments, so no interpolated value can reach it.
`LocalizedStringResource` has no interpolation type of its own (see above), so this one witness
serves both conformances.

Consequences on the target, until a documented overload is available:
- A literal without interpolations (`String(localized: "Hello")`, `let r: LocalizedStringResource
  = "Hello"`) compiles and goes through `init(stringLiteral:)`.
- A literal with an interpolated value (`"\(n) items"`) does not compile against Nashi. [LV],
  checked again on 2026-12-19, documents interpolation in `String(localized:)`. The public probe
  `string_interpolated_translation` uses an interpolated `String` and `Int` with a bundle table
  whose translated value reverses the two positional arguments. Its oracle golden records
  `7 tickets for Mina`, establishing translated lookup and substitution for these arguments.
  Under R6 that record alone does not supply the overload declarations.

### The table files [RG] [PL]

- A `.strings` table is a list of `"key" = "value";` pairs with optional C-style comments, saved as
  UTF-8 (Xcode turns it into UTF-16 in the product; a bundle made at run time keeps what was
  written). Keys are unique within a file. Values may hold format specifiers, positional `n$`
  specifiers, and backslash escapes for `"`, `\`, newline and carriage return; `\U` followed by up
  to four hexadecimal digits inserts a Unicode character.
- Each localization has one table per name in its `.lproj` directory; the default table is
  `Localizable.strings`. A table whose name ends in `.nocache` is not cached by the bundle.
- Which localization is read follows the user's language preferences through the bundle's
  localization support ([RG]; the selection itself is in [BM]).
- A `.stringsdict` table is a property list mapping a format key to a dictionary with
  `NSStringLocalizedFormatKey` (a format that names variables as `%#@name@`) and one dictionary per
  variable with `NSStringFormatSpecTypeKey` = `NSStringPluralRuleType`,
  `NSStringFormatValueTypeKey` (a format specifier such as `d`), and strings for the plural
  categories `zero`, `one`, `two`, `few`, `many`, `other` (`other` required). Lookups through
  `NSLocalizedString` and similar APIs pick the variant when the result is formatted [PL].
  The categories and their numbers per language come from the CLDR plural rules [PL] — a domain
  given by a rule table, implemented from ICU's plural rules, not recorded per number.

### Formatting a `.stringsdict` answer [LSF] [SFL] [PL]

- `String.localizedStringWithFormat(_:_:)` (a type method of `String`, iOS 8.0) substitutes the
  arguments into the format as `String(format:)` does, but with the user's current locale; it
  answers the new string. `String(format:locale:_:)` does the same with the locale passed.
- When the format is the answer of a lookup that found a `.stringsdict` entry, the formatted
  result replaces each `%#@name@` variable by the text of the plural category that the
  corresponding argument selects under the plural rules of the language [PL]. The pages do not say
  which locale's rules apply (the format's localization or the locale used for formatting), nor
  what a format string not read from a `.stringsdict` table gives for `%#@name@`.
- On the target the plural categories come from the toolchain's ICU plural rules.
  U-S and U-X record English and Russian category selection and the explicit English
  `zero` entry.

## Unspecified: confirm with a probe

Each item lists inputs and the answers that tell the possibilities apart. All fixtures are made
by the probe (see "Means of observation"); the oracle's language is English.

- U-K Fallback matrix of `localizedString(forKey:value:table:)` with `Localizable.strings` in
  `en.lproj` holding `"k" = "v";`: keys `"k"`, `"missing"`, `""`; values `nil`, `""`, `"d"`.
  Record each answer: is a present key answered `"v"` whatever `value` is; does a missing key with
  `value` `""` answer the key; does key `""` answer `""`, `value`, or something else.
- U-T Table names: `nil`, `""`, `"Localizable"` (expected equal), `"localizable"` (case: found or
  not), `"Localizable.strings"` (extension given: found or not), `"Missing"` (no file: answer
  `value`/key like a missing key, or other), a name with `/`.
- U-L Localization selection and fallback, bundles with `CFBundleDevelopmentRegion` `en` unless
  said: (a) table only in `fr.lproj` (not preferred): found or not; (b) key present in
  `Base.lproj` but not in `en.lproj`'s table: does the lookup fall through to `Base`; (c) key in
  the development region's table but not in the preferred one, development region `fr` with both
  `en.lproj` and `fr.lproj`: fall through or not; (d) table at the bundle's resource root with no
  `.lproj`; (e) root and `en.lproj` both holding the key with different values: which wins;
  (f) `en-GB.lproj` alone, and `en.lproj` + `en-GB.lproj`; (g) no `Info.plist`.
- U-F `.strings` syntax: escapes `\n`, `\t`, `\"`, `\\`, `\U00E9`, an unknown escape `\q`; `//` line
  comments; a pair without a trailing `;`; unquoted alphanumeric key and value; `"k";` with no
  value (answer the key itself or not found); duplicate key (first or last wins); a file in UTF-16
  with a byte order mark and UTF-16 without one; a file that is an XML property list dictionary; a
  binary property list; a syntax error after a valid pair (whole table lost, or pairs before the
  error kept); an empty file. Record the answer for one probe key per case.
- U-S `.stringsdict`: (a) a key only in `Localizable.stringsdict` (no `.strings`): record the raw
  answer string and `String.localizedStringWithFormat(answer, n)` for n = 0, 1, 2, 5; (b) the same
  key in both tables with different texts: which table wins in the raw answer and when formatted;
  (c) missing `other`; (d) a `.stringsdict` that is not a property list; (e) `zero` present, n = 0
  in English.
- U-D Defaults of the `String` forms: `String(localized: "missing")` answers `"missing"`;
  `String(localized: "missing", defaultValue: "D")` answers `"D"`; with an empty `defaultValue`
  (answer `""` or the key); present keys ignore the default.
- U-G Locale: bundle with `en.lproj` (`"k" = "en";`) and `fr.lproj` (`"k" = "fr";`):
  `String(localized: "k", bundle: b, locale: Locale(identifier: "fr"))` answers `"en"` or `"fr"`;
  a `LocalizedStringResource` of `"k"` at `.atURL(bundleURL)` with `locale` set to `fr`, `en`,
  `de`, `fr-CA` resolved by `String(localized:)`: which value each gives.
- U-B Bundle descriptions: `.atURL` of a file URL of the fixture bundle, of a missing directory
  (answer the default or end the process), of a non-file URL (see “Ended the process”); `.forClass` of a probe class (the
  main bundle's table); `bundle: nil` reads `Bundle.main`, whose tables the probe app does not
  ship, so the answer is the default.
- U-R Resource properties: for `LocalizedStringResource("abc")`, `LocalizedStringResource("k",
  defaultValue: "D", table: "T")` and the string-literal form record `key`, `table`,
  `String(localized: LocalizedStringResource(...))` with the key missing, `==` between two
  resources made alike and between ones that differ only in `locale`, `String(describing:)` of
  `defaultValue`, the bundle description case, whether its associated URL equals the main
  bundle URL when present, and whether `localizedStringResource` of a resource equals it.
- U-V `String.LocalizationValue`: `==` of `LocalizationValue("a")` and the literal `"a"`; JSON of
  `JSONEncoder` with sorted keys for a value, plus the encoded resource key, default value
  key, table, locale identifier and whether its encoded bundle URL equals the main bundle URL.
  Record whether decoding gives an equal value.
- U-C Caching: look a key up, rewrite the table file with another value, look up again on the
  same bundle object and on a new `Bundle(path:)` of the same directory (which Bundle answers the
  same object, [BM]); repeat with a table named `T.nocache`.
- U-X Formatting route and locale: the `.stringsdict` key of U-S formatted with
  `String(format: answer, locale: Locale(identifier: "en"), n)` for n = 0, 1, 2 (equal to
  `localizedStringWithFormat` or not), and with locale `ru` for n = 1, 2, 5, 21 when the table
  holds `one`, `few`, `many`, `other` texts (Russian categories applied, or English ones from the
  `en.lproj` table's language); and a literal `"%#@v@"` format not read from a table (left as is,
  `(null)`, or empty).
- U-X follow-ups: For both plural formatting APIs, record results at 1 and 2 for two
  lookups with identical raw text and distinct variants, and for independently constructed
  text equal to those lookups. Record how sequential and positional formats select arguments
  for ordinary fields on either side of a plural marker. Record English floating-point
  variants for 0, 1.5, -1, NaN and both infinities, and explicit Russian variants at 0 and
  5 with both `zero` and `many` present. Compare `String(format:)` and
  `String(format:locale:)` with a nil locale at 1 and 2.
- U-P Values are not formatted by lookup: `"k" = "%@ and %d%%";` is answered unchanged by
  `localizedString` and `NSLocalizedString`; record also `String(localized: "k", bundle: b)`.

- U-G follow-up: Resolve a resource for fr-CA with distinct values in fr-CA, fr and en
  tables. Record the translation to distinguish exact regional selection from language or
  development-region fallback.

- U-K follow-up: With `NSShowNonLocalizedStrings` enabled, look up an absent key with
  fallback `default`. Record the returned string and whether standard error contains the key
  during the lookup. A diagnostic delivered only to another logging sink is outside this
  observation.
- U-G follow-up: Give `count` distinct translations in `fr-CA.lproj/Localizable.strings`
  and `Base.lproj/Localizable.stringsdict`. Resolve a resource for fr-CA and record the
  raw result and its formatting with fr-CA locale and integer argument 2. These values
  distinguish selection of the regional text from selection and expansion of the Base rule.

- U-G follow-up: Put `regionalCount` only in `fr-CA.lproj/Localizable.strings` and
  `baseCount` only in `Base.lproj/Localizable.stringsdict`. Resolve `baseCount` for fr-CA
  and record the raw result and its formatting with fr-CA locale and integer argument 2.
  The raw key and the Base plural format distinguish a miss from fallback to the Base table.

## Means of observation

Probes make their bundles below a fresh directory of their own under
`FileManager.default.temporaryDirectory` (a UUID name), write `Info.plist` as XML property-list
text (with `CFBundleDevelopmentRegion` as each case needs), write `.strings` files as text in the
encoding the case names and `.stringsdict` files as XML property lists, make the bundle with
`Bundle(path:)`, look strings up, and remove the directory at the end. They record answer strings
exactly, a missing optional distinguishable from an empty string, and never record the fixture
directory's name. Lookups in `Bundle.main` only use keys no table of the probe app holds.

## Oracle answers

- U-K and U-D: A hit wins. A miss returns the supplied nonempty default or the key,
  including for an empty key. The explicit String initializer also uses the key when
  the documented fallback value is empty. [G:bundle_fallback] [G:string_main_defaults] [G:string_named_table]
- U-K follow-up: With `NSShowNonLocalizedStrings` enabled, the tested miss returns
  `DEFAULT` for the fallback `default`. The captured standard error contains no match
  for the missing key. This observation covers standard error only. [G:bundle_missing_diagnostic]
- U-T: Nil and empty names select the default. Case variants, names already carrying
  the extension, and missing tables miss. A nested name works. [G:table_names]
- U-L: The selected table does not fall through by key to Base or the development
  region. French-only and en-GB-only tables miss for the tested preferences and
  development region. English wins over en-GB when both exist. Root tables work and
  beat localized tables. English also works without Info.plist.
  [G:localization_base_key] [G:localization_development_key] [G:localization_french_only]
  [G:localization_region_only] [G:localization_region_collision] [G:localization_root_only]
  [G:localization_root_collision] [G:localization_no_info]
- U-F: BOM-marked UTF-16, XML, binary, line comments, bare words, key-only entries
  and the tested escapes work. Unknown escapes drop the backslash and the last
  duplicate wins. An empty file, an unterminated pair and unmarked UTF-16 miss.
  A completed pair survives the tested trailing invalid token.
  [G:strings_utf16_bom] [G:strings_utf16_no_bom] [G:strings_xml] [G:strings_binary]
  [G:strings_line_comment] [G:strings_unquoted] [G:strings_key_only] [G:strings_escapes]
  [G:strings_unknown_escape] [G:strings_duplicate] [G:strings_no_semicolon]
  [G:strings_syntax_error] [G:strings_empty]
- U-S: Raw lookup yields the format text and the dictionary wins a collision
  between files in the same directory.
  Formatting selects the singular or plural, honors an explicit zero entry, and
  yields `(null)` for the tested missing plural. Invalid plist data misses.
  [G:stringsdict_plural] [G:stringsdict_collision] [G:stringsdict_zero_category]
  [G:stringsdict_missing_other] [G:stringsdict_invalid_plist]
- U-X: Explicit English selects other, one, other for 0, 1, 2 in the tested table.
  Explicit Russian selects one, few, many, one for 1, 2, 5, 21 using the same
  English localization. A literal `%#@v@` is returned unchanged.
  [G:stringsdict_format_english] [G:stringsdict_format_russian] [G:format_literal_plural_marker]
- U-X follow-ups: Both formatting APIs select the variants of the individual lookup
  at 1 and 2 even when the two raw texts are equal. Independently constructed equal
  text retains the marker. [G:stringsdict_equal_format_text]
  The tested sequential and positional formats each print 17 before the marker,
  select `one:1` for the marker, and print 29 after it.
  [G:stringsdict_sequential_arguments] [G:stringsdict_positional_arguments]
  In the tested English floating-point format, 0, 1.5, NaN and both infinities select
  `other`; -1 selects `one`. The explicit `zero` form does not override the floating-point
  result at 0. In the tested Russian integer format, 0 selects the explicit `zero`
  form and 5 selects `many`. [G:stringsdict_floating_counts] [G:stringsdict_russian_zero]
  Omitted and nil locales both select `one` at 1 and `other` at 2 in the tested table.
  [G:stringsdict_nil_locale]
- U-G: The direct forms still read English when passed French. Resource resolution
  reads French for fr and fr-CA, and English for en and de.
  [G:string_lookup_locale] [G:resource_lookup_locale]
- U-G follow-up: When the bundle has fr-CA, fr and en tables containing the same
  key, a resource with locale fr-CA reads the fr-CA table. [G:resource_exact_region]
- U-G follow-up: For the key present in both the fr-CA plain table and the Base
  plural table, the fr-CA resource returns `regional %d`, which formats to
  `regional 2`. [G:resource_base_plural_collision]
- U-G follow-up: When the fr-CA plain table contains a different key, a resource for
  the Base-only plural key returns `baseCount` both raw and after formatting.
  [G:resource_base_plural_fallback]
- U-B: File URL resolution reads the fixture. A missing file URL, the tested class
  bundle and a nil Bundle in the direct initializer use the fallback. A resource
  retains a supplied file URL. A standalone description retains a non-file URL.
  [G:resource_lookup_locale] [G:resource_file_bundle_description] [G:resource_non_file_url]
  [G:resource_missing_url] [G:resource_class_bundle] [G:string_main_defaults]
- U-R: Resource defaults preserve the key or explicit fallback. The value description
  prints the arguments and key, and the default bundle describes the main bundle
  file URL. Identical constructions and self-conversion compare equal. The tested
  locale change compares unequal. [G:resource_properties] [G:resource_equality]
- U-V: A literal and equivalent constructed value compare equal. When encoded, a
  noninterpolated value has an empty arguments array and a key. Resource JSON holds
  the bundle URL, default value, key, locale and table. Both round trips compare equal.
  [G:localization_value_coding] [G:localization_value_equality]
  [G:resource_coding]
- U-C: A normal table preserves its initial values across rewrites and reopening.
  A `.nocache` table reloads. [G:table_cache] [G:table_nocache]
- U-P: Ordinary format text is returned unchanged by all three lookup entry points.
  The tested translator comment change makes no difference. [G:unformatted_lookup]
  [G:nslocalized_string_table]

## Ended the process

Oracle run `001797250903076-41ce4a65` ended in a probe that constructed and resolved
a `LocalizedStringResource` with key `nashi.fixture.absent`, default value `D`, no table,
locale `en`, and bundle description `.atURL(URL(string: "about:blank")!)`. The follow-up
run `001797250995209-3b401056` also ended when the probe constructed the same resource and
read its `bundle` property. Both runs reported that the supplied bundle URL was not a
file URL. The runs do not isolate whether construction or reading `bundle` triggers the
failure. The observed precondition for constructing and inspecting a resource with an
`.atURL` bundle description is that the URL be a file URL.

The bounding probe constructs the `BundleDescription` alone and checks its associated
URL. A nearby probe constructs a resource with a file URL and reads back its bundle
description. The existing file-URL probes resolve resources using a fixture bundle
and a missing directory.

## iOS-specific coding observation

The original resource coding golden in commit `ee91dd8681` included a
`sandboxExtensionToken` string. The portable coding probe records the resource
fields and URL equality. The token is specific to iOS sandboxing and its contents
depend on the simulator installation.

## Not probed

- The interpolation overload declarations remain undocumented. The public interpolation use
  described above has an oracle answer, but the overload declarations remain outstanding.
  See `docs/known-gaps/Foundation/LocalizedStrings.md`.

## Implementation status

The target interns each distinct plural format and its rules with its own UTF-8
storage for the process lifetime. This preserves the lookup text and lets the formatter
distinguish a lookup result from an equal literal. ICU selects the category using
the formatting locale. The target selects one source directory for both table files
and sends missing-string diagnostics to syslog.
Resource coding records the actual bundle URL on the target,
which has no iOS sandbox extension token.

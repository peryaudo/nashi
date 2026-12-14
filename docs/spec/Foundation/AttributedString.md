<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/AttributedString

Spec memo for the area `Foundation/AttributedString` (PROMPT.md §7.6 step 2). It covers the value
type `AttributedString` as far as Foundation's own attribute scope goes: its initializers, the
character, Unicode-scalar and run views, whole-string and ranged attribute access, merging and
replacing attributes, `AttributeContainer`, appending, inserting, replacing and removing text,
indices and ranges, equality and hashing, and the conversion to and from `NSAttributedString`.
Everything below is a summary in our own words; pages are cited by URL and not quoted. The pinned
oracle is iOS 26.2 (`oracle/ORACLE_ENV.json`). The public oracle results are summarized below.

## Sources

The pages were read in their JSON form
(`https://developer.apple.com/tutorials/data/documentation/<path>.json`) on 2026-12-14. Every page
of a member named in `api-docs/Foundation.json` for this area is that entry's `url`; the table
names the pages the statements below rest on.

| Tag | Source |
|---|---|
| D-type | https://developer.apple.com/documentation/foundation/attributedstring |
| D-sub | https://developer.apple.com/documentation/foundation/attributedsubstring |
| D-proto | https://developer.apple.com/documentation/foundation/attributedstringprotocol |
| D-mut | https://developer.apple.com/documentation/foundation/attributedstringattributemutation |
| D-cont | https://developer.apple.com/documentation/foundation/attributecontainer , `…/attributecontainer/builder` |
| D-merge | https://developer.apple.com/documentation/foundation/attributedstring/attributemergepolicy |
| D-chars | https://developer.apple.com/documentation/foundation/attributedstring/characters , `…/unicodescalars` |
| D-runs | https://developer.apple.com/documentation/foundation/attributedstring/runs-swift.property , `…/runs-swift.struct`, `…/runs-swift.struct/run` |
| D-whole | https://developer.apple.com/documentation/foundation/attributedstring/subscript(dynamicmember:)-34zdf , `…/subscript(dynamicmember:)-9modq`, https://developer.apple.com/documentation/foundation/attributedstringprotocol/subscript(_:)-4thnp |
| D-idx | https://developer.apple.com/documentation/foundation/attributedstring/startindex , `…/endindex`, the nine `index(…)` pages under D-proto |
| D-ns | https://developer.apple.com/documentation/foundation/attributedstring/init(_:)-1fru0 , `…/init(_:including:)-9no47`, `…/init(_:including:)-puv0`, https://developer.apple.com/documentation/foundation/nsattributedstring/init(_:) , `…/nsattributedstring/init(_:including:)-9gogq`, `…/init(_:including:)-8iy4i` |
| D-dict | https://developer.apple.com/documentation/foundation/attributecontainer/init(_:) , `…/init(_:including:)-2mw0o`, `…/init(_:including:)-28n0g`, https://developer.apple.com/documentation/swift/dictionary/init(_:)-6rac8 , `…/init(_:including:)-7afz2`, `…/init(_:including:)-8ls7v` |
| D-range | https://developer.apple.com/documentation/swift/range/init(_:in:)-24465 , `…/init(_:in:)-612lr`, `…/init(_:in:)-75xo3`, https://developer.apple.com/documentation/swift/string/index/init(_:within:)-379kg , https://developer.apple.com/documentation/foundation/attributedstring/index/init(_:within:) |
| D-objc | https://developer.apple.com/documentation/foundation/objectivecconvertibleattributedstringkey |
| D-scope | https://developer.apple.com/documentation/foundation/attributescopes , `…/attributescopes/foundationattributes`, `…/attributedynamiclookup`, `…/scopedattributecontainer`, `…/attributedstringkey`, `…/attributescope` |
| D-md | https://developer.apple.com/documentation/foundation/instantiating-attributed-strings-with-markdown-syntax , https://developer.apple.com/documentation/foundation/attributedstring/markdownparsingoptions |
| D-codable | https://developer.apple.com/documentation/foundation/attributescopecodableconfiguration , https://developer.apple.com/documentation/foundation/encodablewithconfiguration/encode(to:configuration:) , https://developer.apple.com/documentation/foundation/decodablewithconfiguration/init(from:configuration:) |
| D-swift | requirement pages under https://developer.apple.com/documentation/swift/ (`customstringconvertible/description`, `equatable/==(_:_:)`, `hashable/hash(into:)`, `encodable/encode(to:)`, `decodable/init(from:)`) |
| OSS | swift-foundation at the vendored commit (ADR-0041), `Sources/FoundationEssentials/AttributedString/` of https://github.com/swiftlang/swift-foundation/tree/5fa10afe2b806f979c8a888e8bdeef0b321bf33c (in the repository under `ThirdParty/swift-foundation`) |

## Scope

`api-docs/Foundation.json` holds 230 entries with `"area": "Foundation/AttributedString"`. The type
entries `AttributedString`, `AttributedSubstring`, `AttributedStringProtocol` and `AttributeScope`
moved here from `Foundation/TypeIndex` (ADR-0131 Decision 1) and keep their compile probe.

- `AttributedString`: `init()`, `init(_:)` from an `AttributedSubstring`, the three
  `init(_:attributes:)` (`String`, `Substring`, a `Character` sequence), `init(stringLiteral:)`,
  the two `init(_:including:)` from another attributed string or substring, `setAttributes(_:)`,
  `mergeAttributes(_:mergePolicy:)`, `replaceAttributes(_:with:)`, the range subscript,
  `characters`, `unicodeScalars`, `runs`, `startIndex`, `endIndex`, `insert(_:at:)`,
  `removeSubrange(_:)`, `replaceSubrange(_:with:)`, `append(_:)`, the two `+` and two `+=`, the two
  dynamic-member subscripts; the nested `AttributeMergePolicy` (`keepCurrent`, `keepNew`),
  `CharacterView`, `UnicodeScalarView`, `Runs`, `Runs.Run`, `Runs.AttributesSlice1` with the three
  single-key/position subscripts of `Runs`, `Index` and `Index.init(_:within:)`; the conformances
  D-type lists that are Foundation's or the standard library's, with `description`, `==`,
  `hash(into:)`, `encode(to:)`, `init(from:)` and the two configuration requirements as
  requirement entries.
- `AttributedSubstring`, `AttributedStringProtocol` (every member D-proto lists except `utf8` and
  `utf16`), `AttributedStringAttributeMutation`.
- `AttributeContainer`: `init()`, the three dictionary initializers, the key subscript, the three
  dynamic-member subscripts and the static builder subscript, `merge(_:mergePolicy:)`,
  `merging(_:mergePolicy:)`, `Builder` and `Builder.callAsFunction(_:)`, its conformances.
- The Foundation scope: `AttributeScopes`, `AttributeScopes.foundation`,
  `AttributeScopes.FoundationAttributes` with the five plain attributes `link`, `languageIdentifier`,
  `imageURL`, `alternateDescription`, `replacementIndex` and their key types; `AttributeScope`,
  `AttributedStringKey` (`name`, `Value`, `description`), `AttributeDynamicLookup` (its key-type
  subscript and its `FoundationAttributes` dynamic member), `ScopedAttributeContainer`.
- The bridge: `AttributedString.init(_:)` and the two `init(_:including:)` from
  `NSAttributedString`; `NSAttributedString.init(_:)` and the two `init(_:including:)` from
  `AttributedString`; the three `AttributeContainer` and three `Dictionary` initializers between a
  container and `[NSAttributedString.Key: Any]`; `Range.init(_:in:)` from an `NSRange`, and the two
  conversions of ranges and `String.Index` between a string and an attributed string;
  `ObjectiveCConvertibleAttributedStringKey`.
- Declared as unimplemented traps (see "Markdown" and "Encoding"): the nine Markdown initializers,
  `AttributedString.MarkdownParsingOptions` with its two initializers, five properties and the
  enums `FailurePolicy` and `InterpretedSyntax`; `AttributeScopeCodableConfiguration` and the
  configuration-based coding requirements of `AttributedString` and `AttributeContainer`.

Not here, although D-type or a page it links lists them (each is either a later area or
`docs/known-gaps.md`): the localized initializers and `FormattingOptions`/`LocalizationOptions`,
`LocalizedStringResource`, `inflected()` and automatic grammar agreement; the
`transformingAttributes` family and `SingleAttributeTransformer`; `UTF8View`, `UTF16View` and the
`utf8`/`utf16` properties; `DiscontiguousAttributedSubstring`, the `RangeSet` and
`AttributedTextSelection` members, `transform(updating:body:)`, `Index.isValid(within:)`,
`AttributeContainer.filter(…)`, `AttributeRunBoundaries`, `AttributeInvalidationCondition` and the
three newer `AttributedStringKey` requirements (`inheritedByAddedText`, `invalidationConditions`,
`runBoundaries`); `Runs.AttributesSlice2` to `AttributesSlice5` and their subscripts; the formatting
attributes of the Foundation scope (`numberFormat`, `dateField`, `personNameComponent`,
`measurement`, `byteCount`, `durationField`, `writingDirection`) and the ones swift-foundation
builds only for Apple's framework (the presentation intents, `markdownSourcePosition`,
`listItemDelimiter`, the inflection and localized-argument attributes, `possessorMorphology`); the
scopes of UIKit, SwiftUI, AppKit, accessibility, speech, translation and Core Text;
`MarkdownDecodableAttributedStringKey`, the `Codable…AttributedStringKey` protocols;
`AdaptiveImageGlyph`, `LineHeight`, `TextAlignment`, `WritingDirection`, `Transferable` and the
App Intents conformances. `NSRange.init(_:in:)` from a range of attributed-string indices has no
documentation page (`docs/known-gaps.md`).

### Target implementation

The vendored swift-foundation provides the value type, its views, attribute containers,
scopes, ordinary coding and String index conversions (OSS, `AttributedString*.swift`,
`AttributeContainer.swift`, `Conversion.swift`). Nashi implements the Objective-C
bridges in `Sources/Foundation/AttributedString/AttributedStringConversion.swift`
using typed storage and UTF-16 index conversions from the vendored type (ADR-0099).
The Markdown and configured coding declarations trap.

## Documented behavior

Numbered for probes (`dN`). "Docs" means the page of the tag says so.

### Creating

- d1 (D-type, `init()`): an empty attributed string has no characters and `startIndex == endIndex`
  (D-idx).
- d2 (`init(_:attributes:)`): the text of the string, substring or character sequence gets the
  container's attributes throughout; the container defaults to an empty one.
- d3 (`init(stringLiteral:)`): a literal makes a string without attributes.
- d4 (`init(_:)` from a substring): a new string with the substring's characters and attributes.
- d5 (`init(_:including:)` from another attributed string): the docs say only that the scope is
  associated with the result; what it does to attributes outside the scope is U19.

### Attributes on the whole

- d6 (D-whole): the key subscript and the key-path dynamic member read a value only when the
  attribute is present with one equal value over the whole string or substring; otherwise they
  answer `nil`. Writing through them sets (or with `nil` removes) the attribute over the whole
  text. The scope dynamic member (`str.foundation`) gives a `ScopedAttributeContainer` holding only
  the attributes that are uniform over the whole text.
- d7 (D-mut, `setAttributes(_:)`): the string's attributes become exactly those of the container.
- d8 (`mergeAttributes(_:mergePolicy:)`, D-merge): attributes of the container are added; where an
  attribute exists on both sides with different values, `keepNew` (the default) takes the
  container's value and `keepCurrent` keeps the string's.
- d9 (`replaceAttributes(_:with:)`): where the text carries the attributes of the first container,
  they are replaced by those of the second.
- d10 (D-proto): `settingAttributes`, `mergingAttributes`, `replacingAttributes` return a new
  `AttributedString` with the same effect as the mutating methods, leaving the receiver alone.
- d11 (D-sub): the same operations on a substring obtained by subscripting a string in place
  (`str[range].link = url`) change the base string; a substring held in a variable is a copy, and
  changing it leaves the base string unchanged.

### Views

- d12 (D-chars): `characters` is a view of the text as `Character`s, `unicodeScalars` as Unicode
  scalars; both are bidirectional and range-replaceable, and text inserted or appended through
  them takes the attributes present at the insertion point.
- d13 (D-runs): `runs` is a bidirectional collection of runs; a run is a maximal stretch whose
  attributes are identical, and runs begin and end where the attributes change. A `Run` has
  `range` and `attributes`, and the key subscript and dynamic members read one attribute of the
  run.
- d14 (D-runs, the single-key subscripts of `Runs`): `runs[\.link]` (or with a key type) is a
  collection of pairs of the attribute's optional value and a range, cut only where that one
  attribute changes. The position subscript gives the run containing an index.

### Ranges and indices

- d15 (D-idx): `startIndex` and `endIndex` are the first position and the position past the end.
- d16 (D-idx): `index(_:offsetByCharacters:)`, `…offsetByUnicodeScalars:`, `…offsetByRuns:` and the
  six `index(after…:)`/`index(before…:)` step by characters, scalars or runs. Stepping after a run
  from an index lands on the start of the next run; stepping before a run lands on the start of the
  run preceding the one the index begins.
- d17 (D-proto, `range(of:options:locale:)`): the range of the first match of the searched text
  under the string comparison options and locale, or `nil` when absent.
- d18 (D-sub, `base`): the attributed string the substring was cut from.

### Changing the text

- d19 (`insert(_:at:)`, `append(_:)`, `+`, `+=`, `replaceSubrange(_:with:)`): the text and its
  attributes are inserted, appended or substituted; `removeSubrange(_:)` deletes the range.

### Equality, hashing, description

- d20 (D-proto, `==`): attributed strings and substrings compare across both types. The docs do
  not say what equality compares; OSS compares character by character together with their
  attributes, independent of how runs were cut (U5, U6).
- d21 (D-swift): equal values hash equally. Nothing else about the hash is specified.
- d22: `description` of `AttributedString`, `AttributeContainer`, `Runs` and `Run` exists through
  `CustomStringConvertible`; its text is not documented (U1, U2).

### AttributeContainer

- d23 (D-cont): a container stores attributes outside a string; the key subscript and dynamic
  members read and write one attribute; `merge` and `merging` follow d8's policy.
- d24 (D-cont, `Builder`): `AttributeContainer().link(url)` and the static form
  `AttributeContainer.link(url)` return a new container with the attribute set, so calls chain.

### Foundation scope

- d25 (D-scope): `link` and `imageURL` carry a `URL`, `languageIdentifier` and
  `alternateDescription` a `String`, `replacementIndex` an `Int` (OSS: the value types and the
  names `NSLink`, `NSLanguage`, `NSImageURL`, `NSAlternateDescription`, `NSReplacementIndex`).
  `AttributeDynamicLookup` makes them reachable by dot syntax on strings, substrings, runs and
  containers.

### Conversion

- d26 (D-ns): `AttributedString(nsStr)` and `NSAttributedString(attrStr)` use every attribute
  scope of the SDK; the `including:` forms consider only the keys of the given scope and drop the
  others (for `AttributedString(_:including:)` the docs say so explicitly). The scoped forms are
  `throws`; what makes them throw is U21.
- d27 (D-dict): `AttributeContainer(dict)` uses all SDK scopes; the `including:` forms keep only
  keys of the scope. `Dictionary(container)` is the reverse.
- d28 (D-objc): a key without `ObjectiveCConvertibleAttributedStringKey` is converted to
  Objective-C by casting its value to `AnyObject` and back by casting to `Value`; a conforming key
  converts through its two static methods.
- d29 (D-range): `Range(nsRange, in: attributedString)` maps UTF-16 offsets to an index range and
  is failable; `Range(stringRange, in: attributedString)`, `Range(attributedRange, in: string)`,
  `String.Index(_:within:)` and `AttributedString.Index(_:within:)` map positions between a string
  and an attributed string with the same text and are failable.

## Questions for the oracle

Each item names the answers a probe tells apart.

- U1 `String(describing:)` of an `AttributedString`: record the whole text for the empty string,
  one run without attributes, one run with `link`, two runs, a run with two attributes (the order
  of keys inside a run block), and a value of each Foundation attribute type. Answers differ in the
  braces, indentation, separators and key order.
- U2 the description of an `AttributeContainer` (empty, one key, two keys), of `Runs` and of one
  `Run`; recorded whole.
- U3 the run count of `""` (0 or 1) and of a string without attributes (1).
- U4 coalescing: after setting the same `link` on two adjacent ranges separately, is `runs.count`
  1 or 2? After removing the only attribute of a middle range, do the runs merge again?
- U5 does equality ignore run cutting (a string built by appending two equally attributed parts ==
  one built in one piece)? Expected true by OSS; recorded.
- U6 equality and canonical equivalence: `"é"` precomposed vs `"e\u{301}"` with no attributes; true
  or false; and the same pair with `characters.count` and `unicodeScalars.count`.
- U7 `AttributedSubstring == AttributedString` with the same text and attributes, and a substring
  compared with an unequal-range substring of the same base.
- U8 hash: equal values give equal `hashValue` within one process (assert equality only); a string
  and its substring of the same content.
- U9 insertion inheritance (d12): inserting a plain `Character` through `characters` at index 0,
  in the middle of a run, at a run boundary and at `endIndex`; which run's attributes the new
  character takes (the preceding character's, the following one's, or none at index 0).
- U10 `insert(_:at:)` and `append(_:)` of an `AttributedString` without attributes into an
  attributed one: the inserted text keeps no attributes (not inherited), or inherits.
- U11 `replaceAttributes(_:with:)` when a run carries the first container's attributes plus others
  (replaced or not), when it carries only some of them (left alone or not), and when the first
  container is empty.
- U12 `mergeAttributes` with a container whose value equals the current one; `keepCurrent` where
  the string has no value yet (the new value is added).
- U13 the whole-string read (d6) on `""` (nil or a value set before); writing on `""` then reading.
- U14 `range(of:)` with `.caseInsensitive`, `.backwards`, `.anchored`, `.diacriticInsensitive`,
  an empty needle (nil or an empty range), a needle that crosses runs, and in a substring (offsets
  relative to the base string).
- U15 `index(afterRun:)` from an index in the middle of a run; `index(beforeRun:)` from the start
  of the second run and from inside it; `index(_:offsetByRuns:)` with negative distance.
- U16 indices of a substring: `startIndex` of `str[r]` equals `r.lowerBound`; `base` gives the
  whole string with the substring's changes applied when changed in place.
- U17 `Runs.subscript(position)` with an index inside a run: whether `run.range` is the whole run
  or clipped at the index; the same on a substring's runs (clipped at the substring's bounds or
  not).
- U18 unicode-scalar edits: replacing a single scalar inside a multi-scalar character through
  `unicodeScalars` (the attributes of the new scalar, and `characters.count` after).
- U19 `AttributedString(_:including:)` from another attributed string with a scope that lacks an
  attribute the source has: kept or dropped.
- U20 conversion to `NSAttributedString`: the key and value class of each Foundation attribute
  (`NSLink` as `NSURL` or `URL`, `NSLanguage` as a string, `NSReplacementIndex` as an `NSNumber`),
  the attribute ranges in UTF-16 units for text with surrogate pairs, and an empty string.
- U21 conversion from `NSAttributedString`: an unknown key (dropped silently by the default form);
  a known key with a value of the wrong class (dropped, kept as is, or thrown by the `including:`
  forms, and the error's domain and code); `NSLink` given as a `String` instead of a URL.
- U22 `AttributeContainer([:])`, a dictionary with one known and one unknown key; `Dictionary(c)`
  of a container with `link` (key and value type).
- U23 `Range(NSRange, in:)`: `location == NSNotFound`, a range past the end, a range that splits a
  surrogate pair (nil, or an index inside the pair), and on a substring (offsets relative to the
  substring or to the base).
- U24 `String.Index(_:within:)`/`AttributedString.Index(_:within:)` for a position inside a
  multi-scalar character and for `endIndex`.
- U25 copy on write: mutating a copy leaves the original unchanged (expected; recorded).
- U26 `AttributedStringKey.name` of each Foundation key type as the oracle prints it.

- U27 (D-chars): inserting a plain scalar through `unicodeScalars` at the start, at a
  boundary between runs with different languages, or at the end. Record the resulting
  run texts and languages to distinguish inheritance from either neighboring run
  and insertion with no attributes.

### Ends of the process

The oracle process ended while evaluating `Range(invalidRange, in: value)` for the plain
`AttributedString("abc")`, where `invalidRange` was `NSRange(location: 1, length: Int.max)`.
The location and length must have a sum representable as an `Int`. The bounding probes
keep the sum representable by decreasing either length or location by one, or end the
range exactly at the end of the text with the original location
(`u23_nsrange_maximum_length`, `u23_nsrange_maximum_end`, `u23_nsrange_exact_end`; their goldens
are not yet recorded). Nashi must end the process for the same input rather than return nil.

Other candidate ends of the process, not yet observed: an index past `endIndex` given to the range
subscript, `insert(_:at:)` or `index(_:offsetBy…:)`; a range of one string used on another,
unrelated string; `index(afterCharacter: endIndex)`. Each needs a bounding probe that stays inside
the bounds and returns normally.

## Markdown

D-md documents nine initializers from a `String`, `Data` or a file URL, with or without a scope,
and `MarkdownParsingOptions` (`allowsExtendedAttributes`, `interpretedSyntax` with `full`,
`inlineOnly`, `inlineOnlyPreservingWhitespace`, `failurePolicy` with `throwError` and
`returnPartiallyParsedIfPossible`, `languageCode`, and from iOS 16
`appliesSourcePositionAttributes`). The parser, the presentation-intent attributes it produces and
the source positions are not in the vendored build. The initializers and option accessors have trap bodies and are named in
`docs/known-gaps.md`. The public probes check their declarations. The two enums are documented as
`RawRepresentable` without a stated raw type; they are declared without it (known gap). The two
initializers of `MarkdownParsingOptions` both take only defaulted parameters, so `.init()` must
resolve to one of them; the build of the declarations is the check.

## Encoding

`AttributedString` is `Codable` and, with `AttributeScopeCodableConfiguration`, coded with a
configuration; `AttributeContainer` too (D-type, D-cont, D-codable). Neither the encoded form nor
the configuration is documented beyond the existence of the requirements. Both configured coding entry points on each type trap. Ordinary `AttributedString`
coding uses the vendored run encoder and decoder with the Foundation scope (OSS,
`AttributedStringCodable.swift`). Public probes check the declarations.

## Oracle answers

- U1–U2. Empty text describes as an empty string. Plain and linked runs print the
  text followed by a brace block, with a tab before each attribute line. A newline
  separates runs. Containers print the brace block alone. See `u1_string_description_*`,
  `u2_container_description_*`, `u2_run_description_*` and `u2_runs_description_*`.
- U3–U4. Empty text has zero runs. Plain nonempty text has one. Adjacent equal
  attributes coalesce after independent assignments and after removal.
  See `u3_run_count_*` and `u4_coalescing_*`.
- U5–U8. Equivalent run cuts compare equal. Precomposed and decomposed é compare
  equal with one character each and different scalar counts. A slice equals its
  same-content copy and differs from the altered or unequal-range slice. The
  recorded equal values have equal hashes. See `u5_run_cut_equality_*`,
  `u6_canonical_equality_*`, `u7_slice_equality_*` and `u8_equal_hashes_*`.
- U9–U10. Character insertion at a boundary extends the preceding run, and
  insertion at the start extends the first run. Plain attributed-string insertions
  and appends remain plain. See `u9_character_inheritance_*` and `u10_plain_insertion_*`.
- U11–U13. Replacement matches extra attributes and an empty filter, while a partial
  match retains its attributes. Merging adds missing values and retains equal ones.
  After writing an attribute on empty text, reads still return nil. See
  `u11_replace_matching_*`, `u12_merge_match_*` and `u13_empty_read_*`.
- U14–U15. The empty search returns nil. Matches may cross runs, and slice offsets
  refer to the base. The inside-run steps land on the next and previous run starts.
  See `u14_find_empty`, `u14_find_across_runs`, `u14_find_slice` and `u15_run_step_*`.
- U16–U19. Slice bounds match the base range; in-place edits appear on the base.
  Position lookup gives the full run clipped to the slice. The three tested scalar
  edits retain the language. A restricted scope drops the replacement index. See
  `u16_slice_indices_*`, `u17_position_run_*`, `u18_scalar_replacement_*` and
  `u19_scope_filter_*`.
- U20. The empty bridge has length zero. The five keys use NSURL, NSString and
  NSNumber values. The leading supplementary scalar's range covers two UTF-16
  units. See `u20_bridge_empty` and `u20_bridge_utf16_*`.
- U21–U22. Unknown keys are omitted. NSLink accepts a URL string. The tested wrong
  class is dropped by the default initializer and throws NSCocoaErrorDomain 4866
  in the scoped form. The dictionary bridge exports NSURL for NSLink. See
  `u21_bridge_wrong_or_unknown_*` and `u22_container_dictionary_*`.
- U23–U24. NSNotFound and a past-end range return nil. Slice locations start at
  the slice's lower bound. The split surrogate produces a range with a lower
  bound that fails conversion to String.Index in the probe. The tested interior
  position fails conversion and the start and end round-trip. See
  `u23_nsrange_*` and `u24_index_conversion_*`.
- U25–U26. The original survives edits through the copy's text, attributes and
  views. The five key names match d25. See `u25_copy_on_write_*` and `u26_key_name_*`.

### Not probed

- The oracle disagreed across runs for `u1_string_description_all_types` and
  `u1_string_description_multiple_keys`. The quarantined records can be replaced
  by measuring individual description lines independently of their order.
- Exercise d28 with a scoped custom key whose converters change the value's type
  and can throw. Record both directions and the scoped error.
- Exercise `Range.init(_:in:)` with a negative location and with a negative
  length. Record whether each gives nil or ends the process. (An end offset that
  overflows `Int` ends the process; see "Ends of the process".)
- Bridge an NSAttributedString whose attributes change between the surrogate
  halves of a supplementary scalar. Record the resulting scalar's attributes.
- Record the default and scoped `AttributeContainer` conversions of
  `NSReplacementIndex` given an NSNumber containing NaN, either infinity,
  a fractional value, or an integer beyond Int.max. For each, record the
  accepted integer or the omitted value and any scoped error.

## Holdout coverage

The holdout uses different inputs for construction, text views and edits, attribute reads and
writes, container operations, run boundaries and equality, searching and index conversions,
descriptions and hashing, scope filtering, copy on write, and the Objective-C conversions.
Each behavior also has a public probe.

## Follow-up oracle questions

- U1: The oracle quarantined two public probes when the order of attributes in a run's
  description varied across runs. The replacements record the opening and closing lines and a
  sorted array of the verbatim attribute lines. Sorting preserves each line's spacing, key,
  and value while ignoring the order.
- D-objc and U22: Use a scoped custom key whose Swift value is an `Int` and whose Objective-C
  value is an `NSString` with a prefix. Probe the two conversion directions independently,
  including a converter throwing in each direction.
- U23: Check whether a negative UTF-16 location or a negative length gives a nil range or
  ends the process.
- U21: Put a Foundation attribute boundary between the UTF-16 halves of a supplementary
  scalar. Record the Swift scalar and its attributes when both halves have different values
  and when only the trailing half has a value.
- U22: Give the default and Foundation-scoped container initializers an `NSNumber` holding
  NaN, positive infinity, negative infinity, a fractional value, or the first unsigned
  integer above `Int.max`. Record the optional converted integer and any scoped error.
- D-md: Record each Markdown option case's raw value and the raw type on the oracle. The
  target declarations need the documented `RawRepresentable` conformances for these probes
  to compile there. The probes exercise the enum values without initializing a parser.

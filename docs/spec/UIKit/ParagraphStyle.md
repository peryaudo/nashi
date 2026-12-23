<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/ParagraphStyle

Spec memo for `NSParagraphStyle`, `NSMutableParagraphStyle` and `NSTextTab` as values, with the
enumerations and option types their members use. What a style does to a layout belongs to later
areas. Every statement under "Documented behavior" is an own-words summary of the cited page;
where a golden disagrees, the golden decides.

## Sources

Read 2026-12-22, at most one page per second, in the JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`. The URL of each member's page is
the `url` of its entry in `api-docs/UIKit.json`. `D` stands for
`https://developer.apple.com/documentation`.

| Tag | Page |
|---|---|
| [PS] | D/uikit/nsparagraphstyle and the pages of its members |
| [MPS] | D/uikit/nsmutableparagraphstyle and the pages of its members |
| [TT] | D/uikit/nstexttab and the pages of its members |
| [TA] | D/uikit/nstextalignment and its cases and initializers |
| [LB] | D/uikit/nslinebreakmode and its cases |
| [WD] | D/uikit/nswritingdirection and its cases |
| [LS] | D/uikit/nsparagraphstyle/linebreakstrategy-swift.struct and its members |
| [AK] | D/appkit/nsparagraphstyle/headerlevel, .../tighteningfactorfortruncation, .../texttabtype, D/appkit/nstexttab/init(type:location:), .../tabstoptype |
| [TB] | D/uikit/nstextblock, D/uikit/nstextlist |

## Scope

The entries of `api-docs/UIKit.json` with `"area": "UIKit/ParagraphStyle"`.

- Every member listed by [PS], [MPS] and [TT] has an entry, as do `NSTextAlignment`,
  `NSLineBreakMode`, `NSWritingDirection`, `NSParagraphStyle.LineBreakStrategy` and
  `NSTextTab.OptionKey`.
- `headerLevel`, `tighteningFactorForTruncation`, `NSTextTab.init(type:location:)` and
  `tabStopType` are listed by the UIKit pages but their own pages [AK] name macOS only. Their
  entries have no iOS availability and nothing is declared for them. The nested type
  `NSParagraphStyle.TextTabType` (macOS only, deprecated) has no entry.
- `NSTextBlock` and `NSTextList` are only the element types of two properties here. Their entries
  are in `UIKit/TypeIndex`; this area does not construct them.
- `NSAttributedString.Key.paragraphStyle` is a member of a Foundation type and is not part of this
  area. Archiving (`encode(with:)`, `init(coder:)`) is inventoried but is not part of this area's
  behavior.

## Documented behavior

### Classes and conformances

- `NSParagraphStyle` subclasses `NSObject`; `NSMutableParagraphStyle` subclasses it. Both conform to
  `NSCopying`, `NSMutableCopying`, `NSSecureCoding`, `Equatable`, `Hashable` [PS][MPS]. The mutable
  page also lists `Sendable`; the immutable page does not.
- `NSTextTab` subclasses `NSObject` and conforms to `NSCopying`, `NSSecureCoding`, `Equatable`,
  `Hashable`, not to `NSMutableCopying` [TT]. It has no setters.
- iOS availability: the two style classes 6.0, `NSTextTab` 7.0; `tabStops`, `defaultTabInterval`,
  `textLists` 7.0; `lineBreakStrategy`, `allowsDefaultTighteningForTruncation`,
  `setParagraphStyle(_:)`, `addTabStop(_:)`, `removeTabStop(_:)` 9.0; `usesDefaultHyphenation` 15.0.

### Defaults

`NSParagraphStyle.default` [PS]: natural alignment; 12 left-aligned tab stops spaced 28.0 points
apart; word wrapping; every other value 0.0. Single pages add: `lineHeightMultiple`,
`maximumLineHeight`, `paragraphSpacingBefore`, `defaultTabInterval`, `hyphenationFactor` 0;
`allowsDefaultTighteningForTruncation` false; `lineBreakStrategy` empty; natural is the default
writing direction [WD].

### Properties

Each is read-only on `NSParagraphStyle` and settable on `NSMutableParagraphStyle` [PS][MPS].
Lengths are in points.

| Property | Type | Documented meaning and range |
|---|---|---|
| `alignment` | `NSTextAlignment` | natural becomes left or right by the direction of the paragraph's first script |
| `firstLineHeadIndent`, `headIndent` | `CGFloat` | from the leading margin; nonnegative |
| `tailIndent` | `CGFloat` | positive: from the leading margin; zero or negative: from the trailing margin |
| `lineHeightMultiple` | `CGFloat` | used only when positive |
| `minimumLineHeight`, `maximumLineHeight` | `CGFloat` | nonnegative; maximum 0 means no limit |
| `lineSpacing`, `paragraphSpacing`, `paragraphSpacingBefore` | `CGFloat` | nonnegative (the pages say so for the first two) |
| `tabStops` | `[NSTextTab]` | sorted by location; the mutable property is an implicitly unwrapped optional |
| `defaultTabInterval` | `CGFloat` | tabs past the last stop fall at its integer multiples, when positive |
| `textBlocks`, `textLists` | arrays | nested, outermost first |
| `lineBreakMode` | `NSLineBreakMode` | |
| `lineBreakStrategy` | `LineBreakStrategy` | ignored by layout in single-line modes |
| `hyphenationFactor` | `Float` | valid from 0.0 to 1.0 |
| `usesDefaultHyphenation` | `Bool` | when true it affects what `hyphenationFactor` returns for a stored 0.0 [MPS] |
| `allowsDefaultTighteningForTruncation` | `Bool` | |
| `baseWritingDirection` | `NSWritingDirection` | natural is resolved by the user's language preference |

### Mutation

- `setParagraphStyle(_:)` replaces all the receiver's subattributes with those of the argument [MPS].
- `addTabStop(_:)` adds a stop; `removeTabStop(_:)` removes the first stop whose location and type
  equal the argument's [MPS].

### Text tabs

- `init(textAlignment:location:options:)`, `options` defaulting to empty; `location` is relative to
  the back margin; `alignment`, `location`, `options` are read back [TT].
- `OptionKey.columnTerminators` has a character-set value (`NSCharacterSet`); tab and newline are
  implied terminators; the option is optional [TT].
- `columnTerminators(for:)` gives the terminators of a locale, `nil` meaning the current locale; the
  set serves to make a decimal tab stop [TT].

### Writing direction of a language

`defaultWritingDirection(forLanguage:)` takes an ISO language or language-region name; `nil` gives
the direction derived from the user's defaults [PS]. The pages give no table, so the domain must be
recorded whole (every ISO 639-1 code, written as a literal list in the probe).

### Enumerations and option set

- `NSTextAlignment`: `left`, `center`, `right`, `justified`, `natural`; `Int` raw values. On arm64
  iOS and in the simulator `center` is 1 and `right` is 2; the other values are not stated [TA].
  `init(_:)` converts a `CTTextAlignment` [TA].
- `NSLineBreakMode`: `byWordWrapping`, `byCharWrapping`, `byClipping`, `byTruncatingHead`,
  `byTruncatingTail`, `byTruncatingMiddle` [LB]. Raw values are not stated.
- `NSWritingDirection`: `natural`, `leftToRight`, `rightToLeft` [WD]. Raw values are not stated.
- `LineBreakStrategy`: an `OptionSet` over `UInt` with `pushOut`, `hangulWordPriority` (iOS 14),
  `standard` (iOS 14) [LS]. Raw values are not stated.
- `OptionKey`: a `String`-backed key [TT]; the string is not stated.

## Unspecified: confirm with a probe

- U1. Raw values of every case of the three enumerations, of the three strategy members, and the
  string of `OptionKey.columnTerminators`; whether `standard` is a union of the other two.
- U2. `init(rawValue:)` of each enumeration for a value with no case (e.g. -1, 99): `nil`, or a
  value that keeps the raw value.
- U3. Default tab stops: the 12 locations (first at 0 or at 28), their `alignment` raw values and
  `options`.
- U4. Each property of `default`, of `NSParagraphStyle()` and of `NSMutableParagraphStyle()`
  (including `lineBreakStrategy`, `usesDefaultHyphenation`, `baseWritingDirection`, `textLists`,
  `textBlocks`); whether two reads of `default` are the same object; its dynamic class.
- U5. Setting a negative value on each "nonnegative" property: stored, clamped to 0, ignored, or
  the process ends. Likewise `hyphenationFactor` outside 0...1, and a negative
  `lineHeightMultiple` or `defaultTabInterval`. One probe per possible end of process.
- U6. NaN and infinity in a `CGFloat` setter: stored or altered.
- U7. `hyphenationFactor` read with `usesDefaultHyphenation` true, for stored 0.0 and 0.5.
- U8. `tabStops` setter with unsorted input: order kept or sorted; equal locations: order among
  them; duplicates kept or merged. The same for `addTabStop(_:)` (appended at the end or inserted
  by location, onto the default 12 and onto an empty array).
- U9. `removeTabStop(_:)` with an equal but distinct tab; with equal location and other alignment;
  with other options only; with two equal stops; with no match.
- U10. Assigning `nil` to the mutable `tabStops`: empty array, the default 12, or `nil` read back.
- U11. `copy()` of an immutable style: same instance or new; `copy()` of a mutable style: its class
  and whether later mutation of the source shows; `mutableCopy()` of each: class, independence.
- U12. `setParagraphStyle(_:)` with `default` after every property was changed; with itself; with a
  source whose tab array is changed afterwards.
- U13. `isEqual` and `==`: between a mutable and an immutable style with the same values; styles
  differing in exactly one property (one case per property, so that an ignored property shows);
  equal values reached by different setters; a style against `nil` and another type.
- U14. `hash`: equal for equal styles; whether it changes with each property; its value for
  `default` is recorded only if stable between runs.
- U15. `NSTextTab` equality and hash across alignment, location, and options; `copy()` identity;
  `init` with natural, justified and right alignment (what `alignment` reads back); negative
  location; whether `options` is returned as given.
- U16. `columnTerminators(for:)` for `nil`, `en_US`, `de_DE`, `fr_FR`, `ar_SA`: which of `.`, `,`,
  `\u{066B}`, tab and newline are members.
- U17. `defaultWritingDirection(forLanguage:)` for every ISO 639-1 code; for `nil`, `""`, an unknown
  code, `he-IL`, `en_US`, a script subtag (`az-Arab`, `pa-Arab`, `pa-Guru`), uppercase input, and
  the old codes `iw`, `ji`, `in`; whether any answer is `natural`.
- U18. Whether `textBlocks`, `NSTextBlock` and `NSTextList` compile with the oracle's SDK (their
  pages give iOS 6 and 7), and whether `NSParagraphStyle` and `NSMutableParagraphStyle` are
  `Sendable` to the compiler.
- U19. `description` of a style and of a tab is not specified by any page read; a probe of it is
  optional.

## What the oracle's build refused

These are facts of the oracle's compiler and override the pages (PROMPT.md §7.5). The `api-docs`
entries are corrected.

- `NSTextBlock` is not found in scope, and `textBlocks` is not a member of `NSParagraphStyle` or
  `NSMutableParagraphStyle`. The three entries have no iOS availability, and nothing should be
  declared for them. The two probes that named them were removed. `NSTextList` and `textLists`
  build.
- `NSMutableParagraphStyle` does not satisfy a `Sendable` requirement: the conformance of
  `NSParagraphStyle` to `Sendable` is unavailable in iOS (`@_nonSendable(_assumed)`). The
  `NSMutableParagraphStyle:Sendable` entry is removed. `SendableMetatype` is still required by
  `compile_NSMutableParagraphStyle_sendable`.

## Declarations

`Sources/UIKit/NSParagraphStyle.swift`. Points where they may differ from Apple's and what settles
them:

- The enumerations are Swift enums with no assigned raw values; `rawValue` and `init(rawValue:)`
  trap until U1 and U2 are answered. If U2 shows that unknown values are kept, an enum cannot
  express it and the shape of `UIModalPresentationStyle` (a struct) is the alternative.
- `NSMutableParagraphStyle.tabStops` is declared `[NSTextTab]`, not `[NSTextTab]!`, because the
  read-only property it overrides is not optional. The implementer must make assignment of `nil`
  compile (the toolchain may allow the optional override for an `@objc` member).
- `NSTextAlignment.init(_:)` is not declared (see the known gaps).

## Probes

The public probes are in `conformance/probes/UIKit/ParagraphStyle/`. The holdout set repeats a sample of the public behaviors with other inputs.

- `column_terminators_current_locale` and `writing_direction_nil` record what the oracle host's
  standing locale and language settings give; no probe changes them.
- `writing_direction_iso_639_1` records every ISO 639-1 code (including the withdrawn `bh`);
  `writing_direction_other_inputs` covers regions, scripts, case and old codes.
- Each possible end of process from a negative value has its own `negative_*` probe.
- `tab_stops_nil` needs `tabStops` to accept `nil` (see "Declarations").

## Not probed

`description` (U19), archiving, the macOS-only members, and everything a style does to layout.
`NSTextList` is never constructed, so only empty `textLists` arrays are probed.

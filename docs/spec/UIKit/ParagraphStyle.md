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

## Unspecified: what the oracle answered

Probe names are files of `conformance/probes/UIKit/ParagraphStyle/`.

- U1. `NSTextAlignment` left 0, center 1, right 2, justified 3, natural 4; `NSLineBreakMode` 0...5 in
  the order listed above; `NSWritingDirection` natural -1, leftToRight 0, rightToLeft 1
  (`raw_values_*`). `pushOut` 1, `hangulWordPriority` 2, `standard` 0xFFFF, not their union
  (`line_break_strategy_values`). The key's string is `NSTabColumnTerminatorsAttributeName`
  (`option_key_values`).
- U2. A value with no case gives a value that keeps it (`unknown_raw_values`).
- U3. 12 left-aligned stops at 28, 56 ... 336 with no options (`default_tab_stops`).
- U4. Every property of `default` and of both `init()`s is zero, false or empty, but natural
  alignment, natural direction, word wrapping and the 12 stops. `default` is one object of exactly
  `NSParagraphStyle` (`default_values`, `init_*_values`, `default_identity`).
- U5. Negative values are stored as given, and so is a factor above 1 (`negative_*`,
  `hyphenationFactor_above_one`). The pages' "nonnegative" is not enforced.
- U6. NaN and infinity are stored (`set_nan`, `set_infinity`).
- U7. With `usesDefaultHyphenation`, a stored 0 reads 0.9 and a stored 0.5 reads 0.5
  (`default_hyphenation_reading`). A stored -0.0 also reads 0.9; -0.5 and NaN read as stored (same
  probe).
- U8. The setter keeps the given order (`tab_stops_unsorted`, `tab_stops_equal_locations`): the
  simulator contradicts "sorted by location". `addTabStop(_:)` puts a stop after those at its
  location, in a sorted array (`add_tab_stop_to_default`, `add_tab_stop_to_empty`). Added to
  90, 20, 55, a stop at 40 goes before 55, and added to 30, 90, 10 it goes to the end: after the
  last stop, from the end, that is no farther from the margin (`add_tab_stop_unsorted`). A NaN
  location goes to the front (`add_tab_stop_nan_location`).
- U9. `removeTabStop(_:)` removes the first stop equal to the argument, options included; another
  alignment or other options match nothing (`remove_tab_stop_*`). The page names only location and
  type.
- U10. Assigning `nil` restores the default 12 stops (`tab_stops_nil`).
- U11. `copy()` of an immutable style is itself; of a mutable one, a new immutable style.
  `mutableCopy()` is always a new, independent mutable style (`copy_*`, `mutable_copy`).
- U12. `setParagraphStyle(_:)` makes every getter read as the argument's (`set_paragraph_style_replaces`),
  but with itself as argument `allowsDefaultTighteningForTruncation` becomes false
  (`set_paragraph_style_self`). The receiver is then unequal to a style whose getters all agree
  with it, with an equal hash (`equality_by_different_routes`, `set_paragraph_style_replaces`).
  It equals its copies, another receiver of the same source and a style that replaced from it;
  later setters do not end the difference from an unreplaced style (`replaced_style_equality`).
- U13. Equality ignores the class and compares every property (`equality_*`): tab stops in their
  order and the stored hyphenation factor, so an unset factor and an explicit 0.9 differ though
  both read 0.9. A style holding NaN equals itself but not its copies (`equality_by_different_routes`).
- U14. Of the properties, only alignment, the two head indents and the tab stops changed the hash
  in `equality_single_property`. Equally many stops at other locations or alignments gave one hash.
- U15. A tab is equal by alignment, location and options; tabs that differ only in an option's value
  have one hash, as do tabs with one option each under different keys. `copy()` is the receiver; `init` keeps every alignment and a negative location
  (`tab_equality`, `tab_copy`, `tab_init_values`, `tab_options_round_trip`). A tab at NaN equals
  itself, which its copy is, but not another tab at NaN; their hashes are equal
  (`equality_by_different_routes`).
- U16. One character: the locale's decimal separator, `.` for `en_US` and for `nil` on the oracle
  host and for `de_CH` and `es_MX`, `,` for `de_DE`, `fr_FR` and `en_DE`, U+066B for `ar_SA`
  (`column_terminators_*`).
- U17. Right to left for `ar dv fa he ks ps sd ug ur yi` of the ISO 639-1 codes, left to right for
  the others; never natural (`writing_direction_*`). swift-foundation's
  `Locale.Language.characterDirection` gives each recorded answer, and Nashi uses it.
- U18. Answered by the build below.
- U19. Not probed.
- U20. `supportsSecureCoding` is true for both style classes and `NSTextTab` (`secure_coding_support`).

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

`Sources/UIKit/NSParagraphStyle.swift`.

- The three enumerations are structs with static members, as `UIModalPresentationStyle` is,
  because an enum cannot keep an unknown raw value (U2).
- `NSMutableParagraphStyle.tabStops` is `[NSTextTab]!`, so that `nil` can be assigned, and
  `NSParagraphStyle.tabStops` is `[NSTextTab]`. An override cannot add the optionality, so the
  mutable one is a second property (`@_nonoverride`) over the same storage.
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

## Choices not yet settled by a golden

Where Nashi had to choose:

- What sets a style apart after `setParagraphStyle(_:)` is not observable. Nashi keeps a mark
  that equality compares, copies carry and setters leave (`replaced_style_equality`).
- The hash counts the tab stops and no more of them; a tab's hash counts its options.
- `defaultWritingDirection(forLanguage:)` outside the recorded inputs follows
  swift-foundation; for `nil` Nashi uses the current locale's language.
- `columnTerminators(for:)` of other locales follows their decimal separator, and traps when a
  locale has none.

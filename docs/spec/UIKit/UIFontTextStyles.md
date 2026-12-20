<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIFontTextStyles

Spec memo for `UIFont`: the fonts of the text styles, the system font by size and weight, its bold variants, fonts by name, and
the metrics a font reports. Statements under "Documented behavior" are own-words summaries of the cited pages. The oracle has not
run for this area; the only oracle answers here are those of `UIKit/SystemFontMetrics`, recorded earlier.

## Sources

Read 2026-12-19, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
`U` stands for `https://developer.apple.com/documentation/uikit`, `F` for `U/uifont`, `D` for `U/uifontdescriptor`.

| Tag | Page |
|---|---|
| [font] | F |
| [style] | F/textstyle and its member pages |
| [weight] | F/weight and its member pages |
| [width] | F/width and its member pages |
| [pref], [prefTraits] | F/preferredfont(fortextstyle:), F/preferredfont(fortextstyle:compatiblewith:) |
| [sys], [sysWeight] | F/systemfont(ofsize:), F/systemfont(ofsize:weight:) |
| [bold] | F/boldsystemfont(ofsize:) |
| [name], [names] | F/init(name:size:), F/fontname, F/familyname, F/familynames, F/fontnames(forfamilyname:) |
| [byDesc] | F/init(descriptor:size:) |
| [withSize] | F/withsize(_:) |
| [metrics] | F/pointsize, F/ascender, F/descender, F/leading, F/capheight, F/xheight |
| [line] | F/lineheight |
| [constants] | F/labelfontsize, F/buttonfontsize, F/smallsystemfontsize, F/systemfontsize |
| [desc] | D, D/pointsize, D/postscriptname |
| [traits] | D/symbolictraits-swift.struct, D/symbolictraits-swift.property, D/withsymbolictraits(_:) |
| [key] | https://developer.apple.com/documentation/foundation/nsattributedstring/key/font |
| [size] | https://developer.apple.com/documentation/foundation/nsstring/size(withattributes:) |

The other member pages of `UIFont` were read for their declarations only. Each is the `url` of its entry.

## Scope

- Implemented by this area: `preferredFont(forTextStyle:)`, the same with nil traits, `systemFont(ofSize:)`,
  `systemFont(ofSize:weight:)`, `boldSystemFont(ofSize:)`, the bold variant of any of these through the font descriptor,
  `init(name:size:)` for a registered font, `withSize(_:)`, `pointSize`, `ascender`, `descender`, `leading`, `lineHeight`,
  `capHeight`, `xHeight`, `fontName` and `familyName` of a font made by name, equality, `TextStyle`, `Weight`, and the measurement
  of one line with `NSString.size(withAttributes:)` under `NSAttributedString.Key.font`.
- The text styles the first app uses are title, headline, callout, caption, caption2, footnote and body, which in UIKit are
  `title1`, `headline`, `callout`, `caption1`, `caption2`, `footnote`, `body` ([trial](system-font-trial.md)).
- `NSString.size(withAttributes:)` is here because the `SystemFont/` tolerance of PROMPT.md §7.3 applies to a text measurement,
  and no other API of this area measures text.
- Ownership (ADR-0186): this area holds `UIFont`, `UIFont.TextStyle`, `UIFont.Weight` and `UIFont.Width` whole.
  `UIFontDescriptor` and its `SymbolicTraits` stand under `UIKit/UIFontDescriptor` with `membersTranscribed` false, and only the
  members named here are entered.
- What traps or is not declared is in [the gaps file](../../known-gaps/UIKit/UIFontTextStyles.md).

## Declarations

- Platforms for which a page gives no version are left out of `availability`. `rawValue`, `<`, `copy(with:)`, `encode(with:)`,
  `supportsSecureCoding`, `isEqual(_:)` and `hash` have no page under these types; their entries carry `requirementOf` and the
  page of the protocol.
- The pages show the constants as `static let`. The trapping declarations are computed; the implementation may store them.
- `preferredFont(forTextStyle:)` and the other factories are class functions [pref]. `UIFont` is not isolated to an actor, and
  a font may be used from several threads [font].
- `compileProbe` is null on every new entry: the probe author writes the compile probes and names them there.

## Documented behavior

Fonts
- D1. A font is immutable. Asking for a font may give back an existing object with the same characteristics [font].
- D2. `preferredFont(forTextStyle:)` gives the system font for a style, scaled for the content size category the user chose [pref].
  The variant with traits takes them from the argument [prefTraits]. What nil traits mean is not said; see S4.
- D3. The metrics of one style at one size can differ between devices: more height is reserved where a preferred language uses a
  script such as Thai or Hindi [pref].
- D4. `systemFont(ofSize:weight:)` gives the system font at the size and weight. A weight that no face of the family has is served
  by the nearest face [weight]. The size must be above 0 [sys].
- D5. `boldSystemFont(ofSize:)` gives the interface font in boldface [bold]. No page says which weight that is; see S7.
- D6. `init(name:size:)` takes the full name of a face [name]. The initializer is failable; when it gives nil is not said, see S11.
- D7. `init(descriptor:size:)` gives a font that matches the descriptor. A size above 0 takes precedence over the size in the
  descriptor [byDesc]. So 0 is the way to keep the size of the descriptor; S9 is to confirm it.
- D8. `withSize(_:)` gives the same font at another size [withSize].

Metrics
- D9. `pointSize` is the size asked for [font]. For a font with a matrix it is the effective vertical size [metrics].
- D10. `ascender` is the offset of the top from the baseline. `descender` is the offset of the bottom and is
  negative where it lies below the baseline [metrics].
- D11. `lineHeight` is approximately the ascender plus the magnitude of the descender plus the leading [line]. S10 asks how it
  departs from that sum.
- D12. `capHeight` and `xHeight` are the heights of a capital letter and of a lowercase x; `leading` is additional space between
  lines. All are in points [metrics].
- D13. The size constants are in points, without a number on their pages [constants].

Descriptors
- D14. `fontDescriptor` describes the font. `withSymbolicTraits(_:)` gives a new descriptor that differs only in its traits; the
  result is optional [traits]. The app-side way to the bold variant of a text style is thus
  `UIFont(descriptor: font.fontDescriptor.withSymbolicTraits(.traitBold)!, size: 0)`.
- D15. In the traits the lower 16 bits are for the typeface, the upper 16 for the appearance of the font [traits].

Measurement
- D16. The value under `.font` is a `UIFont`. Without it text is set in Helvetica at 12 points [key].
- D17. `size(withAttributes:)` gives the size of the box that the drawn string takes. It may be fractional [size].

## Oracle answers

From `conformance/goldens/UIKit/SystemFontMetrics/` (`title`, `headline`, `callout`, `caption`, `caption2`, `footnote`, `body`),
made with explicit traits of the category `.large` on the pinned device.

- O1. Point sizes: title1 28, headline 17, callout 16, caption1 12, caption2 11, footnote 13, body 17.
- O2. `ascender`, `descender` and `lineHeight` of each are in the table of the [trial](system-font-trial.md). The descender is negative.
- O3. For all six strings of each style the height from `size(withAttributes:)` is the font's `lineHeight`, not rounded.
- O4. Headline and body have equal size and vertical metrics, and every string is wider in headline.

Read from these by this memo: at all six sizes the values equal, within the six decimals recorded, the size times 1950/2048
(ascender), -494/2048 (descender) and 2444/2048 (line height). So the vertical metrics are linear in the size there and are not
rounded to points or pixels, and the line height is the sum without any leading. That the rule holds for other sizes and other
weights is a hypothesis; S5 and S6 test it.

## The system font on the target

The target has no Apple font. These are choices of Nashi, not statements about Apple.

- T1. The family is Liberation Sans, with its regular and bold faces, as the [trial](system-font-trial.md) settles. The advances of
  the glyphs, the kerning and the shaping are those of the face, unchanged.
- T2. The vertical metrics that `UIFont` reports for a system font are the observed ones, by the linear rule above, not those of
  Liberation Sans. The trial names this as what removes the height differences from layout. If S5 or S6 disproves the rule at a size
  or weight, what the goldens show there replaces it.
- T3. `leading`, `capHeight` and `xHeight` of a system font follow S5 in the same way.
- T4. The regular face serves the weights below semibold, the bold face semibold and above. `headline` uses the bold face: O4 shows it
  wider than body, and in the trial that face meets the size allowance for five strings of six and the regular one for two. The
  other six styles use the regular face. S8 asks for the weights.
- T5. By the trial's counts this choice puts 30 of the 42 recorded strings within the allowance: title1 5 of 6, headline 5, callout 6,
  caption1 2, caption2 2, footnote 4, body 6. The trial has no shaping, so the numbers of the target may differ. No correction of the
  widths may be fitted to single strings or goldens (PROMPT.md §2.3.1). A probe that the choice cannot meet goes to the gaps
  file with its numbers.
- T6. The face is part of what Nashi needs at run time. It must be found without a test path such as `conformance/fonts/` and without
  a registration by the app, and a face that cannot be found must trap, not be replaced by another font in silence.
- T7. `fontName` and `familyName` of a system font are not matched: the target has another font. They trap until an area
  needs them.

## How the probes are to record

- System-font text goes under `conformance/probes/UIKit/SystemFont/`, as `text` records: only those are judged by the loose
  tolerance, and there the number of lines must match. A single line gives one line with its whole range, the width and the height of
  `size(withAttributes:)`. One style in each probe, and few strings in each, so that T5 shows which text fails.
- Point sizes and vertical metrics of system fonts are `value` records, compared at 1e-6 in either area.
- Test fonts go under `conformance/probes/UIKit/UIFontTextStyles/`. The oracle's host carries BIZ UDGothic regular and bold only;
  the lookup of the file and the check of the face follow "How the public probes find the font" in
  [LineMeasure](../CoreText/LineMeasure.md).
- The content size of the device stays as it is. Nothing is recorded that names the system font's face, except the truth of a
  comparison.

## Unspecified: confirm with a probe

Constants
- S1. The raw value of all 13 text styles, recorded whole as text: no rule gives them. `init(rawValue:)` with an unknown
  text keeps it, and the style made from the raw value of `body` equals `body`.
- S2. The raw values of the 9 weights and of the 4 widths, recorded whole as bits: no rule gives them. The order by `<` follows the raw
  value, or the order of the names.
- S3. The four size constants, recorded whole. The raw value of `NSAttributedString.Key.font`: `NSFont`, as `kCTFontAttributeName`
  has, or another text. The raw values of `traitBold` and `traitItalic`.

Text styles
- S4. `preferredFont(forTextStyle:)` for all 13 styles, recorded whole: point size, ascender, descender, line height, leading, cap
  height, x-height. The seven of O1 equal the recorded values if the device stands at `.large`, or differ if it does not. The same
  with nil traits: equal to the font without the argument, or not.

System font
- S5. `systemFont(ofSize:)` at 9, 10, 11, 12.5, 17, 19, 20, 28, 34 and 100: the seven metrics. Linear in the size with the factors of "Oracle
  answers" and unrounded, or with a step at some size. The default weight is regular: equal as an object to
  `systemFont(ofSize:weight:)` with `.regular`, or not.
- S6. The seven metrics at 17 for each of the 9 weights: equal for all, or changing with the weight.
- S7. `boldSystemFont(ofSize: 17)` against `systemFont(ofSize: 17, weight:)` for each of the 9 weights: which one is equal as an
  object, and which one gives the same width for "Population: 123,456,789". Bold, semibold, or none.
- S8. The same comparison for `headline` and for `body`, by width only: a text-style font may be unequal as an object although
  its widths agree.
- S9. The bold variant by D14, for `body`, `title1` and `headline`: the descriptor is nil or not; size 0 keeps the point size of the style, or gives
  another; a size of 20 wins over it; the traits of the result contain `traitBold`; the vertical metrics equal those of
  the style, or not. Its widths equal those of `systemFont` at that size in semibold, in bold, or in neither. For `headline`, whether
  `symbolicTraits` contains `traitBold` before the change. `traitBold` assigned to a font that is bold already changes nothing, or
  the weight.

Fonts by name (BIZ UDGothic, exactly)
- S10. Both faces at 12.5, 13, 17 and 20: the seven metrics. CoreText gives at 20 an ascent of 17.59765625 and a descent of 2.40234375
  with leading 0 (LineMeasure, U1). `UIFont` gives the same numbers with the descender negative, or rounded ones. The line height is the sum,
  20 at 20, or the rounded-up extent of one line, 21 (LineMeasure, U28). At 12.5 and 13 the sum equals the size and a
  rounded value does not at 12.5.
- S11. `init(name:size:)` with the PostScript name, the family name, the full name, the PostScript name in lower case, an unknown name and
  the empty name: nil, or a font, by its `fontName` where that is one of the test faces. CoreText always gives a font
  (LineMeasure, D1), so nil for the unknown name tells the two apart.
- S12. `fontName` and `familyName` of both faces. The bold variant of the regular face by D14: the bold face, nil, or
  the regular face again.
- S13. `size(withAttributes:)` with both faces at 12.5, 13 and 20: the width is the unrounded sum of the advances, or rounded up. The height is
  `lineHeight`, or CoreText's suggested height. For "Countries", the empty string, "ab   " with its trailing spaces counted or not,
  and "aa\nbb", whose height is two line heights or two baseline steps and an extent.

Objects
- S14. Two fonts of the same name and size, two of the same style, and two of the same system size and weight: equal, with equal hashes.
  Unequal where the size, the face or the weight differs. Record equality, not identity, since D1 leaves the reuse of objects open.
- S15. `withSize(_:)` from 20 to 13 for a BIZ face, for `body` and for a bold system font: equal to the font made at 13 directly, by `==` and
  by all metrics. `copy()` equals the font.

## Not probed

- Sizes of 0 and below, NaN and infinity in the factories and in `init(name:size:)`: the pages ask for a size above 0. Inputs that would settle
  them: `systemFont(ofSize: 0)` and `UIFont(name: "BIZUDGothic-Regular", size: -1)`, each in a probe of its own.
- A value under `.font` that is not a `UIFont`, for example a `String`.
- Text without `.font`: it needs Helvetica, which is no test font. `("ab" as NSString).size(withAttributes: nil)` would settle it.
- Other content size categories and a preferred language of D3, which change the device or need `UITraitCollection`'s initializers.

## Probe coverage

The public set records S1–S15. The system-font width comparisons in S7–S9
record equality of measured widths, without recording the face of a system
font. Each of the seven first-app styles has independent single-line
measurements under `UIKit/SystemFont`, using the strings from the trial.
The named-font probes register and check the BIZ faces as described in
LineMeasure, and restore successful explicit registrations on Darwin.

The holdout coverage samples system metrics at other sizes and weights,
preferred-style metrics and nil-trait equivalence, named-font metrics,
measurement and resizing, and single-line system-font text with other
strings. Its full sources are under `conformance/holdout/`.

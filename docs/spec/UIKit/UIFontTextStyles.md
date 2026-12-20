<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIFontTextStyles

Spec memo for `UIFont`: the fonts of the text styles, the system font by size and weight, its bold variants, fonts by name, and
the metrics a font reports. Statements under "Documented behavior" are own-words summaries of the cited pages. The oracle has run for this area and SystemFont. The earlier UIKit/SystemFontMetrics observations also apply.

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

## Oracle answers from the area

- S1: `style_raw_values` records all 13 strings with prefix UICTFontTextStyle.
  Large title ends in Title0 and subheadline in Subhead. `style_raw_roundtrip`
  preserves unknown strings and matches body.
- S2: `weight_raw_values` and `width_raw_values` record the full domains as
  single-precision constants widened to CGFloat. `weight_ordering` and
  `width_ordering` show ascending raw-value order and custom raw value 0.125.
- S3: `size_constants` records label 17, button 18, small system 12 and system
  14. `attribute_key` records NSFont. `symbolic_trait_values` records bold 2
  and italic 1.
- S4: The thirteen `preferred_*` metric records give the complete default-style
  domain. The companion `preferred_nil_*` records show equality with the
  nil-traits factory. Leading depends on style and may be negative.
- S5–S6: `system_metrics_small`, `system_metrics_fractional`,
  `system_metrics_large` and `system_weight_metrics` confirm the ascent,
  descent and line-height factors at their recorded sizes and weights. Leading
  is zero for those system factories. Cap height is size times 1443/2048.
  X-height changes with both size and weight. For example regular at 17 has
  1078 design units per 2048, while regular at 100 has 1040. The complete
  named-weight domain at 17 is recorded by `system_weight_metrics`. The
  default system factory equals regular in `system_default_weight`.
- S7–S9: `bold_weight_comparison` and `headline_weight_comparison` record
  width equality with semibold only. The bold factory is unequal to every
  weighted factory. `body_weight_comparison` records width equality with
  regular only. `descriptor_bold_body`, `descriptor_bold_headline` and
  `descriptor_bold_title1` record a nonnil bold descriptor, the original
  size when size is zero, and size 20 when specified. Headline already has
  the bold trait. The title1 bold descriptor agrees in the recorded width
  with bold rather than semibold. The two replacement faces cannot express
  all the distinct widths compared by these probes.
- S10–S13: The `named_metrics_*` records show fractional BIZ metrics and
  line height equal to point size. `named_lookup` records case-insensitive
  PostScript, full and family name matches and nil for unknown or empty names.
  `named_face_regular`, `named_face_bold` and `named_descriptor_bold` record
  the family and face names and successful bold descriptor conversion.
  `named_measure_*` record unrounded widths, trailing spaces included, a
  nonzero height for empty text and two line heights for two lines.
- S14–S15: `named_equality`, `system_equality` and `preferred_equality`
  record characteristic-based equality and equal hashes. `named_resize`,
  `preferred_resize` and `bold_resize` record copy equality and equality
  of resized fonts. Preferred body leading scales with its original size
  in the recorded resize. Preferred lineHeight excludes leading, even
  when leading is nonzero, qualifying D11.

The default-style table and named-weight ratios in the implementation come
from these public records. The ratios observed at 17 are used provisionally
for other system sizes. This does not establish the optical-sizing rule.

## Not probed

- A value under `.font` that is not a `UIFont`, for example a `String`.
- Text without `.font`: it needs Helvetica, which is no test font. `("ab" as NSString).size(withAttributes: nil)` would settle it.
- Other content size categories and a preferred language of D3, which change the device or need `UITraitCollection`'s initializers.

## Probe coverage

The public set records S1–S18. The system-font width comparisons in S7–S9
record equality of measured widths, without recording the face of a system
font. Each of the seven first-app styles has independent single-line
measurements under `UIKit/SystemFont`, using the strings from the trial.
The named-font probes register and check the BIZ faces as described in
LineMeasure, and restore successful explicit registrations on Darwin.

The holdout coverage samples system metrics at other sizes and weights,
preferred-style metrics and nil-trait equivalence, named-font metrics,
measurement and resizing, and single-line system-font text with other
strings. Additional samples cover intermediate optical sizes, custom weights
and resizing across the optical-size transition. Its full sources are under
`conformance/holdout/`.


## Additional unspecified behavior

- S16. Does the normalized x-height change continuously, in design-unit
  steps, or at discrete optical-size boundaries? The `system_xheight_*`
  probes sample every named weight across 8–100 points, with denser
  sampling near 19–28 points. Custom raw weights between named values and
  beyond the named range distinguish interpolation from nearest-weight
  selection. Resizing from both sides of the transition to the same
  destination compares the result's x-height with that of a direct factory
  call. The oracle must establish the rule before the metric can be
  generalized to unmeasured sizes and weights.
- S17. The system, weighted system, bold system and registered-name
  factories each get independent calls with zero, negative, NaN,
  positive infinity and negative infinity. The probes record availability
  for the failable named factory and all seven metrics if a font is
  returned. Finite values are numbers and nonfinite metrics are classified
  as strings, so the recorder can distinguish defaulting, clamping and
  propagation. If a call ends the oracle process, the result will need
  the R64 follow-up before a precondition can be inferred.
- S18. An unknown raw text style is passed to each preferred-font factory
  in isolation. The seven metrics and equality with body distinguish
  fallback to the known default from another returned font.

## Width distinctions and replacement-family coverage

The S7–S9 public goldens retain exact width-equality observations for
the original system family. They distinguish regular, semibold, bold, and neither of
the two compared weights. The body comparison identifies regular alone. The bold
factory and headline identify semibold alone. The bold descriptors
of body and headline at their default size identify semibold alone,
and the title1 descriptor identifies bold alone. At an explicit
20 points the body descriptor identifies semibold alone, the headline
descriptor identifies neither semibold nor bold, and the title1
descriptor identifies bold alone.

T1 and T4 select two physical Liberation Sans faces and preserve their
native advances. Consequently all named weights mapped to each face
have the same width at the same size. The exact equality arrays cannot
all match the oracle with this mapping. S7–S9 remain in the public set
as observations of the Apple behavior. Separate descriptor metric
probes and a bold-factory object-equality probe allow these behaviors
to be judged independently of the widths. The test-font measurements
remain exact and the SystemFont text measurements retain their existing
tolerance.

Resolving the residual width-equality failures requires a planner
decision about the replacement-family constraint or acceptance of the
documented difference under the system-font goal. The current
replacement choice permits no string-specific adjustments or
golden-derived width correction. No existing width-equality check or
comparison tolerance has been changed.

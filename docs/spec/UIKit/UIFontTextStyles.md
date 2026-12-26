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
- The text styles the first app uses, by `docs/first-app.md`, are title, headline, subheadline, callout, footnote, caption and
  caption2, in UIKit `title1`, `headline`, `subheadline`, `callout`, `footnote`, `caption1`, `caption2`; body, the style of text
  without a font, belongs to them. The [trial](system-font-trial.md) measured these without `subheadline`.
- The named weights it uses are light (`Font.Weight.light`), bold (`Text.bold()`) and, without a weight, regular.
- `NSString.size(withAttributes:)` is here because the `SystemFont/` tolerance of PROMPT.md §7.3 applies to a text measurement,
  and no other API of this area measures text.
- Ownership (ADR-0186): this area holds `UIFont`, `UIFont.TextStyle`, `UIFont.Weight` and `UIFont.Width` whole.
  `UIFontDescriptor` and its nested types belong to [UIFontDescriptor](UIFontDescriptor.md).
- What must match on the target, by the goal as ADR-0261's amendment on result n515 bounds it, is M1-M4 below. Everything
  else in this memo describes what the oracle records. Its probes stay with their goldens and get no further ones. Since
  `fix UIKit/SystemFontMetricsModel` the target matches them too (`xHeight` and `capHeight`, fractional and very large sizes,
  custom weight values, italic and combined traits, successive descriptor conversions), except whether text has equal width
  in two weights, which is named in the gaps file.
- What traps or is not declared is in [the gaps file](../../known-gaps/UIKit/UIFontTextStyles.md).

## What must match

The sizes and the rule are those of "Oracle answers"; the unit is the point. The goldens named are in
`conformance/goldens/UIKit/UIFontTextStyles/`.

| Style | Size | Golden |
|---|---:|---|
| `title1` | 28 | `preferred_title1` |
| `headline` | 17 | `preferred_headline` |
| `body` | 17 | `preferred_body` |
| `callout` | 16 | `preferred_callout` |
| `subheadline` | 15 | `preferred_subheadline` |
| `footnote` | 13 | `preferred_footnote` |
| `caption1` | 12 | `preferred_caption1` |
| `caption2` | 11 | `preferred_caption2` |

- M1. `pointSize`, `ascender`, `descender` and `lineHeight` of `preferredFont(forTextStyle:)` for these eight styles, at 1e-6.
  With s the size, the last three are s times 1950/2048, -494/2048 and 2444/2048.
- M2. The same four metrics of `systemFont(ofSize:weight:)` for light, regular and bold. At 17 `system_weight_metrics` records
  them, equal for all nine named weights. At the other sizes of the table see S24.
- M3. The same four metrics of the bold variant of each of the eight styles, and that the variant exists and reports `.traitBold`:
  `style_traits_<style>_bold`. The vertical metrics are those of the style itself.
- M4. Text in the system font within the `SystemFont/` tolerance, apart from the strings the gaps file names, and the metrics and
  measurements of fonts made by name from the test fonts, exactly (S10-S13).

## Declarations

- Platforms for which a page gives no version are left out of `availability`. `rawValue`, `<`, `copy(with:)`, `encode(with:)`,
  `supportsSecureCoding`, `isEqual(_:)` and `hash` have no page under these types; their entries carry `requirementOf` and the
  page of the protocol.
- The pages show the constants as `static let`. The trapping declarations are computed; the implementation may store them.
- `preferredFont(forTextStyle:)` and the other factories are class functions [pref]. `UIFont` is not isolated to an actor, and
  a font may be used from several threads [font].
- The area has compile probes for its API entries, including the two whose signature types are still missing on the target.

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

- O1. Point sizes: title1 28, headline 17, callout 16, caption1 12, caption2 11, footnote 13, body 17. The seven have no
  `subheadline`; `preferred_subheadline` of this area gives 15.
- O2. `ascender`, `descender` and `lineHeight` of each are in the table of the [trial](system-font-trial.md). The descender is negative.
- O3. For all six strings of each style the height from `size(withAttributes:)` is the font's `lineHeight`, not rounded.
- O4. Headline and body have equal size and vertical metrics, and every string is wider in headline.

Read from these by this memo: at all six sizes the values equal, within the six decimals recorded, the size times 1950/2048
(ascender), -494/2048 (descender) and 2444/2048 (line height). So the vertical metrics are linear in the size there and are not
rounded to points or pixels, and the line height is the sum without any leading. The area's goldens confirm the rule in every
record of all seven metrics of a system font that is not the fallback of an unknown style (S5, S6, S18).

## The system font on the target

The target has no Apple font. These are choices of Nashi, not statements about Apple.

- T1. Nashi bundles Liberation Sans 2.1.5 by default. The host's user can override each face with its own font file path (T6).
  The advances of the glyphs, the kerning and the shaping are those of the file given, unchanged. Unit tests and probe runs
  give the regular and bold faces of Liberation Sans in `conformance/fonts/`, as the
  [trial](system-font-trial.md) settles, and probe runs also the two italic faces of the same release in
  `ThirdParty/liberation-fonts/` (ADR-0294); every statement below on widths, and every judge result, is of these files.
- T2. The vertical metrics that `UIFont` reports for a system font are the observed ones, by the linear rule above, not those of
  the file given. The trial names this as what removes the height differences from layout. If S5 or S6 disproves the rule at a size
  or weight, what the goldens show there replaces it.
- T3. `leading` and `capHeight` of a system font follow S5. X-height is computed from the current size and weight by the optical model of S16.
- T4. The regular face serves the weights below semibold, the bold face semibold and above. `headline` uses the bold face: O4 shows it
  wider than body, and in the trial that face meets the size allowance for five strings of six and the regular one for two. The
  other first-app styles use the regular face. Both extra-large title styles have bold weight, as the S21 observations confirm. An italic variant takes the italic face, or the
  bold italic face by the same division of the weights.
- T5. By the trial's counts this choice puts 30 of the 42 recorded strings within the allowance: title1 5 of 6, headline 5, callout 6,
  caption1 2, caption2 2, footnote 4, body 6. The trial has no shaping, so the numbers of the target may differ. No correction of the
  widths may be fitted to single strings or goldens (PROMPT.md §2.3.1). A probe that the choice cannot meet goes to the gaps
  file with its numbers. With the additional S25 measurements, the target judge records 47/60 PASS and 13 FAIL with shaping; see the SystemFont gaps file.
- T6. The setting is four environment variables, each the absolute path of one font file:

  | Variable | Face | Given by tests and probes |
  |---|---|---|
  | `NASHI_SYSTEM_FONT_REGULAR` | regular | `conformance/fonts/LiberationSans-Regular.ttf` |
  | `NASHI_SYSTEM_FONT_BOLD` | bold | `conformance/fonts/LiberationSans-Bold.ttf` |
  | `NASHI_SYSTEM_FONT_ITALIC` | italic | probes: `ThirdParty/liberation-fonts/LiberationSans-Italic.ttf` |
  | `NASHI_SYSTEM_FONT_BOLD_ITALIC` | bold italic | probes: `ThirdParty/liberation-fonts/LiberationSans-BoldItalic.ttf` |

  A variable is read when its face is first needed. When a system font is
  asked for and the variable of its face is absent, the runtime loads the corresponding Liberation Sans file beside the
  executable in `.nashi-system-fonts` (ADR-0271). If that file cannot be loaded, or a set variable is empty, not an
  absolute path, or names no file that can be read as a font, the process ends with a message naming the variable.
  No other face or host font directory is tried. The trap comes where the font is asked for, not at its first metric or measurement.
  The files given are not registered: a lookup by name does not find them.
  UIKit and CoreText share the process font registry and the HarfBuzz shaper through the private backend of ADR-0267.
- T7. `fontName` of a system font is not matched: the target has another font. It gives `NashiSystemFont-` and the style
  of the face, since [UIFontDescriptor](UIFontDescriptor.md) reaches it through a descriptor. `familyName` gives
  `.AppleSystemUIFont` for the proportional design, the name an app reads to ask for the system font again
  (`UIKit/SystemFont/named_app_font_metrics`, [NamedSystemFonts](../SwiftUI/NamedSystemFonts.md) R4); it traps for the
  other designs.
- T8. `CTFontCreateWithName` always gives a font (D1 of [LineMeasure](../CoreText/LineMeasure.md)). For a name that matches none it
  gives the regular face resolved by T6.
  The oracle's fallback is Helvetica (`UIKit/SystemFont/japanese_ctline_17`, A4 of
  [system-font-fallback](system-font-fallback.md); `named_font_name_lookup`), so `CTFontCopyPostScriptName` and
  `CTFontCopyFamilyName` give `Helvetica` and the vertical metrics are Helvetica's, whatever file is set. A name with a
  leading dot, and the `NashiSystemFont-` names, stay the system font's. The golden `font_name_matching` of that area
  records that the fallback is none of the test faces.
- T9. The sources of the backend under `Sources/ObjCRuntime` use no `NSLock`, `FileManager` or other Foundation-only API where the value types are built
  without Foundation, or lie outside that build.
- T10. Who gives the setting: for probes the environment of the probe host (`conformance/ProbeKit/Linux`, all four faces), for unit tests the test
  itself. What the system font does for characters those faces lack is [system-font-fallback](system-font-fallback.md). `nashi build` bundles the four defaults and their license; `nashi run` hands its own environment on to the app. The tools that run an app for comparison
  (`tools/app-scenario` and its like) are outside this area; `fix harness/app-scenario-fonts` in `BACKLOG.md` makes them give it.

- T11. `italicSystemFont` takes the italic face at regular weight. Its size rule and traits are the oracle's: 0 is kept, and
  then the traits are the sans-serif class alone (2147483648); a negative size gives 12; otherwise the trait is italic
  (`italic_factory_traits`, `italic_factory_equality`). `monospacedSystemFont` and `monospacedDigitSystemFont` give 12 for
  0 and -1, as does `systemFont(ofSize:weight:width:)`, which at `.standard` equals `systemFont(ofSize:weight:)`
  (`monospaced_factory_traits`, `monospaced_digit_factory_traits`, `standard_width_factory`). Any other width traps, NaN
  included: there is no face of another width.
- T11a. `monospacedSystemFont` reports the traits 17408, 17410 when bold, and converts to italic, 17409
  (`monospaced_factory_traits`, `monospaced_factory_italic_conversion`). Its ascender, descender, cap height, leading and
  line height are the system font's. Its x-height, in 2048ths of the size, is 1077 from ultra-light to light, 1083 at
  regular, 1088 at medium, 1093 at semibold (also after a bold conversion of the regular font), 1100 at bold and 1113 at
  heavy and black (`monospaced_factory_vertical_metrics`); regular and bold are recorded at 12, 17 and 34 points, the others
  at 17. `xHeight` traps at a weight that is none of the named ones, after the factory's clamping to their range. It takes Liberation Mono, bold from
  semibold up, and is named `NashiSystemMonospacedFont-` and the style.
- T11b. `monospacedDigitSystemFont` reports the system font's traits, ascender and descender and is unequal to it
  (`monospaced_digit_factory_traits`, `monospaced_digit_factory_equality`). Its digits have one width and its letters do
  not (`monospaced_digit_factory_widths`). The target draws every character, the ASCII digits included, from the face of T4
  in the style, keeps that face's metrics, and gives each ASCII digit the advance that the digit has in the Liberation Mono
  face of the style, which the line of `SystemFont/variant_factory_line_sizes` allows and the Liberation Sans advance alone
  would miss (ADR-0307). The digit's outline moves right by half the difference of the two advances, and no pair with a
  digit is kerned. Measuring, line layout and drawing take the advance and the place from one table, at every size. The monospaced system font is also unequal to the plain one
  (`monospaced_factory_equality`); all its letters and digits share one width (`monospaced_factory_one_width`).
- T12. The monospaced faces are named by `NASHI_SYSTEM_FONT_MONOSPACED_REGULAR`, `..._BOLD`, `..._ITALIC` and
  `..._BOLD_ITALIC`, under the rules of T6; with neither a setting nor a staged file, the file beside the face of
  `NASHI_SYSTEM_FONT_ITALIC` is taken (ADR-0307).
- The line widths of the three variants lie within the allowance (`variant_factory_line_sizes`).
- Not probed, for T11: the x-height of the monospaced system font at weights between or beyond the named ones, and at
  other sizes than 17 for the weights other than regular and bold; NaN as a size; other widths than `.standard`; an italic conversion of the monospaced-digit variant; whether `systemFont(ofSize: 0)` converted to italic reports what `italicSystemFont(ofSize: 0)`
  does (the target gives both the same).
- Holdout samples of the italic sizes and of the two fixed-width factories at other sizes and weights are under
  `conformance/holdout/`.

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
  when leading is nonzero, qualifying D11. A named font's does too:
  `UIKit/UIFontMetrics/font_metrics_bold_extra_small` records it for
  LiberationSans-Bold, whose leading is nonzero.

The default-style size and leading table comes from these public records.
The S16 and S22 samples establish a model of x-height in design units:
constant below 17 and above 28 points, piecewise linear in size with
knots at 17, 19, 24 and 28, and linear in raw weight between neighboring
named weights. The factory clamps weights to the named range. The
implementation uses fractional anchors for the entire named-weight
domain, interpolates in size and weight, and rounds once to a design
unit at the end. It applies the same rule to preferred, resized, and
descriptor-derived fonts, then scales the result by point size / 2048.

Each oracle record bounds its unrounded design-unit value to a
rounding interval. A joint linear fit of these intervals yields the
fractional anchors stored in the implementation. The anchors are one
feasible set bounded by the public records; they are not values read
from Apple font data or a uniquely recovered internal representation.
An independent calculation reproduces all 1,384 public optical and
custom-weight records from S16/S22. With the setting of T6, the
Nashi-target judge reports 553/561 PASS. The six width comparisons and two
missing-type compile probes are listed in the gaps file.

## Additional first-app oracle observations

- S24. The `weighted_vertical_*` goldens record `pointSize`, `ascender`, `descender` and `lineHeight` independently for light,
  regular and bold at 28, 17, 16, 15, 13, 12 and 11 points. All follow M1, with identical vertical metrics across the three
  weights at each recorded size. The target judge passes all 21 probes.
- S25. The `UIKit/SystemFont/subheadline_*`, `weighted_light_*` and `weighted_bold_*` goldens record the six trial strings
  separately at 15 points for subheadline and 17 points for the two explicit weights. The recorded heights equal M1 line height.
  The target judge passes 17 of these 18 probes. `weighted_light_accent` records width 74.183285 points on the oracle and
  78.450684 points on the target, exceeding the allowance. The target uses regular for light (T4), and this difference is listed
  with the other replacement-face differences in the SystemFont gaps file.

## Not probed

- Requests with symbolic-trait bits other than the observed bold and
  italic flags, and named-face trait conversion with registered italic
  alternatives (the oracle's BIZ fixtures have no italic face).

- Optical sizes and intermediate raw weights outside the sampled grids
  can further constrain the feasible fractional anchors; the public
  records bound them without identifying a unique underlying set.
- The identity and characteristics of the unknown-style fallback at
  other sizes after descriptor conversion or resizing.

- A value under `.font` that is not a `UIFont`, for example a `String`.
- Text without `.font`: it needs Helvetica, which is no test font. `("ab" as NSString).size(withAttributes: nil)` would settle it.
- Other content size categories and a preferred language of D3, which change the device or need `UITraitCollection`'s initializers.

## Probe coverage

The public set records S1–S25. The `vertical_metrics_*` and
`bold_vertical_metrics_*` probes isolate the four required metrics for each of the eight first-app styles,
including availability and the bold trait for the descriptor variant. The `bold_factory_vertical_*` probes
record the same metrics for the bold system factory independently at all seven first-app point sizes. The target judge passes all seven.
The existing compile probes cover
the declarations used here. The system-font width comparisons in S7–S9
record equality of measured widths, without recording the face of a system
font. All eight first-app styles and the explicit light and bold weights at 17 points have independent single-line
measurements under `UIKit/SystemFont`, using the strings from the trial.
The named-font probes register and check the BIZ faces as described in
LineMeasure, and restore successful explicit registrations on Darwin.

The holdout coverage samples system metrics at other sizes and weights,
preferred-style metrics and nil-trait equivalence, named-font metrics,
measurement and resizing, and single-line system-font text with other
strings. Additional samples cover intermediate optical sizes, custom weights
and resizing across the optical-size transition. Further samples exercise
resize and descriptor-size boundaries and nonfinite system weights. Further
samples cover descriptor trait conversion at other system-font sizes. Additional
samples exercise finer optical and weight steps, named-font italic and combined
trait requests at other sizes, and successive system descriptor conversions. New coverage samples
the four required vertical metrics when the weighted size comes from a preferred style, bold descriptor
conversion at the explicit style size, bold system factory metrics, and single-line text in subheadline
and the light and bold weighted fonts using other strings. Its
full sources are under
`conformance/holdout/`.


## Additional oracle observations

- S16. The `system_xheight_*_lower`, `*_transition`, and `*_upper`
  public records show design-unit steps. For regular, 8 through 17 have
  1078 units, 19 has 1075, 20 has 1069, 24 has 1047, and 28 through 100
  have 1040 at the recorded sizes. The custom-weight records show that
  the nearest named weight alone does not explain the intermediate results.
  The `system_xheight_resize_*` pairs have matching resized and direct
  x-heights at their recorded destinations. The model described above
  interpolates the fractional anchors and rounds once, matching the
  observed size and weight transitions.
- S17. The `system_factory_*` and `bold_factory_*` records show zero
  gives zero metrics, negative sizes (including negative infinity) and
  NaN give 12-point metrics. The weighted factory instead gives 12 points
  for zero and propagates NaN. Positive infinity is retained; ascent,
  descent, line height and cap height are infinite and leading and x-height
  are NaN. The named factory returns a font for each boundary input; zero
  gives zero metrics, negative sizes give 12 points, and NaN and positive
  infinity propagate in the same manner as the weighted factory. This
  qualifies D4's documented size restriction.
- S18. `preferred_unknown_default` and `preferred_unknown_nil_traits`
  return a 12-point fallback with metrics distinct from body. The records
  do not name its face. The fallback metric values are used for an unknown
  style and the target uses the replacement regular face.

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

T1 and T4 select the two upright faces of the setting and preserve their
native advances. Consequently all named weights mapped to each face
have the same width at the same size. The exact equality arrays cannot
all match the oracle with this mapping. S7–S9 remain in the public set
as observations of the Apple behavior. Separate descriptor metric
probes and a bold-factory object-equality probe allow these behaviors
to be judged independently of the widths. The test-font measurements
remain exact and the SystemFont text measurements retain their existing
tolerance.

The planner settled this in the amendment of ADR-0261 on result n515 (`DECISIONS.md`): the equalities and differences of width
between weights are outside what must match. The six probes stay with their goldens as named gaps, the replacement family stays,
and no width is corrected for a string or a golden.

## Further oracle observations

- S19. The `system_resize_*`, `preferred_resize_*`, `named_resize_*`,
  and corresponding `*_descriptor_size_*` boundary probes record the
  same rule for their original weighted system, preferred headline,
  and named BIZ fonts. A size above zero takes precedence, including
  positive infinity. Zero, negative values, negative infinity and NaN
  retain the original point size and metrics. With positive infinity,
  ascent, descent, line height and cap height are infinite and x-height
  is NaN. Leading is NaN for the named and plain system fonts and
  infinite for the preferred headline with positive original leading.
  No recorded call terminated the oracle.
- S20. The `weighted_factory_weight_*` and
  `weighted_factory_large_weight_*` records at 17 and 28 points show
  the same metrics as the low-weight endpoint for NaN and negative
  infinity, and the high-weight endpoint for positive infinity.
  The custom-weight observations of S16 also show endpoint saturation
  outside the named range. The implementation clamps factory weights
  to that range before resolving the replacement face and metrics.
  Once normalized, the same S16 optical model applies to these inputs.


## Descriptor trait conversion across the font domains

- S21. The original symbolic traits, optional descriptor result and returned
  font's traits and seven metrics at size zero are observed for all thirteen
  text styles and all nine named system weights. The ordinary system and
  bold system factories are also covered. Each receiver is observed with
  an independent request for `.traitBold`, `.traitItalic` and its original
  traits with `.traitBold` removed. Headline and the bold system factory
  have additional requests for an empty trait set, distinguishing removal
  of the bold flag alone from replacement of all flags. The original,
  descriptor and resulting trait raw values distinguish whether unrelated
  trait flags are preserved; the explicit bold and italic flags identify
  those variants directly.

  All recorded S21 conversions return a descriptor. The intermediate
  descriptor reports bit 14 in addition to the returned font's bold and
  italic bits, except for the large-title italic conversion, which
  reports only italic. The resulting UIFont reports only the face traits.
  These are raw values from the public `symbolicTraits` API; no meaning
  is assigned to bit 14 beyond its observed presence.

  The `style_traits_*` records establish that headline and both extra-large
  titles retain bold when requested traits omit it. Both extra-large titles
  have the original bold weight, select black for the explicit bold
  conversion, and retain bold weight for italic and empty traits. The
  bold conversion of largeTitle, title1 and title2 uses bold; the other
  styles use semibold. Italic conversion preserves each original style
  weight. The `weight_traits_*` records show that explicit bold preserves
  every named weight except regular (which becomes semibold), and
  clearing bold or requesting italic on a bold weighted font selects
  regular. The ordinary and bold factory records follow the same pattern.
  Here the inferred weights are those whose x-height matches the recorded
  font at the same size in S16. On the target an italic conversion of a
  system font needs the italic or bold italic face of the setting (T6)
  and traps without it. The probes give both (T6), and the target then records what the goldens of S21 and S23 do.

  Requests with trait bits outside bold and italic are unimplemented.
  S23 establishes named-face and successive system descriptor conversions.


## Optical rounding and successive trait conversions

- S22. The `optical_units_*` public goldens record integer normalized
  design units at every sampled 1/32-point position. Regular at 17.84375
  gives 1077 units and at 17.875 gives 1076; semibold instead records
  1091 throughout the 17.75–18.25 window. The
  `optical_custom_units_*` and `optical_custom_fine_*` records likewise
  show integer steps in weight. At 17 points raw weight 0.122 gives
  1082 units and 0.123 gives 1083. At 18 points the recorded fine
  interval from 0.1242 to 0.1258 is constant at 1081. These transitions
  constrain the fractional anchor values and the final rounding in the
  S16 interpolation model. A joint linear fit of the public records at
  the fixed size knots and named weights provides a feasible unrounded
  anchor table that reproduces the observed design units. No sampled
  step positions are stored in the implementation.

- S23. The four `named_descriptor_*_italic` records show that the
  registered BIZ regular and bold faces report raw trait values 1024
  and 1026, respectively, and return nil for the italic-only and
  combined bold-and-italic requests. The target derives the fixed-width
  trait bit from the fixed advance over the printable ASCII repertoire
  of the font. Named conversions look for the requested bold and
  italic face in the registered family and return nil when unavailable.

  The `style_chain_*` and `style_descriptor_chain_*` records show that
  the second request selects the preferred style's base weight when
  bold is omitted, restoring regular for body after a bold conversion,
  bold for the extra-large titles after a black conversion, and
  semibold for headline. The caption1 and caption2 combined-to-empty
  conversions instead retain both traits and the semibold weight.
  These observations hold for direct intermediate-descriptor conversion
  and font reconstruction paths at the recorded styles.

  The combined requests return bold and italic on the reconstructed
  system fonts at the same weights as their explicit bold conversions.
  The intermediate descriptor normally reports 16387, except footnote,
  subheadline and largeTitle report 1. The
  largeTitle italic-only exception of S21 remains. These raw flags are
  distinct from the resulting font's flags. The ordinary system, bold
  system and weighted-heavy factory chains return regular on an
  italic-only request or after clearing combined traits, and
  subsequently select semibold for an explicit bold request from
  regular. They report the intermediate bit 14 throughout the recorded
  conversions. The implementation applies the same conversion rules
  to either descriptor path.

## Content size categories

The Human Interface Guidelines give the point size and the line height (their "leading") of each text style in all twelve content size
categories for iOS: https://developer.apple.com/design/human-interface-guidelines/typography (read 2026-12-22). The `Large` rows agree with
the recorded default sizes, and their line heights less the system font's ascender and descender give the recorded `leading` values, so the
target derives `leading` for the other categories the same way. SwiftUI's text styles follow the `sizeCategory` environment value by this
table; `Sources/UIKit/UIFontSizeCategories.swift` holds it whole. `extraLargeTitle` and `extraLargeTitle2` have no row for iOS and trap
outside `large`.

Not probed: the metrics of a text style in any category but `large`, settled by `Text` frames and by
`preferredFont(forTextStyle:compatibleWith:)` for each category; and whether the titles of a segmented control follow SwiftUI's
`sizeCategory` (on the target they keep the `large` footnote), settled by the ideal width of a picker under two categories.

<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Text

Spec memo for `Text`: verbatim and localized strings, `LocalizedStringKey` with interpolated values, the fonts of the text styles, `bold()`,
`multilineTextAlignment`, and wrapping in a proposed width. Evaluation and environment are in [ViewCore](ViewCore.md), the placing of a child in [Layout](Layout.md), the
sizes and metrics of the fonts in [UIFontTextStyles](../UIKit/UIFontTextStyles.md), and string tables in [LocalizedStrings](../Foundation/LocalizedStrings.md). What is left out
is in [the gaps file](../../known-gaps/SwiftUI/Text.md).

The oracle has run for this area. "Documented behavior" summarizes the cited pages and talks; the observations below identify the public probes.

## Scope

What must match is the size and the global frame of a `Text` and of its neighbors, the structural snapshot, and the `body` counts after each step, for views whose updates come
to rest and for ordinary sizes. Feedback that does not come to rest, and non-finite or degenerate input, are outside the bound; the gaps file holds them. The set
of probes closes after the second review round. The target implements Text geometry and font-dependent measurement. Mounted Text currently rasterizes no glyphs and its allocated space contains no visible text. `multilineTextAlignment` affects the computed line rectangles and the resulting bounds only. The rendering limitation is recorded in the gaps file.

## Sources

Fetched 2026-12-20, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`, K for S/localizedstringkey, I for K/stringinterpolation.

| Tag | Page |
|---|---|
| [Text] | S/text |
| [verb] [str] [key] | S/text/init(verbatim:), S/text/init(_:)-9d1g4, S/text/init(_:tablename:bundle:comment:) |
| [attr] | S/text/init(_:) (for `AttributedString`) |
| [T.bold] [T.font] [T.weight] | S/text/bold(), S/text/font(_:), S/text/fontweight(_:) |
| [LSK] [LSK.init] | K; K/init(_:), K/init(stringliteral:), K/init(stringinterpolation:) |
| [I] [I.str] [I.val] [I.spec] | I, I/appendinterpolation(_:)-4lyw3, I/appendinterpolation(_:)-378v9, I/appendinterpolation(_:specifier:) |
| [Font] [F.bold] [F.weight] | S/font, S/font/bold(), S/font/weight(_:), with the member page of each text style and weight |
| [F.custom] | S/font/custom(_:fixedsize:) |
| [V.font] [V.align] | S/view/font(_:), S/view/multilinetextalignment(_:) |
| [E.font] [E.align] [E.loc] | S/environmentvalues/font, S/environmentvalues/multilinetextalignment, S/environmentvalues/locale |
| [limit] [fixed] | S/view/linelimit(_:)-513mb, S/view/fixedsize() |
| [prep] | S/preparing-views-for-localization |
| [catalog] | https://developer.apple.com/documentation/xcode/localizing-and-varying-text-with-a-string-catalog |
| [W237] | https://developer.apple.com/videos/play/wwdc2019/237/ (transcript, "Building Custom Views with SwiftUI") |
| [W10220] | https://developer.apple.com/videos/play/wwdc2021/10220/ (transcript, "Localize your SwiftUI app") |
| [W10155] | https://developer.apple.com/videos/play/wwdc2023/10155/ (transcript and code, "Discover String Catalogs") |

## Documented behavior

### Content

- D1. `init(verbatim:)` shows its string without any lookup, in every locale [verb]. `init(_:)` for a `StringProtocol` value does the same for a stored string [str].
- D2. A string literal as the unlabelled argument goes to `init(_:tableName:bundle:comment:)`, since the literal makes a `LocalizedStringKey`. A `String` variable
  goes to `init(_:)`; wrapped in `LocalizedStringKey(_:)` it is looked up [Text] [str] [LSK].
- D3. `tableName` nil means the table `Localizable`, `bundle` nil the main bundle; `comment` is for translators only [key] [prep].
- D4. If the key is not in the table, or there is no table, the text shows the string that the key stands for [key].
- D5. Markdown in the localized string or in the key that stands in for it is styled: inline syntax only, with whitespace kept [key]. [verb] and [str] do not speak of
  Markdown.

### Interpolation

- D6. An interpolated value puts a format specifier into the key and its own text into the result: a key with a `String` in it holds `%@` at that
  place, which the translation's `%@` receives [Text].
- D7. The specifier follows from the type of the value [W10220]. An `Int` gives `%lld` [catalog] [W10155]. The exported catalog of one talk shows `%lf` for what
  its narration calls a calorie number [W10220]; its type is not stated.
- D8. `appendInterpolation(_:)` for a value is for primitive types such as `Int`, `UInt32` and `Double` with a default specifier [I.val]. The form with `specifier:` uses the one
  given, for example `%f` or `%x` [I.spec].
- D9. The methods of the interpolation type are called by the compiler [I.str] [I.val].
- D10. The environment's `locale` selects what a preview shows, so that several locales can be shown at once [W10220]. [E.loc] calls it the locale that views should use.
  No page says how the table is chosen from it.

### Font

- D11. `Font` is resolved only when it is used, in the environment of that place [Font].
- D12. Without a font the text is in the body style [Text].
- D13. `Text.font(_:)` gives a `Text`; `View.font(_:)` sets the default of the environment for all text below it, which an inner font overrides [T.font] [V.font] [E.font].
- D14. `bold()` gives a bold or emphasized form. For a text style that may be the emphasized form of the style, often semibold, and is not the same as
  `fontWeight(.bold)` [T.bold] [F.bold].
- D15. `fontWeight(_:)` and `Font.weight(_:)` set the weight named [T.weight] [F.weight].
- D16. `custom(_:fixedSize:)` gives a font by name at a size that does not follow dynamic type [F.custom].

### Size and wrapping

- D17. A text takes just the space that its rendered lines need [Text], never more in width or height than the lines shown [W237]. Its width is that of its widest line [V.align].
- D18. Offered a width too small for the text and no bound on the height, it wraps. Line breaks in the string are kept [Text] [V.align]. Where the target
  breaks a line is in [TextLineBreaks](TextLineBreaks.md).
- D19. Where the space is too small in both, it wraps, tightens, scales and truncates [Text]. By default no line limit is in force: [limit] says that nil means none.
- D20. The ideal size of a text does not wrap it: a fixed-size text may reach beyond its parent [fixed].
- D21. Neighboring texts in a stack get a distance that follows their baselines [W237]; no number is given.

### Alignment of lines

- D22. `multilineTextAlignment` writes the environment value of that name, and so reaches all text below [V.align] [E.align]. It moves the lines within the
  text, whether they come from wrapping or from a line break. A text of one line is not affected, and a text as a whole is placed by its container [V.align].

## What follows for probes and target

- The alignment of lines changes no frame: by D17 and D22 the text has the same size under all three values. A probe shows that frames and sizes are equal; where each line lies
  can be seen only in pixels, which no probe may sample for glyphs (PROMPT.md §7.1). The gaps file names this.
- D21 needs the baselines and spacing of two texts. The font metrics of M1 in [UIFontTextStyles](../UIKit/UIFontTextStyles.md) are known; the rule is question L9.

## Declarations

- Added with entries: `Text.init(verbatim:)`; `Font.largeTitle`, `title2`, `title3`, `body`, `bold()`, `weight(_:)` and `custom(_:fixedSize:)`; `Font.Weight.regular`,
  `semibold` and `bold`; `View.font(_:)`; `EnvironmentValues.font` and `multilineTextAlignment`. The compile probe is `compile_text_members`.
- `Font.custom(_:fixedSize:)` is here as the means of observation: wrapping can be judged exactly only with the test fonts (PROMPT.md §7.1).
- The pages show the fonts and weights as `static let`. The trapping declarations are computed; the implementation may store them.
- `extraLargeTitle` and `extraLargeTitle2` are for visionOS alone by their pages (S/font/extralargetitle, S/font/extralargetitle2).
- `Text.font(_:)` and `View.font(_:)` are both visible on a `Text`. The result must be a `Text`, so that `Text("a").font(.title).bold()` compiles with `bold()` of `Text`.
- The generic `appendInterpolation` methods have no `_FormatSpecifiable` constraint on the target ([SignatureTypesInventory](SignatureTypesInventory.md)). A value of a type
  that Apple's compiler refuses therefore compiles on the target and must not pass silently.

### Which area the entries are under

`SwiftUI/Text` keeps the entries of `LocalizedStringKey` and `TextAlignment`, which are whole. The types that are not transcribed whole go to areas that are not targets:

| Area | Entries |
|---|---|
| `SwiftUI/TextType` | `Text`. Its own name would be `SwiftUI/Text`, which is the target area of this item, so it has another |
| `SwiftUI/Font` | `Font`, `Font.Weight` |
| `SwiftUI/StringInterpolation` | `LocalizedStringKey.StringInterpolation`, `_FormatSpecifiable` |

The modifiers are under `SwiftUI/View` and the environment values under `SwiftUI/EnvironmentValues`, as before.

## How to observe

- Mount in a hosting controller in a window, as the probes of ViewCore and Layout do, and take frames by a `GeometryReader` in the background of the text.
- **Exact probes** use a test font of `conformance/fonts` by `Font.custom(_:fixedSize:)` after registering it and checking the face, as
  "How the public probes find the font" in [LineMeasure](../CoreText/LineMeasure.md) says. They go under `conformance/probes/SwiftUI/Text/`. First settle with one probe that the
  registered face is used at all (F6): compare the width with that of `NSString.size(withAttributes:)` in the same `UIFont`. All wrapping probes rest on it.
- **System-font probes** go under `conformance/probes/SwiftUI/SystemFont/`. Only records of kind `text` are compared loosely there, so a size is to be recorded as a text
  measurement, with the number of lines derived from the height, and a frame's position only where it does not depend on a text width.
- Compare within one probe where the numbers are not comparable across platforms: the size of `Text` against `NSString.size` in the `UIFont` of the same style, `bold()` against the weights,
  one locale against another. Record the truth of the comparison and not the width.
- Strings to look up come from a bundle that the probe writes into a temporary directory: `en.lproj` and `fr.lproj` with `Localizable.strings`, as the probes of LocalizedStrings
  do. The oracle's host cannot hold a compiled string catalog ([Resources](../nashi/Resources.md)); on the target a catalog compiles to the same table form. Choose translations of very different
  length, so that the width tells which was used. In doubt put the same string beside it by `verbatim:` and compare the two sizes.
- Set `\.locale` explicitly. The probe's result must not depend on the device's language.
- To learn a key, give a table that maps each candidate (`"n %lld"`, `"n %d"`, `"n %ld"`) to a different text, and see which is shown.

## Unspecified: confirm with a probe

These are the questions as first asked. The sections on oracle observations and answers below say which are settled; what is not settled there is open.

### Values

These value sets come from no rule in any page, so each is to be recorded whole.

- A1. The specifier that the key gets for each primitive type: `Int`, `Int8` to `Int64`, `UInt`, `UInt8` to `UInt64`, `Float`, `Double`, `CGFloat`, `String`, `Substring`, and whether `Bool` and
  `Character` compile. Candidates for `Int32`: `%d` or `%lld`; `UInt`: `%llu` or `%lu`; `Double`: `%lf` or `%f`.
- A2. `TextAlignment.allCases` and its order.
- A3. The point size of each of the eleven text styles as `Text` shows it: the height of one line against `lineHeight` of `preferredFont(forTextStyle:)`. Candidates: equal, or rounded up to the pixel.
- A4. The defaults of a new and of a mounted `EnvironmentValues`: `font` (nil or body) and `multilineTextAlignment` (leading or another).

### Lookup

- K1. A key in `en` and `fr` with `\.locale` set to `en`, `fr`, `fr_CA` and `de` (not in the bundle): the French table, the development language, or the key. The main question is whether the
  environment's locale selects the table at all, or only formats the values.
- K2. The same view after `\.locale` changes from `en` to `fr`: the new width and the `body` counts. The owner that writes the state is expected once; whether a view that
  only holds the `Text` is evaluated.
- K3. Key missing in the table; table missing; a named table; the same key in two tables. A key missing in `fr` but present in `en`: the English text or the key.
- K4. A key without interpolation that holds a percent sign (`"100%"`, `"%d"`, `"50%% off"`), found and not found: is the string passed through a formatter. Likewise a literal part with `%` beside an
  interpolated value (`"\(n)% done"`): whether the key holds `%%`.
- K5. A `Double` of 1234.5 and an `Int` of 1234567 under `en_US`, `de_DE` and `fr_FR`: grouping and decimal separators, and the number of decimals by default. Candidates: `1234567` or
  `1,234,567`; `1234.500000` or `1,234.5`.
- K6. `specifier:` with `%.2f`, `%05d`, `%x`: the text, and whether the key holds the specifier as given.
- K7. Positional arguments in the translation (`%2$@ %1$@`), one argument used twice, and a translation without a specifier.
- K8. An interpolated `String` that itself holds `%@` or Markdown: shown as it is, or processed.
- K9. An empty key, an empty translation.
- K10. `LocalizedStringKey("a") == LocalizedStringKey("a")`; keys of equal text with equal and with different values; an interpolated key against a plain key of the resulting string. The same for `Text`, with
  `Text(verbatim: "a")` against `Text("a")` and `Text(s)`, and for a difference in font, bold, table and bundle.
- K11. Whether `verbatim:`, `init(_:)` for a `String`, and a looked-up string show `"**a**"` with or without the asterisks: compare the width with that of `a` in bold and of `**a**`. If Markdown is
  styled for keys, the target shows styled runs, which the goal leaves to the gaps file; the probe then belongs there.

### Font

- F1. No font, `.font(nil)` and `.font(.body)`: equal sizes. `.font(nil)` inside a view with `.font(.title)`: body or title.
- F2. `bold()` on each of the eleven styles and on no font: equal in width to `fontWeight(.semibold)`, to `fontWeight(.bold)`, or to `UIFont` of the style with the bold trait.
- F3. `headline` with and without `bold()`.
- F4. `bold()` before and after `fontWeight(.light)`, and with `fontWeight(nil)`: the last one, the innermost one, or always bold. `Font.bold()` and `Font.weight(_:)` inside `.font(_:)` against the modifiers of `Text`.
- F5. Two fonts on one `Text`: the inner or the outer. `Text.font(_:)` against an environment font set outside.
- F6. `Font.custom(_:fixedSize:)` with the PostScript name of a registered face; size and width against `UIFont(name:size:)`. An unknown name: which font instead (compare with the
  system font at that size, within one probe).
- F7. `bold()` on the custom regular face: the bold face of the family, if it is registered, or a made-up one of other width.
- F8. Equality and hashing of `Font`: `.body == .body`, `.body == .title`, `.body.bold() == .body`, `.headline == .body.weight(.semibold)`.

### Size and wrapping

Use a test font at sizes whose line height is no whole number of pixels, such as 16 and 17, beside 20.

- L1. One line: width and height, unrounded, rounded up to the pixel, or to the nearest one. The sum of two texts in a stack of spacing 0 tells whether layout uses the rounded size.
- L2. `n` lines by explicit line breaks, n = 1, 2, 3 and 10: whether the height is n times the line height, whether the leading counts between the lines, and whether rounding is per line or once.
- L3. The proposed width just below, at, and just above the width of the line, in steps of a third of a point: where wrapping starts, given the rounding of L1.
- L4. A width for two, three and more lines: the height, and the width of the widest line. Does the space at the end of a wrapped line count.
- L5. Where lines break: at spaces, a hyphen, a word longer than the width (by characters, or overhanging), Japanese text without spaces. Compare with the break rules recorded in
  [LineMeasure](../CoreText/LineMeasure.md). Lay out the same string with explicit breaks at the expected places and compare sizes. Candidates: the last line may be allowed to hold a single word, or a
  word is pulled down to avoid that.
- L6. Trailing spaces, leading spaces, a trailing line break, only spaces, a tab.
- L7. An empty string: size zero, or the height of one line with width zero; whether it takes stack spacing. `Text("")` by key and by `verbatim:`.
- L8. A height that is enough for two of three lines: the number of lines shown and the size. This is truncation, which the goal leaves to the gaps file; one probe settles that the size
  stays within the height.
- L9. The distance of two texts in a `VStack` with default spacing: for each pair of equal styles, for `title` above `body`, for `body` above `title`, and for a text beside a color, above and
  below. Candidates: 8 as for other views, or a number that depends on both fonts. In an `HStack` the same.
- L10. Two texts in an `HStack` that do not fit: which one wraps, by the rule of the least flexible child (D7 of [Layout](Layout.md)). Text beside a spacer.
- L11. A text in `frame(width:)`, in `frame(maxWidth: .infinity, alignment: .leading)`, in padding, and as the root of the hosting controller: frames; whether the width is the widest line's and not the frame's.
- L12. `sizeThatFits(in:)` of the host with a very large width, with a small width and a very large height, and with zero width.
- L13. The structural snapshot: whether a `Text` makes a UIKit view or layer below the hosting view, and its class if public.
- L14. The default distance above and below a text in a named font beside a color, in `VStack` and `LazyVStack`, for two
  fonts of different ascender, descender and cap height at 12, 20 and 40 points (`default_spacing_beside_named_font`,
  which registers `LiberationSans`).

### Alignment

- M1. Three wrapped lines under each of the three alignments: equal size and equal frame.
- M2. The environment value read by a view below the modifier, with the modifier on the parent and an inner one that differs.
- M3. Right-to-left `layoutDirection`: the frame of a text in a wider frame with `.leading` alignment.

### Updates

- U1. State that changes the string, the interpolated number, the font, the weight and the alignment: frames and `body` counts after each step.
- U2. A change of string that leaves the size equal, and one that moves a sibling.
- U3. An environment font that changes above a view that only holds a `Text`: whether its `body` is evaluated.

## Not probed

The public goldens cover the key and text equalities, primitive format-key candidates, locale and table selection, missing and empty content, percent and positional interpolation, explicit specifiers, the registered face, whitespace and line breaks, wrapping at widths, alignment, container placement, fitting, font styles and modifiers, and settled updates to content, locale, font, weight and alignment. The additional system-font area covers style and modifier measurements.

Remaining observations include explicit format specifiers for Bool and Character interpolation and localized Markdown styling. The gaps file lists these and the other open questions under "Open questions"; the probe set is closed, so none is owed a probe by this item. The observations below summarize the goldens used in the implementation.

## Oracle observations used in implementation

- A1: `primitive_integer_keys` selects `%lld` for Int and Int64, `%d` for Int8/16/32, `%llu` for UInt and UInt64, and `%u` for UInt8/16/32. `primitive_other_keys` selects `%f` for Float, `%lf` for Double and CGFloat, and `%@` for String and Substring.
- A2/A4: `alignment_cases` records leading, center, trailing. `environment_defaults` records nil font and leading alignment both fresh and mounted.
- A3: `SystemFont/style_heights` records all eleven height comparisons against UIFont as true.
- K1: `lookup_locales` distinguishes en, fr, fr_CA and de by widths of 10, 160, 160 and 10 points. French Canadian selects French and German falls back to the development language.
- K2/K3: `lookup_interpolated_locale` matches the English and French verbatim controls, and `lookup_tables` records the named French table at 150 points, the missing table at 30 points (the key), and a French lookup of the English-only key at 70 points (the key; the English translation is 60 points). `update_locale` records child counts 1, 2, 2 and owner counts 1, 2, 3 after the two locale changes.
- K4/K6/K7/K8: `lookup_percent` records widths 150, 50, 140, 100 and 30 for the three translated percent keys, the interpolated percent key, and the untranslated percent key. This selects the original literal keys and the escaped percent (`%%`) in the interpolated key. `lookup_specifiers` records widths 130, 130 and 60 for the decimal, padded and hexadecimal translations. `lookup_positional` matches the reordered verbatim control, and records 70-point widths for repetition and omission. `interpolated_percent_string` records an 80-point width for the interpolated percent-containing string, matching its verbatim control.
- K5: `number_locale` records widths 240, 240 and 246.333333 for the English, German and French formatted numbers. These are consistent with grouping and a six-decimal-place floating-point default, with the different French grouping glyph width.
- K9: `lookup_empty` records widths 30 for the translated empty key and 50 for the key whose translation is empty, consistent with fallback to the key in the latter case.
- K10: `key_equality` records plain equality true and all comparisons involving independently interpolated keys false. `text_equality` distinguishes literal from verbatim, equates stored and verbatim, and distinguishes fonts, emphasis and table. `text_bundle_equality` distinguishes bundles.
- F1/F5: `SystemFont/font_nil_inheritance` records nil font as body inside an inherited title environment. `SystemFont/font_precedence` records the first font modifier's size when two are applied.
- F2/F3: `SystemFont/bold_styles` records the widths of emphasized largeTitle, title and title2 equal to explicit bold, and those of the other eight styles equal to semibold. The target uses UIFont symbolic traits for emphasis. The target family only provides one bold face for the two weights, so its width comparisons cannot distinguish them.
- F4: `SystemFont/weight_order` records the first weight or emphasis modifier's width when both are applied.
- F6: `custom_face` confirms the 70-point width matches UIFont. `custom_bold` records testFontAvailable false and does not establish the bold-face rule. `SystemFont/unknown_face_comparison` records a height within one point of UIFont.systemFont at size 20 but a width differing by more than one point; it does not establish which fallback face was chosen.
- F8: `font_equality` records equal body fonts and hashes, unequal styles and emphasis, and headline unequal to weighted body.
- L1/L2: `line_rounding` records 17-point heights and `explicit_lines` records 20 points per line at size 20. `empty_content` records 14-point height and width zero for empty text. `whitespace` records trailing spaces and a trailing newline as contributing to size.
- L3/L4: `wrap_threshold` records wrapping below the ideal 70-point width and single line at 70. `wrap_words` records widths 110, 80 and 40 for progressively narrower proposals, consistent with the inclusion of the breaking space on a wrapped line. `wrapped_alignment` contradicts D22 in one case: the leading and center results have width 50 and trailing width 60. These widths are consistent with aligning the visible line widths while including trailing breaking space in the resulting bounds. Further observations would settle the general rule.
- L3/L4: a breaking space does not make a text wider than its proposal: lines whose words fit 200 points give a text 200 wide
  (`SwiftUI/ScrollContainers/wrapping_text_content`).
- L13: the mounted text probes record the private hosting view with no UIKit children.

- L9: `SystemFont/vertical_style_spacing` records gaps consistent with the following font's leading rounded up to the pixel, clamped at zero in all eleven styles. The title/body pairs of `SystemFont/mixed_neighbor_spacing` follow the same pattern. `SystemFont/horizontal_style_spacing` records eight points for all styles. The original body/color pair records 10.642415 after text and 6.433919 before text. The first review oracle answers below cover the additional styles and the target spacing rule.

- U1/U2/U3: the `update_*` goldens record settled counts and frames after each change. `update_environment_font` records child counts 1, 2, 2 while owner counts progress 1, 2, 3, with widths increasing at each step.
  The target uses the first structural input refresh for stored Text values, then compares their values on subsequent parent updates. The same count sequence is recorded by `update_locale`. Unrelated parent updates of a stored Text with an unchanged environment remain unobserved.
- Short final words: where a text wraps into two lines and the second holds one word, the word before it moves down if that makes the widest
  line strictly narrower, even when the moved word is narrower than the last one. Punctuation that stands apart is not a second word.
  Three or more lines stay as they break, and so do two words on the last line. `wrap_short_end_spaced_mark`,
  `wrap_short_end_wider_word` and `wrap_short_end_two_words` show the three cases in two and three lines; `wrap_words`,
  `wrapped_alignment`, `lookup_positional` and `SwiftUI/FormParts/unavailable_search_spaces_and_quotes` agree.
  `SwiftUI/TextContents/sum_wrapping` also has a short last word staying alone in a text of more lines, and a width that is not
  more than the proposal when only trailing space passes it. The alignment-dependent width is open.

- The target measures a custom face with the same HarfBuzz font backend as UIKit and CoreText. When a cluster is absent it tries the configured system face. This matters for the French numeric grouping character; the target reports 222.333333 points for the French sample and the oracle 246.333333. The original `number_locale` oracle record does not establish its fallback face. The refreshed record uses the verbatim controls described below.

The target unit tests `test_swiftui_text_line_alignment` and `test_build_compiles_asset_and_string_catalogs` passed together. The former checks the computed rectangles of the two lines for leading, center and trailing alignment in both layout directions, which are used for sizing. It does not exercise glyph rasterization. It must compile every `.swift` file that lies directly in `Sources/SwiftUI` when it runs, found by listing the directory and not from a list of names, so that a file added by another item does not break it; its assertions stay as they are. The latter builds the catalog and compares mounted-controller fitting sizes with verbatim controls in two locales.

## First review probe changes

- F7: `custom_bold` now uses the two bundled BIZUDGothic faces, checking each PostScript name after attempting registration. [LineMeasure](../CoreText/LineMeasure.md) records that the oracle does not bundle Liberation Sans (ADR-0261). The BIZ faces have equal horizontal metrics, so the mounted size observations cannot by themselves distinguish which of the two faces was rendered.
- A4/M2: `environment_defaults` and `SystemFont/environment_alignment` collect the environment values and evaluation counts from the reader's body and record them after layout. The alignment reader also receives a parent font and exercises an inner alignment override.
- K5: `number_locale` retains exact English and German frames. The French measurement compares the localized size against verbatim controls for narrow no-break space, no-break space, ordinary space and no grouping in the same face and environment. The exact French width requires a fallback face for U+202F, which is absent from BIZUDGothic. Equal control widths can leave more than one candidate possible.
- F2/F3: `SystemFont/bold_styles` retains the mounted sizes for each style and weight, and now compares public `Font` and `Text` equality independently of the available typeface. These equality results establish whether the API values distinguish the modifiers. The resolved weight itself cannot be observed independently of the rendered metrics using the public APIs in scope. The earlier width observations remain recorded above. `Font.resolve(in:)` is outside the item's declared API scope.
- L9: `SystemFont/mixed_neighbor_spacing` adds title and caption adjacent to colors in either direction, including two different color sizes next to title. This separates a style-dependent spacing rule from a size-dependent one.
- F6: `SystemFont/unknown_face_comparison` compares the unknown face at 12, 20 and 32 points against all nine public UIKit system weights at the same size. The comparison identifies matching metrics, which need not uniquely identify a face.
- L6/L7: `repeated_tabs` measures two successive tabs at several starting columns and two point sizes. `empty_line_sizes` measures empty and nonempty neighbors at three custom font sizes, and `SystemFont/empty_style_heights` does the same for caption, body and title.
- K10: `key_equality` includes the equality of an interpolated key and a copy of that value, alongside the comparisons of independently constructed keys.
- A1: `compile_bool_interpolation` and `compile_character_interpolation` ask the oracle compiler separately whether each value can be interpolated directly. Rejection is a compiler diagnostic and cannot become a runtime golden. An accepted call receives a compile golden.

## First review oracle answers

- F7: `custom_bold` now records successful registration and 110-by-20 frames for the regular, emphasized, explicit bold and named bold face. Their measurements agree; the rendered face identity remains unobserved.
- A4/M2: the refreshed `environment_defaults` records nil font and leading alignment for both the fresh values and the mounted reader. `SystemFont/environment_alignment` records title font at both readers, center alignment at the outer reader and trailing at the inner reader, with one evaluation of each body.
- K5: the refreshed `number_locale` records equality only with the narrow no-break-space control, with the other three controls unequal. English and German retain their 240-point widths. This confirms the French grouping separator independently of fallback width.
- F2/F3: the refreshed `SystemFont/bold_styles` records false for both `Font` equality comparisons and both `Text` equality comparisons at each style. The earlier width comparisons describe the oracle's rendering; the new equality observations describe distinct public values. The target's configured font has identical advances for its two heavier weights.
- L9: the refreshed `SystemFont/mixed_neighbor_spacing` records after/before gaps of 10.642415/6.433919 for body, 17.352214/10.420573 for title and 7.531901/4.561198 for caption. Title produces the same gaps with both color sizes. The rule these gaps follow is under "Stack spacing beside a view that is not text".
- L9: for spacing with a font other than the system's, see also [SafeAreaInsets](SafeAreaInsets.md), U28.
- L9, named faces: `default_spacing_beside_named_font` and `SwiftUI/ScrollContainers/vertical_default_spacing` record,
  beside a view that is no text, a space of the face's line height plus a tenth of it rounded up to the pixel, less the
  ascender above the text and less the cap height below. It holds for `BIZUDGothic-Regular` and the registered
  `LiberationSans` at 12, 20 and 40 points. The target applies it to every face but its system faces.
- F6: `SystemFont/unknown_face_comparison` records sizes 41×14, 68×23 and 108.666667×37 at 12, 20 and 32 points. Its width comparisons change with point size, and the height comparisons differ at 32. The new measurements do not identify a unique system face and the target uses the configured system fallback.
- L6/L7: `repeated_tabs` records widths consistent with the 28-point tab interval for two successive tabs at both 16 and 24 points and all starting columns. `empty_line_sizes` and `SystemFont/empty_style_heights` record zero width and 14-point height for each tested empty string, independently of font size or style. The existing rules match these observations.
- K10: `key_equality` records copied interpolated keys equal and independently created interpolated keys unequal. The target preserves the interpolation identity across copies.
- A1: both `compile_bool_interpolation` and `compile_character_interpolation` record successful compilation. The closures are uncalled, so neither the key specifier nor the rendered value is observed. The separate runtime observations below establish their direct interpolation behavior.

## Second review probe changes

- A1: The successful compile goldens for Bool and Character establish that their direct interpolation calls are accepted. `bool_interpolation_keys` tests `true` and `false`, while `character_interpolation_keys` tests an ASCII and a Japanese character. Each candidate format key in the fixture table has a distinct translation length, shorter than either untranslated key, so the measured width identifies the selected candidate independently of the rendered argument.
- `bool_interpolation_values` and `character_interpolation_values` measure each value with a translation containing the candidate format specifier and with a missing key. Verbatim controls distinguish textual Boolean words from numeric-width output, and character-width output from numeric code-point output. Identical-width glyphs cannot be distinguished by these measurements alone. In particular, a one-digit Boolean measurement cannot distinguish the digits zero and one. Both runtime observations have oracle goldens.

## Bool and Character runtime oracle answers

- A1: `bool_interpolation_keys` and `character_interpolation_keys` record 10-point widths for both Boolean values and both characters, matching the fixture translation `x` selected by `%@`. They select the object/string format key.
- `bool_interpolation_values` records translated widths 220 and 230 for true and false, and untranslated widths 100 and 110. These match the respective `true` and `false` verbatim word controls. The target uses the Swift Boolean string representation as the string interpolation argument. The direct measurements use the English locale; Boolean output under other locales remains unobserved.
- `character_interpolation_values` records translated widths 190 and 200 for the Latin and Japanese character, and untranslated widths 70 and 80. These match the respective character controls and differ from the numeric code-point controls. The target converts the Character to its String representation, preserving the character as a whole. A multi-scalar Character was not measured.
- Explicit `specifier:` on Bool and Character, including alternate numeric and textual conversions, remains unobserved. The direct interpolation probes establish the default format only.

All four runtime probes pass on the target. The refreshed Text conformance run reports 52/53 passing, with `height_constraint` remaining in the truncation gap.

### Drawing mounted text (M14)

The `launch` step of `apps/clean-architecture-swiftui/recorded-trees.json`
records the two public row backing views without public text-label children.
Consistent with L13, mounting text must not introduce a public `UILabel` for
each `Text`. The target paints the shaped outlines of the resolved content
using its measured line layout and configured font faces on the drawing layer.
The recording is a tree, so it does not establish glyph pixels, baseline,
foreground color or the visual treatment of enabled and disabled links.
These remain unverified, including for mixed fonts, wrapped lines and RTL.

## Stack spacing beside a view that is not text

In a `VStack` with default spacing, a `Text` asks for a distance above and below it from a neighbor that is no text.
With the metrics of its `UIFont`, the line height being ascender minus descender without the leading:

- above = minus the descender, plus a tenth of the line height rounded up to the pixel;
- below = above, plus ascender minus capHeight.

The number of lines, explicit or wrapped, changes neither distance, and `frame(width:)` around the text passes both
on (`stack_spacing_wrapped_*`). `stack_spacing_sizes_biz` and `_liberation`
record it at ten sizes of each test font, `stack_spacing_lines_*` and `stack_spacing_wrapped_*` for several lines,
and `SystemFont/stack_spacing_styles_large`, `_small` and `_lines` for all eleven text styles. BIZ UD Gothic at 20 is
4.402344 above and 6.697266 below; Liberation Sans, whose line gap does not count, 6.571615 and 10.917318; body
6.433919 and 10.642416. In an `HStack` the distance is 8 points in every recorded case (`stack_spacing_row_*`).

`LazyVStack` records the same distances (`stack_spacing_lazy_custom`, `SystemFont/stack_spacing_lazy_styles`). The
same probes record that it takes the whole proposed width and centers its views in it, and that its height is the
sum of the views and gaps rounded up to a whole point, with the views from the top
([LazyVStack](https://developer.apple.com/documentation/swiftui/lazyvstack), read 2026-12-24).

Not probed in `LazyVStack` (`SwiftUI/ScrollContainers` owns them): the height a flexible view gets (the target proposes
none), a view wider than the proposal (the target takes the view's width), an `alignment` other than center and an
explicit `spacing` (as in `VStack`), content taller than the screen outside a scroll view (the target mounts the views on
the screen, sizes the stack from those it has drawn and estimates the rest), and the raw type
of `PinnedScrollableViews` (the target takes `UInt32`). Each is settled by frames, or for the last by a compile probe.

Not probed: a frame that constrains the height of a text (the target drops the distances; settled by the gaps beside
`frame(height:)` and `frame(minHeight:)` around a text), and a screen scale other than 3, at which the tenth is rounded up to that scale's pixel on the target.

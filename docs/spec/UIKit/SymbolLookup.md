<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/SymbolLookup

Spec memo for system symbol images by name: `UIImage(systemName:)` and its two siblings,
`UIImage.Configuration`, `UIImage.SymbolConfiguration` and its value types, the symbol members of
`UIImage`, and `UIImageView.preferredSymbolConfiguration`.

State of this memo (2026-12-23): taken from the memo `docs/spec/UIKit/SymbolImages.md` of the branch
`item/UIKit_SymbolImages`, with the size rule replaced by a closed domain (ADR-0299 for the icons).
This area's goldens, `conformance/goldens/UIKit/SymbolLookup/<id>.json`, are recorded; golden ids
below are relative to it.

## Sources

Read 2026-12-23, for the memo this one is taken from, on developer.apple.com, at most one page per second, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`. `I` stands for
`https://developer.apple.com/documentation/uikit/uiimage`, `S` for
`I/symbolconfiguration-swift.class`, `C` for `I/configuration-swift.class`.

| Tag | Page |
|---|---|
| [sym] | I/init(systemname:), I/init(systemname:withconfiguration:), I/init(systemname:compatiblewith:) |
| [is] | I/issymbolimage |
| [apply] | I/applyingsymbolconfiguration(_:), I/withconfiguration(_:) |
| [prop] | I/symbolconfiguration-swift.property, I/configuration-swift.property |
| [base] | I/baselineoffsetfrombottom-3emg, I/alignmentrectinsets, I/withbaselineoffset(frombottom:), I/imagewithoutbaseline() |
| [C] | C, C/applying(_:), C/withtraitcollection(_:), C/traitcollection, C/init(traitcollection:), C/init(locale:), C/locale, C/withlocale(_:), C/init(coder:) |
| [S] | S and the page of each of its initializers |
| [color] | S/init(hierarchicalcolor:), S/init(palettecolors:), S/preferringmulticolor(), S/preferringmonochrome() |
| [without] | S/unspecified, S/configurationwithout{pointsizeandweight,scale,textstyle,weight}(), S/isequal(to:) |
| [val] | I/symbolscale (with `default`, `unspecified`), I/symbolweight (with `unspecified`, `fontweight()`), I/symbolcolorrenderingmode, I/symbolvariablevaluemode |
| [IV] | https://developer.apple.com/documentation/uikit/uiimageview/preferredsymbolconfiguration |
| [guide] | https://developer.apple.com/documentation/uikit/configuring-and-displaying-symbol-images-in-your-ui |

`UIImage.SymbolColorRenderingMode`, `SymbolVariableValueMode` and the two initializers taking them
are of iOS 26.0, and their pages give declarations only.

## Documented behavior

### Lookup

- D1. `init(systemName:)` answers the system symbol of that name, in the variant suited to the main
  screen, and nil when no suitable image is found. `withConfiguration:` selects the variant suited
  to the configuration, `compatibleWith:` the one suited to the traits, with the main screen's
  traits for nil. Images are cached and the cache may be purged. [sym]
- D2. `isSymbolImage` is true for a system symbol and for a symbol image set of the app's catalog,
  false for every other image. [is] For a bitmap image the oracle already records false:
  `UIKit/UIImage/plain_bitmap` (UIImage.md U10).

### Configurations

- D3. A configuration is immutable. `UIImage.Configuration` carries traits (`traitCollection`,
  `locale`); an app gets one from a trait collection or an image and derives new ones. [C]
- D4. `applying(_:)` puts the argument's values on top of the receiver's: a trait of the argument
  wins unless it is unspecified, and image attributes of the argument replace the receiver's.
  `withTraitCollection(_:)` merges traits the same way. A trait unspecified in both stays so. [C]
- D5. A `SymbolConfiguration` carries point size, weight, scale, text style or font, and a color
  choice. [S] `init(pointSize:)` is a system font point size; weight is comparable to a font weight;
  scale makes the symbol larger or smaller than text of the same size. A text style follows Dynamic
  Type. A font supplies the attributes derived from it. [S] [guide]
- D6. `unspecified` has every value unspecified. `isEqual(to:)` is true when traits and image
  values match; a nil argument compares with `unspecified`. [without]
- D7. `configurationWithoutPointSizeAndWeight()` sets the weight to `unspecified` and removes the
  point size; `WithoutScale` and `WithoutWeight` set that value to `unspecified`;
  `WithoutTextStyle` removes the text style. [without]
- D8. Palette colors go to the symbol's layers in hierarchy order; a symbol without hierarchical
  annotations comes out as a monochrome template image. Hierarchical derives the further colors
  from one. Palette and hierarchical replace one another, the last applied winning. Multicolor
  combined with either uses the multicolor variant if there is one and the other otherwise. All
  need rendering mode `automatic` or `alwaysTemplate`. [color]
- D9. `fontWeight()` gives the font weight matching a symbol weight, and
  `UIFont.Weight.symbolWeight()` (area `UIKit/UIFontTextStyles`) the closest symbol weight. [val]
  There are nine weights besides `unspecified`. [guide]
- D10. `SymbolScale.default` is the scale the system uses for similar content; `unspecified`
  inherits from the environment. [val]

### Images and their configuration

- D11. A symbol image's `symbolConfiguration` is always a `SymbolConfiguration`, by default one
  with unspecified values; other images answer nil. `configuration` is, by default, one with
  unspecified traits, and a `SymbolConfiguration` for a symbol image. [prop]
- D12. `applyingSymbolConfiguration(_:)` answers a new image: traits merged, explicitly set values
  of the argument winning, unspecified ones leaving the image's. `withConfiguration(_:)` replaces
  the image's configuration. [apply]
- D13. A symbol image draws in the tint color; `withTintColor(_:renderingMode:)` colors it. [guide]
- D14. System symbols have baseline information, given as an offset from the image's bottom (the
  property is optional; positive is up). [base] [guide]
- D15. `preferredSymbolConfiguration` sets point size, text style, weight or scale of the symbol an
  image view renders. [IV] The oracle records that a symbol configuration on a view showing a
  bitmap leaves its size: `UIKit/UIImageView/mode_sizes`.

## Nashi's icons (PROMPT.md §2.2 item 10, ADR-0299, ADR-0302)

- The drawing is that of the icon `SystemIconTable` gives for the name, never probed. Color is by
  rendering mode and tint; for a palette or hierarchical color the one-layer icon takes the first
  color (D8's primary layer). This is a choice of Nashi, not an observation.
- A name the oracle records an image for gives an image, and one it records nil for gives nil,
  whatever the table holds: the answers of this area's size table and of `UIKit/SymbolNames`
  (every literal of the apps shaped like a name, ADR-0332).
- A name no recording knows gives an image if the table holds it, and otherwise traps with the name
  (PROMPT.md §2.3 item 2). An image without an icon, or without a recorded size, traps with the name
  where its size or drawing is needed.
- `nil` is answered for the empty name and for a name that differs from a symbol's in case or outer
  space alone (U1 records `Trash` and `trash `; extending this to every name is Nashi's reading).
  A well-formed name that no recording knows traps, since nothing tells it from a name Apple has.
  `lookup_made_up` records nil for one such name; the target does not give it, and naming it under
  `Sources/` would be a special case (PROMPT.md §2.3 item 1).
- A name that is not well formed and is none of the above is unspecified; the target traps.
- Choices: two names hash alike when the icon and the recorded values agree
  (`equality_distinct_names`); an automatic symbol without a tint or configured color draws as a
  template.

## The drawn box

The box of colored pixels inside a symbol's image, as the simulator drew it, is recorded by the app
`Tests/SymbolExtentApp` (`recorded-launch.json`) for every name of `SystemIconTable` at 17, 34 and 100
points, regular and medium, and the app `Tests/CommonSymbolsApp` for the names added since
([CommonSymbols](CommonSymbols.md)). It is often the natural size of the resizable symbol (`SwiftUI/SymbolImages`,
U8), centered, and often not: badges and slashes, among others, differ.

- The icon is scaled by one factor for both directions to the largest extent that lies in the box, and
  centered there. Its proportions are the set's, so it fills the box in one direction alone.
- At another weight, scale or point size, the box keeps its size and center as parts of the natural
  size; between 17, 34 and 100 points those parts lie on a line (ADR-0367).
- The set's weight for Apple's is chosen by the covered share of the box over 34 outline symbols:
  ADR-0367.
- `speaker.wave.3.fill` takes its sizes from the same recording (ADR-0367).
- The marks of the controls and the tab bar's symbols take the box of the symbol image whose size their
  view has: `magnifyingglass` and `xmark.circle.fill` at 17 points, `chevron.backward` semibold large.
- Not probed: the box at weights and scales beyond the 34 outline symbols' nine weights at 34 points,
  and at point sizes other than 17, 34 and 100. A recording of those boxes would settle it.
- `sparkle`, `arrow.clockwise.circle.fill`, `text.justify.left`, `hand.thumbsup.fill` and
  `hand.thumbsdown.fill` take their sizes from `table_thumb_sparkle`, their natural sizes from
  `SwiftUI/SymbolImages/natural_size_thumb_sparkle`, and their boxes from the app recording;
  `drawn_box_thumb_sparkle` records the same boxes. An icon of the set keeps its proportions, so it
  fills the box in one direction alone: that probe differs for every one of them but
  `arrow.clockwise.circle.fill` (`docs/known-gaps/UIKit/SymbolLookup.md`).
- `sparkle` is shown by the set's `magic_button`, a large four-pointed sparkle with a small one.

### Beside the simulator

Nashi's session pictures of 2026-12-25 (commit `8dfa2abb2e`) beside the simulator's, in the bucket under
`shots/linux/549b181107a6e0b776acf2bdf61b64b39a1ec3e628b39c5e1d201efaa4bcfcd4/UIKit/SymbolExtent/8dfa2abb2eecb943eb758b8821c5892911b9e058/`,
kept 30 days; the simulator is on the left:

- `pair_launch.png`, `pair_search.png`, `pair_country.png`, `pair_flag.png`, `pair_close.png`,
  `pair_back.png`: the first app's scenario (`apps/clean-architecture-swiftui`). The clear, disclosure
  and back marks fill the simulator's box within 2 pixels, the magnifier within 2. The share of the box
  covered, simulator and Nashi: magnifier 0.25 and 0.23, clear 0.70 and 0.70, disclosure 0.35 and 0.39,
  back 0.30 and 0.37.
- `pair_unavailable.png`: `ContentUnavailableView.search`, the simulator's from the probe
  `SwiftUI/FormParts/unavailable_search_word`. The magnifier's box is the same, 138 by 139 pixels;
  covered 0.245 and 0.221.
- `sheet.png`, Nashi's alone: the speakers with two waves, `heart` in the nine weights and stretched
  resizable symbols over their frames. No simulator picture of these exists. A stretched symbol's edges
  are soft, since its bitmap is enlarged.

Four public probes of `SwiftUI/SymbolImages` ask the simulator for those drawn cases, each with its
picture and the boxes of colored pixels alone: `drawn_box_large_title`, `drawn_box_title_weights`,
`drawn_box_resizable_frames` and `drawn_box_tab_items`. Until their goldens are recorded, nothing
above about these cases is compared with the simulator.

## Memory on the target

The image a lookup answers is kept, so a second lookup answers the same object. Its bitmap is not
kept with it: the bitmaps drawn lately stay up to 64 MB together and an older one is drawn again,
in the color it was first drawn in, when asked for (D1 allows the purge; ADR-0384). Not probed:
whether `cgImage` of a symbol image answers the same object later.

## Sizes on the target (U6)

The values of one image are its width, height, the four `alignmentRectInsets` (which may be
negative) and the baseline offset from the bottom. All are multiples of a third of a point at the
scale 3 (goldens give them with six decimals), so they are whole pixels. One name's values under
one configuration are one datum: no rule generates them from the icon, so the domain is recorded
whole (every name of `SystemIconTable`, whatever the table holds when recorded).

### The closed domain: exact

| Point size | Weight | Scale |
|---|---|---|
| default configuration (equals 17, U3) | regular | medium |
| 17 and 100 | the nine weights ultraLight to black | small, medium, large |
| 11, 12, 13, 15, 16, 17, 20, 22, 28, 34 | regular, semibold, bold | small, medium, large |
| each whole number from 8 to 100 | regular (default) | medium (default) |

The third row is the point sizes of the text styles at the content size category `large`
(`text_style_sizes_large`, `docs/spec/UIKit/UIFontTextStyles.md`). Each public probe of this area
asks a size inside the table or asks no size. A configuration whose point size, weight and scale,
however given (point size, text style, system font, merged configurations), fall in the table
answers the recorded values. Unspecified weight is regular; unspecified and default scale are medium;
no point size is 17 (U3, U7).

The data under `Sources/` comes from public goldens of these rows: this area's, and those of
[CommonSymbols](CommonSymbols.md) for the names added since.

### Outside the domain: an approximation, not an observation

For any other finite point size, weight or scale the target never traps for a name it has, and
computes each of the seven values separately, in pixels. No fitted data stands behind it, and
`docs/known-gaps/UIKit/SymbolLookup.md` names these sizes as open. Nashi's choices:

1. Point size, under a recorded weight and scale: take the recorded point sizes of that name, weight
   and scale (those of the table's rows). Between two neighbors `p0 < p < p1` with values `v0`, `v1`:
   `v = v0 + (v1 - v0) * (p - p0) / (p1 - p0)`. Below the smallest or above the largest recorded size
   there is one neighbor only: the line through the smallest and the largest recorded size is
   extended. The result is rounded `floor(v + 0.5)`; width and height are at least 0. All nine weights
   have at least 17 and 100 under every scale, so two sizes always exist.
2. A positive point size above 1e300 is computed as 1e300, so that no product overflows.
3. A point size that is zero, negative or NaN is read as no point size: 17 under the configuration's
   weight and scale (U9 records it for the default weight and scale). A configuration made with such
   a point size holds 17: with a weight it equals the configuration of 17 and that weight
   (`equality_point_size_unusable_with_weight`); with a scale alone beside it, it equals neither the
   scale alone nor 17 regular at that scale (`equality_point_size_unusable_with_scale`).
4. Infinity is answered as U9 records: infinite width and height, NaN top and bottom insets and
   baseline, zero left and right insets.
5. A font weight between those of two symbol weights (`init(font:)`) is held as the heaviest symbol
   weight not above it (U14), and sizes as that one: a system font of weight 0.1 or 0.15 equals
   regular, 0.27 medium and 0.35 semibold (`font_intermediate_weight_equality`).
6. A `SymbolWeight` or `SymbolScale` raw value outside the cases sizes as the nearest case.

A font that is not the system font sizes as its point size under regular weight (U8 records it for a
regular face); its other weights take the font's weight as in 5 (`font_test_face_bold_equality`).

## Points the documentation leaves open: the recorded answers

### Lookup and default image

- U1. Nil for a made-up dotted name, `""`, `Trash` and `trash `, through all three initializers
  (`lookup_made_up`, `lookup_empty`, `lookup_capital`, `lookup_trailing_space`).
- U2. Scale 3, mode automatic, orientation up, zero cap insets, no images, duration 0; the baseline
  is a number (`default_modes`; `domain_default_00` of the branch's goldens). No right-to-left flag, `chevron.forward`
  included (`default_right_to_left`). Insets are not zero.
- U3. The default size equals point size 17, text style body, medium and default scale and regular
  weight (`default_matches_configuration`).
- U4. Two lookups of a name are one object, also under one configuration (`identity_same_name`);
  `compatibleWith: nil`, a nil configuration and `.unspecified` give the plain lookup's object
  (`equality_configured_lookups`, `lookup_nil_configuration`). Different names are unequal;
  `doc.on.doc` and `document.on.document` hash alike, `gear` and `gearshape` do not
  (`equality_distinct_names`).
- U5. A default lookup's `symbolConfiguration` carries traits and no locale, and equals none of
  `unspecified`, a scale or body (`configuration_of_default_symbol`). A bitmap has a plain
  configuration and no symbol configuration (`configuration_of_bitmap`). A lookup with traits
  of another display scale, horizontal size class or layout direction carries a configuration unequal
  to the default one; another interface level does not (`symbol_configuration_other_traits`).
  Traits naming display scale 3, the compact horizontal size class or left to right give the default
  one (`symbol_configuration_screen_traits`).
- Every variant of a name in case or outer space that was asked is nil
  (`lookup_case_and_space_variants`).

### Sizes

- U6. Sizes, insets and baseline are data of each name; see "Sizes on the target" below. No rule of
  the point size is used.
- U7, U8. Weights and scales change each name differently (`table_point_*`); unspecified weight
  equals regular, and unspecified and default scale equal medium. A text style gives the size of its
  font's point size and weight (`text_style_sizes_large`), and `init(font:)` of a system font equals
  point size and weight (`font_system_regular`, `font_system_bold`). A configuration of another font
  (a regular test face at 23 points) is not equal to the point size's, but its three images have
  the sizes of point size 23 (`font_test_face`).
- U9. Point sizes 0, -12 and NaN give the default's size, baseline and insets for `trash`; infinity
  gives an infinite width and height, NaN top and bottom insets and baseline, and zero left and right
  insets (`point_size_extreme_*` of the branch's goldens; this area asks no such size).

### Configuration values

- U10. The same initializer twice gives equal, not identical, objects. `.regular` and `.default`
  are values of their own, unequal to unspecified; monochrome is unequal to unspecified; a text
  style is unequal to a point size or a font (`equality_*`).
- U11. A point size and a text style replace one another, as do the color choices; `default` scale
  replaces `large`; applying nil or nothing new answers the receiver (`applying_*`). A plain
  configuration's traits apply to a symbol configuration.
- U12. Removing point size and weight leaves a text style whole; removing what is absent answers
  the receiver; a text style configuration without its style keeps the size (`without_*`).
- U13. Empty and three-color palettes make images of the plain size (`palette_empty_colors`,
  `palette_three_colors`).
- U14. Scale raw values are -1 (default), 0, 1, 2, 3, weights 0 to 9, modes 0 to 2; any other raw
  value is kept (`enum_*`). The automatic color rendering mode and variable value mode equal
  `unspecified` and change nothing when applied, over another mode either
  (`applying_automatic_color_rendering_mode`, `applying_automatic_variable_value_mode`); of two other
  modes the latter wins (`equality_color_rendering_modes`, `equality_variable_value_modes`). Palettes with the same first
  color, and hierarchical of that color, hash alike while unequal (`hash_palette_configurations`). `fontWeight()` and `symbolWeight()`: `weight_to_font_weight`,
  `font_weight_to_symbol_weight` (the heaviest symbol weight not above the font weight).
- A plain configuration that applies a `SymbolConfiguration` keeps its class and takes none of its
  values (`applying_symbol_onto_plain`).
- U15. `copy()` is equal and not identical; traits and locale are part of equality;
  `withTraitCollection(nil)` answers the receiver and `withLocale(nil)` clears
  (`copy_*`, `symbol_configuration_with_*`).

### Derived images and the view

- U16. On a bitmap and on `UIImage()` the result is a copy, unequal to the receiver
  (`apply_to_bitmap`). Applying an equal or `unspecified` configuration answers the image itself
  (`apply_same_again`); the result otherwise equals the lookup (`apply_to_symbol`).
- U17. `withConfiguration(_:)` replaces the configuration and equals the lookup
  (`with_configuration_replaces`).
- U18. Derived copies stay symbols with their size and are unequal to the source; `imageWithoutBaseline`
  and `withBaselineOffset` change the baseline alone (`derived_*`).
- U19. A view of a symbol has the image's size as frame and `sizeThatFits`, and the alignment rect
  as intrinsic size (`view_default_sizes`). Baseline anchors (`view_baseline_anchors`) depend on Auto Layout.
- U20. The preference is nil by default and read back identical; the image's own values win,
  value by value; `image` and the frame do not change (`view_preferred_*`).

## Unspecified: confirm with a probe

The area's probes ask only inside the domain or no size, so the sizes below stay unverified.

- Every size outside the domain (rules 1 to 6): a golden of the size beside the two neighbors would
  show how far the line is from it.
- The size at point size 0, negative or NaN with a weight or scale given (rule 3). Equality records
  17 with a weight, and `init(pointSize:)` of such a size alone equals `init(pointSize: 17)`, not
  `unspecified` (`equality_point_size_unusable_alone`); neither records the size.
- Traits other than those of `symbol_configuration_other_traits` and
  `symbol_configuration_screen_traits`: whether a lookup's configuration differs with them. Nashi
  holds them as given.
- `init(colorRenderingMode:)` and `init(variableValueMode:)`: what flat, gradient, color and draw
  change in drawing.
- A name that is an image set of the app's catalog; `draw(in:)` of an automatic symbol without a
  tint (which color).

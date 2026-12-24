<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Color

Spec memo for `Color`, `Color.RGBColorSpace` and `Color.Resolved` (PROMPT.md §7.6 step 2). "Documented" sections hold own-words summaries of the cited pages; "Unspecified"
lists what the pages leave open and what the oracle answered.

## Sources

Read 2026-12-23. `C` is https://developer.apple.com/documentation/swiftui/color

| Tag | Page |
|---|---|
| [C] | C |
| [Name] | C/init(_:bundle:) |
| [FromR] | C/init(_:) |
| [Res] | C/resolve(in:) |
| [HSB] | C/init(hue:saturation:brightness:opacity:) |
| [W] | C/init(_:white:opacity:) |
| [RGB] | C/init(_:red:green:blue:opacity:) |
| [Space] | C/rgbcolorspace |
| [UI] | C/init(uicolor:) |
| [CG] | C/init(cgcolor:) |
| [Get] | C/cgcolor |
| [Std] | C/black, blue, brown, clear, cyan, gray, green, indigo, mint, orange, pink, purple, red, teal, white, yellow |
| [Sem] | C/primary, secondary, accentcolor |
| [Op] | C/opacity(_:) |
| [Mix] | C/mix(with:by:in:), https://developer.apple.com/documentation/swiftui/gradient/colorspace and its `perceptual` and `device` |
| [HDR] | C/exposureadjust(_:), headroom(_:), resolvehdr(in:), resolvedhdr, transferrepresentation, gradient |
| [Desc] | C/description |
| [Eq] | C/==(_:_:), C/hash(into:) |
| [R] | C/resolved and its members |
| [HIG] | https://developer.apple.com/design/human-interface-guidelines/color |

Related memos: [UIKit/UIColor](../UIKit/UIColor.md), [CoreGraphics/CGColor](../CoreGraphics/CGColor.md), [Resources](../nashi/Resources.md), [ViewCore](ViewCore.md), [Shapes](Shapes.md).

## Declarations

- `Sources/SwiftUI/Color.swift` holds the type and its members; `exposureAdjust(_:)` and `headroom(_:)` trap.
- `Gradient` is declared only to hold `Gradient.ColorSpace`, which `mix` names; its entries are under `SwiftUI/Gradient`. `ShapeStyle` and `HierarchicalShapeStyle` and their members moved
  from this area to `SwiftUI/ShapeStyle`, since this item is `Color` alone. The `ShapeStyle` color names give the `Color` ones.

## Documented behavior

### The type
- A color adapts to its context and is resolved to a concrete value only just before use in an environment. System colors and asset colors can differ between light and dark [C].
- As a view it takes all the space it is offered [C].
- It conforms to `ShapeStyle`, `View`, `Hashable`, `CustomStringConvertible`, `Transferable` and `Sendable` [C].

### Components
- `RGBColorSpace` has `sRGB`, `sRGBLinear` and `displayP3` [Space]; it says how the values given are read. The default of both component initializers is `sRGB`, of `opacity` 1 [W], [RGB].
- The extended sRGB space is used, so components outside 0 to 1 are meaningful in `sRGB` and `sRGBLinear` and reach colors of the Display P3 gamut [W], [RGB].
- `white` runs from black at 0 to white at 1 [W].
- HSB: hue 0 to 1 maps to 0° to 360°; saturation 0 gives gray; brightness 0 gives black; the color is constant. Components are documented as values from 0 to 1 [HSB].

### From other colors
- `init(uiColor:)` keeps the adaptability of the `UIColor`, such as `link` changing with the style [UI]. `init(_: UIColor)` is an older form of it (entry marked deprecated).
- `init(cgColor:)` takes a Core Graphics color [CG].
- `cgColor` (deprecated in iOS 27.3) is non-nil for constant colors (from `CGColor`, RGB, HSB, or a constant `UIColor`) and nil for dynamic ones (asset colors, dynamic `UIColor`) [Get].
- `init(_: Color.Resolved)` makes a constant color with the resolved values [FromR].
- `init(_:bundle:)` loads a color set by name from an asset catalog, from the main bundle when `bundle` is nil; the variant follows the environment at drawing time [Name].

### Standard and semantic colors
- The chromatic colors and `gray` are context-dependent; `black`, `white` and `clear` are not described as adapting [Std].
- `primary` and `secondary` are for primary and secondary content [Sem].
- `accentColor` reflects the accent color of the app or system; an app sets it in its asset catalog [Sem].
- The HIG says `gray` of SwiftUI corresponds to `systemGray` of UIKit, and warns that system color values may change between releases [HIG].

### Operations
- `opacity(_:)` multiplies the color's opacity by the argument and gives a `Color` [Op].
- `mix(with:by:in:)` gives a color between the receiver and the other; 0.5 is equal parts. The space defaults to `perceptual`; `device` mixes in the output color space [Mix].
- `==` says whether two colors are equal; the page does not define when [Eq]. `hash(into:)` feeds the essential parts to the hasher [Eq].
- `description` is a textual form; the page's one example prints `red` for `Color.red` [Desc].
- `exposureAdjust(_:)` multiplies the linear light values by 2 to the power of the argument and adjusts headroom; `headroom(_:)` attaches an HDR headroom [HDR]. Both are outside this item's goal.

### Color.Resolved
- A concrete RGBA value with `Float` components. The type's page says the values are stored in linear sRGB with extended range [R].
- `red`, `green`, `blue` are in sRGB and settable; `linearRed`, `linearGreen`, `linearBlue` are in linear sRGB; `opacity` is 0 to 1; `cgColor` is non-optional [R].
- `init(colorSpace:red:green:blue:opacity:)` reads the values in the space, default `sRGB`, `opacity` default 1 [R].
- Conforms to `Codable`, `Hashable`, `Animatable`, `CustomStringConvertible`, `ShapeStyle` [R].

## Unspecified: answered by the oracle

Probe names are under `conformance/probes/SwiftUI/Color/`.

Components and conversion
- U1. A color keeps linear sRGB `Float` values; `red` is computed back from them, so 0.1 reads as 0x3dcccccb (`srgb_components_bits`). See "Arithmetic".
- U2. Values outside 0 to 1 are kept, the curve mirrored for negative ones (`srgb_beyond_unit_range`, `linear_beyond_unit_range`).
- U3. Opacity is stored as given, -0.5, 1.5 and NaN included; NaN and infinite components stay (`opacity_beyond_unit_range`, `opacity_not_a_number`, `component_*`).
- U4. Display P3 components go through the sRGB curve and then the matrix of "Arithmetic"; results outside 0 to 1 are kept (`display_p3_*`).
- U5. `white` is all three components in the space given (`white_in_each_space`, `white_bounds`).
- U6, U7. HSB is the textbook six-sector conversion without clamping of saturation or brightness; hue 1 is 0, and hues 1.25 and -0.25 fall to the last sector with a fraction of 0.5 and -0.5
  (`hsb_*`). A finite hue of -0.1 takes the first sector with a negative fraction, and 1.0000001, 2 and 2.5 the last (`hsb_hue_far_outside_circle`); a hue that is not finite traps ("Ended the process"). Inside
  the circle it gives the bits of `UIColor` (`hsb_beside_uicolor`).

From other colors
- U8. A `UIColor` resolves in the style asked for; `cgColor` is the `UIColor`'s, nil when it is dynamic (`uicolor_*`, `cgcolor_of_adaptive_and_faded`).
- U9. sRGB, linear sRGB, Display P3, extended gray and device RGB and gray values are read as their own space's; generic and linear gray go through the Core Graphics conversion. `cgColor` is the
  color given (`cgcolor_*`).
- U10, U11. `Color.Resolved` stores linear values and opacity; the encoded setters linearize and the linear setters store (`resolved_*`).
- U12. `cgColor` is in extended sRGB for component colors other than Display P3 ones, which keep Display P3, and for `Resolved`; an opacity modifier keeps the space (`cgcolor_of_*`).

Named colors
- U13. The thirteen chromatic names and `gray` are the `UIColor` system colors, `primary` is `label`, `secondary` is `secondaryLabel`, and `black`, `white` and `clear` are the fixed component
  colors (`standard_colors_both_schemes`, `semantic_colors_both_schemes`, `equality_of_named_colors`).
- U14. With no accent set, `accentColor` has the values of `systemBlue`, under a `tint` too (`view_accent_under_tint`).
- U15. A default environment is light (`default_environment_resolution`).

Operations
- U16. `opacity(a)` multiplies at resolution without clamping and follows the environment (`opacity_*`).
- U17, U18. `mix` interpolates premultiplied by opacity, in encoded sRGB (`device`) or in Oklab (`perceptual`, the default), does not clamp the fraction, and follows the environment (`mix_*`).

Equality and text
- U19. Component colors in sRGB, linear sRGB, white, HSB and from `Resolved` are equal when their linear values and opacity are; Display P3 ones are not equal to them. A color from a `UIColor`, a
  `CGColor`, a name, a system color, an opacity modifier or a `mix` is equal only to one made the same way from equal parts; a name with `bundle: nil` differs from one with `.main`
  (`equality_*`, `missing_name_equality`).
- U20, U21. A component color and a `Resolved` print `#RRGGBBAA`: each encoded value times 255, plus one half, truncated toward zero, in hexadecimal of at least two digits (negative ones as 32-bit
  two's complement). A Display P3 color prints `DisplayP3(red: 0.2, green: 0.4, blue: 0.6, opacity: 1.0)`, its components as the `Double` given and its opacity as a `Float` (`description_*`). Other colors' text is not specified and traps.
- U22. `Resolved` equality and hash are of the linear values and opacity; the coded form is the array of `red`, `green`, `blue`, `opacity` (`resolved_equality_and_hash`, `resolved_coded_form`,
  `resolved_decoding_rejects`).

As a view and names
- U23. A color takes what it is offered inside the safe area, and 10 by 10 for a greatest finite proposal (`view_*`, `resolved_as_shape_style`).
- U24. A missing name resolves to zeros, has no `cgColor` and draws nothing (`missing_name_*`). A color set that exists is not probed.

## Arithmetic

All in `Float`; these reproduce the recorded bits of `srgb_components_bits`, `resolved_linear_setters`, `resolved_encoded_setters`, `resolved_round_trip` and `resolved_coded_form`.

- Linearize: `c / 12.92` up to 0.04045, else `pow(c / 1.055 + 0.055 / 1.055, 2.4)`.
- Encode: `12.92 l` up to 0.0031308, else `1.055 pow(l, 1 / 2.4) - 0.055`; 1 stays 1. Both curves mirror for negative values.
- Linear Display P3 to linear sRGB: rows (1.2249, -0.2247, 0), (-0.042, 1.0419, 0), (-0.0197, -0.0786, 1.0979) (`display_p3_*`).
- Oklab: the matrices of https://bottosson.github.io/posts/oklab/.

## Not probed

- `description` of `black`, `white` and `clear`: not asked, since the item's goal keeps `description` to colors made from components; the target takes them as component colors, which no golden shows.
- `description` of non-finite components (traps).
- `cgColor` of a `mix` (traps).
- `mix` of operands whose opacities differ from 0 and 1 together with a fraction outside 0 to 1.
- An app's own accent color: `accentColor` is `systemBlue` whatever the app's asset catalog holds.

## Later answers

- Hues -0.1, 1.0000001, 2 and 2.5, and 1000000.25 and -1000000.25, are in `hsb_hue_far_outside_circle` and `hsb_hue_large_finite`; NaN saturation and brightness leave NaN components (`hsb_saturation_not_a_number`,
  `hsb_brightness_not_a_number`).
- `black`, `white` and `clear` give an extended sRGB `cgColor` (`cgcolor_of_fixed_names`).
- A Display P3 color prints its components with the digits of the `Double` given and its opacity with those of a `Float`: 1.0 / 3 reads 0.3333333333333333 as red and 0.33333334 as opacity (`description_of_wide_long_decimals`).

## Ended the process

- `Color(hue:saturation:brightness:opacity:)` (a type initializer; saturation 0.6, brightness 0.8, opacity 1) ended the oracle host with `hue` NaN and with `hue` +infinity, when the color was only made and neither resolved nor read
  (`hsb_hue_nan_unresolved` and `hsb_hue_infinity_unresolved`, since discarded). Precondition: `hue` is finite. No call stops short of this one; the nearest other inputs are in `hsb_hue_large_finite`,
  `hsb_saturation_not_a_number` and `hsb_brightness_not_a_number`, which return. -infinity was not observed.

## Probes

Public probes are under `conformance/probes/SwiftUI/Color/`. The holdout covers components, the other sources, operations, equality, text, coding,
views and names with other inputs.

| Item | Public probes |
|---|---|
| U1 | `srgb_components_bits`, `srgb_transfer_curve`, `linear_components` |
| U2 | `srgb_beyond_unit_range`, `linear_beyond_unit_range` |
| U3 | `opacity_beyond_unit_range`, `opacity_not_a_number`, `component_not_a_number`, `component_infinite` |
| U4, U5 | `display_p3_primaries`, `display_p3_interior`, `white_in_each_space`, `white_bounds` |
| U6, U7 | `hsb_sextants`, `hsb_hue_outside_circle`, `hsb_amounts_outside_range`, `hsb_gray_black_and_opacity`, `hsb_beside_uicolor`, `hsb_hue_far_outside_circle`, `hsb_hue_large_finite`, `hsb_saturation_not_a_number`, `hsb_brightness_not_a_number` |
| U8, U9 | `uicolor_*`, `cgcolor_rgb_spaces`, `cgcolor_gray_spaces`, `cgcolor_wide_and_device_spaces` |
| U10, U11 | `resolved_initializer_*`, `resolved_round_trip`, `resolved_*_setters` |
| U12 | `cgcolor_of_*` (`cgcolor_of_fixed_names`: `black`, `white`, `clear`) |
| U13, U15 | `standard_colors_both_schemes`, `semantic_colors_both_schemes`, `default_environment_resolution` |
| U14 | `view_accent_under_tint` |
| U16 | `opacity_factors`, `opacity_of_*`, `opacity_applied_twice`, `view_opacity_over_backdrop` |
| U17, U18 | `mix_*` |
| U19 | `equality_*` |
| U20, U21 | `description_*` |
| U22 | `resolved_equality_and_hash`, `resolved_coded_form`, `resolved_decoding_rejects` |
| U23 | `view_*`, `resolved_as_shape_style` |
| U24 | `missing_name_*`; a color set in an asset catalog is not probed (the probe host has none) |

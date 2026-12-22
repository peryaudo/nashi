<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/EnvironmentTraits

Spec memo for the traits of the environment that the first screen and the settings overlay of the package `EnvironmentOverrides` use
([first-app.md](../../first-app.md)): the case lists `ContentSizeCategory.allCases`, `ColorScheme.allCases` and `LayoutDirection.allCases`;
the modifier `colorScheme(_:)` with what the views beneath it read and how the semantic colours they draw resolve; and `blur(radius:opaque:)`
with a radius above zero. Evaluation is in [ViewCore](ViewCore.md), size and place in [Layout](Layout.md), the layout and structure of a blur in
[Controls](Controls.md) (B1–B4) and [Appearance](Appearance.md), the values of the UIKit system colours in [UIColor](../UIKit/UIColor.md).
What is left out is in [the gaps file](../../known-gaps/SwiftUI/EnvironmentTraits.md).

The public goldens identify the pinned oracle observations below.

## Scope

What must match is, after each step, the structural snapshot of a view mounted in a hosting controller, the global frames collected through
`GeometryReader` and a `PreferenceKey`, and the number of `body` evaluations (PROMPT.md §9.1 M11), plus the values of the case lists and of the
environment read beneath `colorScheme(_:)`. Views come to rest and have ordinary sizes. The pixels of a blur are measured and compared, but a
difference is recorded in the gaps file and never called matching. The set of probes closes after the second review round.

## Sources

Fetched 2026-12-20, one page at a time, in the JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
S stands for `https://developer.apple.com/documentation/swiftui`, U for `https://developer.apple.com/documentation/uikit`.

| Tag | Page |
|---|---|
| [CS] | S/colorscheme |
| [CSC] | S/contentsizecategory (deprecated from 27.3, renamed `DynamicTypeSize`) |
| [LD] | S/layoutdirection |
| [CaseIterable] | https://developer.apple.com/documentation/swift/caseiterable |
| [view.cs] | S/view/colorscheme(_:) (deprecated from 27.3, renamed `preferredColorScheme(_:)`) |
| [env.cs] | S/environmentvalues/colorscheme |
| [env.size] | S/environmentvalues/sizecategory (deprecated from 27.3, renamed `dynamicTypeSize`) |
| [pref.cs] | S/view/preferredcolorscheme(_:) |
| [blur] | S/view/blur(radius:opaque:) |
| [Color.ui] [Color.uic] | S/color/init(_:)-5dwxf (deprecated from 27.3), S/color/init(uicolor:) |
| [sysbg] | U/uicolor/systembackground |
| [resolved] | U/uicolor/resolvedcolor(with:) |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2); the deprecations at 27.3 do not apply to it.

## Documented behavior

### Case lists

- D1. `ColorScheme` has the cases `light` and `dark` [CS]. `LayoutDirection` has `leftToRight` and `rightToLeft` [LD].
- D2. `ContentSizeCategory` has twelve cases: `extraSmall`, `small`, `medium`, `large`, `extraLarge`, `extraExtraLarge`, `extraExtraExtraLarge`
  and the five `accessibility…` sizes from `Medium` to `ExtraExtraExtraLarge` [CSC]. The page lists them in alphabetical order under one topic,
  which says nothing of the order of `allCases`.
- D3. `allCases` is the collection of all values of a `CaseIterable` type. Only a conformance the compiler synthesizes promises declaration order
  [CaseIterable]; nothing says that SwiftUI's conformances are synthesized, nor in which order SwiftUI declares the cases.

### `colorScheme(_:)` and the environment

- D4. `colorScheme(_:)` sets the scheme of the view it is applied to and of all views beneath it [view.cs].
- D5. Setting the environment value `colorScheme` changes the scheme of the view and its children, not of the views above it [env.cs]. Read
  beneath the modifier, `@Environment(\.colorScheme)` gives the scheme set there [env.cs, view.cs].
- D6. SwiftUI updates the value when the appearance changes and evaluates again the views that depend on it [CS]. That a view which does not
  read it is not evaluated again is not said.
- D7. `preferredColorScheme(_:)` differs: it sends the value up to the enclosing presentation, and from there down [pref.cs]. It is left out (gaps file).

### Semantic colours

- D8. A `Color` made from a `UIColor` keeps the adaptability of that colour: it changes with the appearance [Color.ui, Color.uic]. The package
  uses `Color(UIColor.systemBackground)`, `Color(UIColor.tertiarySystemBackground)` and `Color(UIColor.separator)` (first-app.md).
- D9. A dynamic `UIColor` resolves to a fixed colour for a given trait collection [resolved]. `systemBackground` is white in a light
  environment [sysbg]; its values in light and dark are oracle answers of [UIColor](../UIKit/UIColor.md) (U-series there), which this area uses
  as the expected colours, not as answers of its own.
- D10. That the scheme set by `colorScheme(_:)` is the one by which such a colour is resolved when drawn beneath it follows from D4 and D8 but
  is not said in so many words.

### Blur

- D11. `blur(radius:opaque:)` applies a Gaussian blur to the rendering of the view; a larger radius is more diffuse; `opaque` defaults to
  false [blur]. Nothing is said of the layout; the layout answers of B1–B4 of [Controls](Controls.md) hold.

## Unspecified: confirm with a probe

### Case lists (C)

- C1. The order of `ContentSizeCategory.allCases` and its count. Open answers: the ascending size order (`extraSmall` … `extraExtraExtraLarge`,
  then `accessibilityMedium` … `accessibilityExtraExtraExtraLarge`), the alphabetical order of [CSC], or another. A probe records the
  `String(describing:)` of each element in order and the count. `ContentSizeCategory` is deprecated in later SDKs, so the probe may need to
  silence that warning only; it must not use a later type.
- C2. The order of `ColorScheme.allCases` (`light, dark` or `dark, light`) and of `LayoutDirection.allCases` (`leftToRight, rightToLeft` or the
  reverse), with their counts.
- C3. The text `String(describing:)` gives for each case (the case name, or something else). The probes of C1 and C2 record it; the target
  must give the same text.
- C4. Whether `ContentSizeCategory.large` is the default `sizeCategory` read in a plain hosting controller, and `leftToRight` the default
  `layoutDirection` [env.size, LD]: a view that reads both under no modifier records them.

### `colorScheme(_:)` (S)

- S1. The value read beneath `colorScheme(.dark)` and beneath `colorScheme(.light)`, at the first level and two levels down; and above the
  modifier, a sibling outside it reads the host's scheme. Open answer: whether the oracle's host is light (the default of the simulator) and the
  modified subtree the set value, as D5 says.
- S2. Nested modifiers: `colorScheme(.light)` inside `colorScheme(.dark)` and the reverse; the innermost is expected to win; the probe records the
  reading at each level.
- S3. Layout: whether `colorScheme(_:)` changes any frame or adds a node to the structural snapshot (expected: neither, since it only writes the
  environment). Frames of a text and a coloured rectangle with and without the modifier.
- S4. Updates: a `@State` toggles the argument between `.light` and `.dark`. After each step, the `body` counts of the owner, of a child that
  reads `\.colorScheme`, and of a child that does not read it. Open answers: whether the non-reading child is evaluated again; whether the
  reading child is evaluated once per change.
- S5. `colorScheme(_:)` together with `environment(\.colorScheme, _)` on the same subtree in both orders: which one the content reads.
- S6. Colours: a `Color(UIColor.systemBackground)`, `Color(UIColor.tertiarySystemBackground)` and `Color(UIColor.separator)` filling a rectangle
  of ordinary size beneath `colorScheme(.dark)` and beneath `colorScheme(.light)`. A probe renders the hosting controller's view with
  `drawHierarchy(in:afterScreenUpdates:)` into a `UIGraphicsImageRenderer` and records the RGBA of a pixel in the middle of each rectangle. Open
  answers: whether each equals the colour resolved for the set style in [UIColor](../UIKit/UIColor.md), or the one for the host's style.
  Only `Color(UIColor)` fills are asked; `Color.primary` and the other `Color` system colours are in the gaps file.
- S7. After S4's toggle, the pixel of S6 again: whether the colour follows the new scheme at rest.

### Blur with a radius above zero (B)

- B6. A view under `blur(radius: r)` for `r` of 1, 2, 4 and 10, with `opaque` false and true, is built and laid out: frames and structural
  snapshot as without the blur (B1–B4 of [Controls](Controls.md) for small radii; here the probes extend them to the radii above and to a
  rendering pass). On the target the drawing must not end the process.
- B7. The rendering: a probe draws, through `drawHierarchy(in:afterScreenUpdates:)`, a filled rectangle of one colour on a contrasting
  background under `blur(radius: r)`, and records the RGBA along a horizontal line through the middle, crossing the edge, at each whole point
  within `3r` of it, plus the centre pixel. Open answers: the relation of `r` to the standard deviation of the Gaussian (σ = r, σ = r/2, or
  another), how far beyond the frame the blur reaches, whether pixels outside the view are clear or the edge repeated, and what `opaque` true
  changes at the edge. These values are compared with Nashi's own filter and every difference is written to the gaps file with the measured
  values; no tolerance turns them into a match.
- B8. Updates: changing the radius from one positive value to another — `body` counts of the owner and the blurred leaf, frames unchanged.

## Not probed

- `preferredColorScheme(_:)`: it acts on the enclosing presentation [pref.cs]; the goal names it as a gap.
- The effect of `ContentSizeCategory` set through `environment(\.sizeCategory, _)` on fonts and text sizes is not recorded. Text styles
  follow the Human Interface Guidelines' table ([UIFontTextStyles](../UIKit/UIFontTextStyles.md#content-size-categories)); each of the
  twelve categories against each text style would confirm it.
- The appearance of the host app: the oracle runs the simulator in its default style; a dark host would need a change of the simulator's
  setting, which the probes do not make.
- `colorSchemeContrast`, asset catalogue colours, and the `Color` system colours such as `.primary` (their pixels beneath a scheme).

- Hierarchy compositing precision beyond the recorded swatches: the public `translucent_compositing` probe adds three alpha values and two coloured backgrounds. Other source colours, partially transparent destinations, and transparency layer combinations remain unmeasured.
- UIKit-backed blur content (controls and subtrees that redirect drawing into another view) is outside the layer-only rasterization coverage. Its layout is retained, with an unsupported-operation diagnostic at rasterization. Similarly, hierarchy capture without a current image-renderer bitmap or with empty bounds is outside this area's capture coverage.
- Blur outside ordinary sizes: negative, NaN and infinite radii, very large finite radii and view extents, and fractional device-pixel sampling. Nashi treats nonpositive and nonfinite radii as an identity, and limits raster allocation and convolution to ordinary extents. Inputs at the boundaries and a rendered asymmetric image would settle the remaining rendering choices.

## Oracle answers used in the implementation

- C1–C3: `content_sizes_order` records the twelve categories in ascending size order, with the accessibility sizes last; `schemes_order` records light then dark; `directions_order` records leftToRight then rightToLeft. Each string is the case name.
- C4: `host_defaults` records large and leftToRight.
- S1: `scheme_scope_dark` and `scheme_scope_light` record the specified scheme at both descendant levels and light in the sibling. S3: `scheme_layout` records equal sizes of the two rows and each of their components, and a single hosting view in the snapshot.
- S2: `scheme_nested` records the inner scheme independently of the outer one. S5: `scheme_environment_order` records dark in both arrangements, where the innermost modifier writes dark.
- S4: `scheme_update` records owner, dependent and independent body evaluations increasing together on each toggle; the root remains at one. The refreshed probe using `Color(UIColor.blue)` also passes on the target.
- S6: `semantic_light` records RGBA (255,255,255,255), (255,255,255,255), (232,232,232,255); `semantic_dark` records (0,0,0,255), (44,44,46,255), (169,169,172,255) in swatch order.
- S7: `semantic_update` records the owner increasing with each toggle, with the swatches body and root remaining at one. The fills are resolved at drawing time.
- B6–B8: `blur_profile_2_opaque`, `blur_profile_2_transparent` and `blur_update_positive` record unchanged frames for the inside and outside of the blur. The opaque and transparent pixel profiles differ, and the update leaves the leaf body count at one while the owner's count increases. Nashi uses its own separable premultiplied sRGB Gaussian; the measured profiles are compared in the gaps file.

## Probe coverage

The compile witness checks case collections and both modifier signatures, including the
default opacity argument. C1–C3 have order, endpoint and membership observations for
each enum. C4 records the default traits in a mounted view. The mounted scheme probes
cover both values, sibling and descendant scope, nested scope, explicit environment
ordering, fixed-size layout and state updates. Semantic colour probes draw the three
swatches on an explicit background (the separator can have alpha), at both fixed
schemes and across a state change. They record the composited sRGB bytes.

Blur probes draw a red square on a blue canvas, with an unmodified comparison and
positive radii 1, 2, 4 and 10 for both opacity choices. The edge profile and centre
pixel are exact byte records, alongside the layout and body observations. A changing
positive radius also records the owner's and the leaf's evaluations. The holdout
samples scheme scope, environment ordering, state changes, semantic colour resolution
and blur profiles with alternate ordinary inputs. Its source coverage is under
`conformance/holdout/`.

### Compositing precision

The semantic swatch bytes alone leave open the precision of translucency in a
hosting view's rendering. The public `translucent_compositing` probe records
the centre RGBA bytes of the same in-range RGB fill at alphas 0.13, 0.37 and
0.63 over two contrasting opaque RGB backgrounds. The RGB initializer uses
extended sRGB (see [UIColor](../UIKit/UIColor.md), U1–U4). These inputs give
different channel bytes when source premultiplication and alpha are quantized
to eight bits before blending, compared with rounding the composite to bytes
at the end. The oracle records, in order, (14,173,92,255), (25,158,125,255),
(37,143,161,255), (206,43,165,255), (164,64,178,255), and (118,87,192,255).
Nashi uses half-precision source channels and premultiplication, and blends
into the standard RGBA bitmap before rounding the final byte. This is a
compositing choice that passes the recorded swatches, including the semantic
colour probes. The goldens do not establish the internal representation of the
simulator's renderer.

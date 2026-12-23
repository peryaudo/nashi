<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIColor

Spec memo for `UIColor` covering fixed colors and explicit style resolution (PROMPT.md §7.6 step 2). "Documented behavior"
holds own-words summaries of the cited pages. What the pages leave open is under "Unspecified".
Oracle observations from the first run are recorded under "Probe coverage" and
"Ended the process".

## Sources

Read 2026-12-18, one page at a time. `UC` is https://developer.apple.com/documentation/uikit/uicolor

| Tag | Page |
|---|---|
| [C] | UC |
| [RGB] | UC/init(red:green:blue:alpha:) |
| [Named] | UC/init(named:) (read 2026-12-19) |
| [W] | UC/init(white:alpha:) |
| [HSB] | UC/init(hue:saturation:brightness:alpha:) |
| [CG] | UC/init(cgcolor:)-27r9g |
| [CGo] | UC/init(cgcolor:)-58l83 and UC/init(cgcolor:)-9d9vs |
| [Get] | UC/cgcolor |
| [GR] | UC/getred(_:green:blue:alpha:) |
| [GW] | UC/getwhite(_:alpha:) |
| [GH] | UC/gethue(_:saturation:brightness:alpha:) |
| [A] | UC/withalphacomponent(_:) |
| [Fixed] | UC/black, blue, brown, clear, cyan, darkgray, gray, green, lightgray, magenta, orange, purple, red, white, yellow |
| [Text] | UC/darktext, UC/lighttext |
| [Dyn] | UC/init(dynamicprovider:), UC/resolvedcolor(with:) |
| [Std] | https://developer.apple.com/documentation/uikit/standard-colors and the page of each adaptable color it lists |
| [UI] | https://developer.apple.com/documentation/uikit/ui-element-colors and the page of each color it lists |
| [Make] | https://developer.apple.com/documentation/uikit/color-creation |
| [Space] | https://developer.apple.com/documentation/uikit/determining-color-values-with-color-spaces |
| [T] | https://developer.apple.com/documentation/uikit/uitraitcollection |
| [Eq] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isequal(_:) and `hash` beside it |
| [Init] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/init() |
| [OV] | https://github.com/swiftlang/swift/blob/swift-5.0-RELEASE/stdlib/public/SDK/UIKit/UIKit.swift (Apple's official OSS, an old release) |

The [Eq] pages and the page of `NSCopying.copy(with:)` are cited as the pages of the requirements;
they were not read again for this area.

## Scope

The entries of this area in `api-docs/UIKit.json`, declared in two files:

- `Sources/UIKit/UIColor.swift`, which this area implements: the class, the four initializers
  [RGB], [W], [HSB], [CG], `cgColor`, the three getters, `withAlphaComponent(_:)`, `isEqual(_:)`,
  `hash`, `copy(with:)`, `init()`, `description`, `debugDescription`, the fifteen colors of [Fixed], and `darkText` and `lightText`, which are
  system colors by name and do not adapt [Text]. `init(dynamicProvider:)` is declared there too,
  because an extension cannot hold a designated initializer. It retains its provider for explicit resolution.
- `resolvedColor(with:)` in `Sources/UIKit/UIColor.swift` passes the supplied collection to the
  retained provider and resolves any dynamic result with the same collection until a fixed color
  is obtained. Fixed colors return themselves. This follows [Dyn].
- `Sources/UIKit/UIColor+Dynamic.swift` implements the eighteen adaptable colors of [Std] and the twenty
  colors of [UI] but the two of [Text], using the observed palette in U33. The inventory in
  `UIKit/UITraitCollection` ([TraitStyleInventory.md](TraitStyleInventory.md)) includes the style
  initializer and getter of `UITraitCollection` and the three style cases of `UIUserInterfaceStyle`,
  along with the enum's other documented members and conformances. The inventory of other trait
  collection members remains incomplete. The six style entries have successful compilation
  or style-roundtrip goldens in this area. Their availability metadata comes from the separate
  trait inventory; the UIColor oracle observations establish compilation and round-trip behavior.

How the entries were transcribed:

- A platform a page names without a version is `null`. The pages of [Text] give no version at all, so
  their `availability` is empty, which `tools/api-coverage` counts as current.
- `isEqual(_:)`, `hash`, `copy(with:)`, `init()`, `description` and `debugDescription` have no page
  under `UIColor`; they carry `requirementOf`, cite the page of the protocol or of `NSObject` [Init], and have the availability of the class.
- The conformances are those [C] lists, without `Copyable` and `Escapable`, which every class has, and
  without those named below.

Not in this area, each recorded in `docs/known-gaps.md`: archiving, item providers, Display P3, the
exposure and headroom members, prominence, remaining named and resource color initializers, pattern images,
`CIColor`, SwiftUI's `Color`, `accessibilityName`, the three drawing methods, and color literals.

Two things are in the area and are not pursued in it; the probes that show them stay unchanged and
failing, and no further probe is added for either:

- the last bits of a value that passes through a conversion between color spaces, which is the
  arithmetic of `CoreGraphics/CGColor` and not of `UIColor`;
- that two `UIColor()` are one object. A class initializer in Swift cannot return an existing object.

`docs/known-gaps.md`, "UIKit/UIColor", names each of these probes. An implementation is judged by the
other probes of the area, and must not bend a conversion to the recorded samples.

## Documented behavior

Named asset colors [Named]
- `init?(named name: String)` looks up a color by its asset name and uses the asset's specified
  color space. The oracle golden for `compile_UIColor_init_named` records successful compilation.
  Both `named_color_empty` and `named_color_missing` record a nil result. A successful lookup needs an
  asset catalog in the app's main bundle, which the probes' host does not have; the test app
  `Tests/NamedColorApp` observes it: universal sRGB sets give `kCGColorSpaceSRGB` colors with the stated
  components, a dark variant for dark traits (`Tests/NamedColorApp/recorded-launch.json`; see
  `docs/spec/nashi/Resources.md`).

The type
- A color is a class instance derived from `NSObject`; [C] lists it as `Sendable`, and asks that what a
  subclass adds be safe on any thread. Subclassing is meant for further color spaces or models [C].
- It usually stores its value as a `CGColor` with a space [Space].

Spaces and ranges. What the pages say for apps linked for iOS 9 and earlier does not apply to Nashi.
- Since iOS 10 the spaces are extended sRGB and extended gray, and components are kept outside
  0 to 1 [Space].
- [RGB] and [HSB] make a color in extended sRGB and never clamp the color components. Alpha is clamped
  to 0 to 1.
- [W] does not clamp the white component and clamps alpha. Its page says the color is
  in the device gray space, while [Space] says extended gray (U1).
- [CG] keeps the space of the given `CGColor`.

Getters
- [GR] gives red, green, blue and alpha, [GW] white and alpha, [GH] hue, saturation, brightness and
  alpha. Every pointer is optional.
- They convert when the color's space is compatible and return true; otherwise they return false and
  leave the arguments as they were. No page says which spaces are compatible.
- Values may lie outside 0 to 1, which means outside the sRGB gamut. Alpha is in 0 to 1.
- `cgColor` is the Quartz color of the object. It does not follow a later change of appearance [Get].

Alpha
- [A] gives a color of the same space and components with another alpha, clamped to 0 to 1.

Fixed colors, all with alpha 1 but `clear` [Fixed]

| Color | Documented value | Color | Documented value |
|---|---|---|---|
| `black` | gray 0, called a color in sRGB | `red` | 1, 0, 0 |
| `darkGray` | gray 1/3 | `green` | 0, 1, 0 |
| `gray` | gray 0.5 | `blue` | 0, 0, 1 |
| `lightGray` | gray 2/3 | `cyan` | 0, 1, 1 |
| `white` | gray 1 | `magenta` | 1, 0, 1 |
| `clear` | gray 0, alpha 0 | `yellow` | 1, 1, 0 |
| `brown` | 0.6, 0.4, 0.2 | `orange` | 1, 0.5, 0 |
| | | `purple` | 0.5, 0, 0.5 |

- `darkText` is for a light background and `lightText` for a dark one; neither adapts. No page gives
  their values [Text].

Dynamic colors
- `init(dynamicProvider:)` takes a closure that makes the color for a trait collection.
  `resolvedColor(with:)` gives the color for the given traits, which is no longer dynamic [Dyn].
- The adaptable colors follow the trait environment [Std], [UI]. `tintColor` resolves at run time to
  the tint of the app or of the hierarchy [UI].

Equality
- No page under `UIColor` says when two colors are equal. [C] lists `Equatable` and `Hashable`, which
  come from `NSObject`; equal objects must have equal hashes [Eq].

## What other areas already give

`docs/spec/CoreGraphics/CGColor.md` holds the goldens of `CGColor`: it keeps `Double` components, its
equality compares space and components, the copy with another alpha does not clamp, and its conversion
between spaces follows recorded rules. They are facts about `CGColor`, and only candidates here. That
[A] promises a clamp where the `CGColor` copy has none is one place where `UIColor` cannot be assumed
to pass a call on.

## Unspecified: confirm with a probe

Components are recorded with their bits as well as their values, since `Double` and `Float` precision
must be told apart. The space is `cgColor.colorSpace?.name`.

Creation
- U1. The space name, component count and components of `cgColor` for [RGB], [W] and [HSB]. For [W] the
  candidates are device gray, extended gray and gamma 2.2 gray.
- U2. Precision: 0.1, 1.0/3.0 and 0.7 through each initializer, read from `cgColor` and from
  the getter. The candidates are the `Double` given, or the nearest `Float`.
- U3. Out of range: -0.5 and 1.5 as each color component and as alpha, through [RGB], [W], [HSB]. The
  space of a color with components outside 0 to 1 against that of one inside.
- U4. NaN, both infinities and -0.0 as a component and as alpha, through [RGB] and [W].
- U5. HSB to RGB: the six corners (hue 0, 1/6, 2/6, 3/6, 4/6, 5/6 at full saturation and brightness), one
  hue inside each sextant with saturation 0.6 and brightness 0.8, saturation 0, and brightness 0. The candidate is
  the usual hexagonal model; the bits show its order of operations.
- U6. HSB with hue 1, 1.25 and -0.25: wrapped around the circle, clamped, or carried on linearly.
  Saturation and brightness at -0.5 and 1.5, which [HSB] says are not clamped: the RGB components that result.

`init(cgColor:)`
- U7. With a `CGColor` of each of the six spaces of the `CGColor` area and of the two generic spaces:
  whether `cgColor` returns the same object, an equal one, or one of another space. Also cover the
  extended linear sRGB and extended linear gray spaces accepted in CoreGraphics/CGColor U30,
  for stored components and space preservation.
- U8. The result and the values of the three getters for each of the original eight spaces of U7, with components
  that tell conversions apart: (0.2, 0.4, 0.6) for RGB and 0.18 for gray.
- U9. A `CGColor` whose alpha lies outside 0 to 1, which `copy(alpha:)` can make: `cgColor`, and the
  alpha of each getter, clamped or not.

Getters
- U10. `getRed` of a gray color: false, or true with the white value repeated or converted between curves.
- U11. `getWhite` of an RGB color, for the primaries, (0.5, 0.5, 0.5) and (0.2, 0.4, 0.6): false with the
  arguments unchanged, or true, and then by which weights and on linear or encoded values.
- U12. `getHue` of the primaries, the secondaries, (0.2, 0.4, 0.6), (0.6, 0.4, 0.2) and (0.8, 0.2, 0.5).
  Without chroma, for black, white and a gray, in RGB and from [W]: which hue and saturation are given.
  With red the largest and blue above green: whether hue is in 0 to 1 or negative.
- U13. `getHue` of components outside 0 to 1, such as (1.5, 0.5, 0.2), (-0.5, 0.2, 0.4) and (-0.2, -0.4, -0.6).
- U14. HSB in and out: whether (0.35, 0.6, 0.8) comes back with the same bits, and what hue 1
  and saturation 0 with hue 0.3 come back as.
- U15. nil for every pointer, and for all but one: the Bool result, and whether the one is written.

Alpha
- U16. `withAlphaComponent(_:)` with 0, 0.5, 1, -0.5, 1.5 and NaN on an RGB, a gray and a
  `cgColor`-made color: the space, the components, and the alpha, whose clamp [A] promises.
- U17. The same with the alpha the color already has: the same object or another one; equal or not.

Fixed colors
- U18. The space, components and alpha of `cgColor`, and the result of the three getters, for all
  fifteen colors of [Fixed] and the two of [Text]. No rule generates them, so the domain is recorded
  whole. It shows whether the grays are in a gray or an RGB space (the page of `black` says sRGB), and whether 1/3 and
  2/3 are the fractions or decimals cut short.
- U19. Whether two reads of one fixed color give the same object.

Equality and hash
- U20. Each fixed color against a color made from its documented components, by [RGB] and by [W]. White
  as gray against (1, 1, 1); red by [RGB] against red by [HSB].
- U21. Pairs that differ only in alpha; two fully clear colors of different components; 0.0 against -0.0;
  two values that differ only below `Float` precision; a NaN component against itself and against a
  second color made alike.
- U22. A color by [RGB] against `init(cgColor:)` of its own `cgColor`, and against one of equal
  components in device RGB, sRGB and extended sRGB.
- U23. `isEqual(_:)` with nil, a string, and the color's `cgColor`.
- U24. Whether the equal pairs of U20 to U22 have equal `hash` and `hashValue` and collapse in a `Set`. Hash
  values themselves are not recorded.

Object
- U25. `copy()` and `copy(with:)`: the same object or another one, equal or not.
- U26. `description` and `debugDescription` of an RGB, a gray and a `cgColor`-made color, and of
  (0.1, 1.0/3.0, 1.5), which shows the number format. Where a text holds an address, the probe records only that it does.
- U27. `UIColor()`: whether it compiles, and if it does, what `cgColor` and the getters give.
  Answered under "Probe coverage"; the target declares it.
- U28. `String(reflecting: UIColor.self)`. The class of an instance is not probed: it
  may be a private class.
- U29. Whether `init(CGColor:)`, spelled as on the two pages of [CGo], compiles. Those pages carry a
  declaration and no text, beside the documented `init(cgColor:)`. It is not declared here.
- U30. Whether `UIColor` compiles in a `@Sendable` closure under strict concurrency.
- U31. A subclass that overrides `withAlphaComponent(_:)` and calls `super`: whether it compiles, and what
  the call gives.

Compile probes
- U32. Every entry of `api-docs/UIKit.json` has a compile probe, among them the members that keep their trap:
  a compile probe names a member and never calls it. `darkText` and `lightText` are the ones whose
  pages state no iOS version.

## Not probed

- Dynamic color equality is taken up in "Equality of dynamic colors" below (E1–E10).
- Dynamic color descriptions, copying and alpha replacement using current traits remain unobserved; for
  `cgColor` and `getRed` see [UITraitCollection.md](UITraitCollection.md), U10. The target traps for description and debugDescription of dynamic colors. Interface
  level and accessibility contrast may also vary adaptable colors.
- The behavior of cyclic provider chains remains unobserved.

- A pattern `CGColor`, which is the likely case of a space the getters refuse. The target declares no
  patterns. If every color of U8 converts, the false result and the untouched arguments stay unobserved.

## Explicit style resolution

The existing [T] and [Dyn] references describe traits and explicit resolution.
The public style initializer, style getter and enum used by the resolution calls
are declared using the entries and availability in `UIKit/UITraitCollection`
from [TraitStyleInventory.md](TraitStyleInventory.md). The three UIColor compile
probes also have successful oracle goldens. Raw integer values and the SwiftUI
initializer are outside the scope of explicit color resolution.

- U33. The five public semantic resolution probes cover the full palette listed in
  the area's inventory, including legacy text and table background colors. Each
  records getter success, RGBA values and bits, and resolved Quartz space and
  components and bits for explicitly constructed light, dark and unspecified styles.
  Tint color is observed under the oracle host's standing app tint, and unspecified
  style under the host's standing default appearance. The probes change neither.
  The goldens establish these observations for the host:

  - `semantic_accent_resolution` and `semantic_gray_resolution`: the twelve accent
    colors and `systemGray` are bounded sRGB; `systemGray2` through `systemGray6`
    use extended sRGB. The RGB channels are expressed as integer multiples of
    1/255 and all alphas are one. `systemGray` has the same values in both styles.
  - `semantic_background_resolution`: the primary background is extended gray
    white in light and black in dark. The secondary background is extended sRGB
    (242, 242, 247)/255 in light and (28, 28, 30)/255 in dark. The tertiary
    background is extended gray white in light and extended sRGB (44, 44, 46)/255
    in dark. Grouped backgrounds use the same values, in the combinations given
    by the golden; the legacy table background matches the grouped primary.
  - `semantic_fill_resolution`: all four fills use extended sRGB with channels
    in integer multiples of 1/255; their light and dark alphas are respectively
    (0.20, 0.36), (0.16, 0.32), (0.12, 0.24) and (0.08, 0.18).
  - `semantic_foreground_resolution`: `label` uses gamma 2.2 gray at zero in light
    and one in dark, with alpha one. The dark label RGB getter produces 1 + 2^-23
    in each channel, while its Quartz components are exactly one. This agrees
    with the gray-to-extended-sRGB endpoint observation in CoreGraphics/CGColor
    `conversion_ramp_gamma_gray_to_extended_srgb`. Secondary, tertiary and
    quaternary labels and placeholder text use bounded sRGB. Separator,
    opaque separator and link use extended sRGB. Tint matches the system blue
    components in bounded sRGB under the observed host tint. Fixed `darkText`
    and `lightText` retain their extended gray components.
  - Every recorded getter succeeds. Unspecified style has the same recorded
    values and space as light throughout. The target uses the light palette
    for unspecified style until a trait environment is available.

  The target's bounded gray-to-RGB getter models the observed conversion via
  normalized Float sRGB decoding and reciprocal-scale encoding. It gives the
  observed unit endpoint and the 0.18 gray control. The exact conversion rounding
  over the full range remains unresolved as described in CoreGraphics/CGColor.
- U34. `dynamic_provider_resolution` distinguishes eager invocation, invocation
  on each resolution and reuse by resolving a provider repeatedly in different
  styles. It records the invocation count and delivered styles before and after
  resolution, returned Quartz components and identity against the supplied colors.
  `fixed_resolution_identity` records identity and components for independently
  initialized RGB and gray colors and a fixed named color in all three styles.
  The goldens record no calls at initialization and exactly one call per explicit
  resolution, even on repeated styles. The provider sees each requested style,
  including unspecified, and return values have the same identity and components
  as its results. Fixed colors retain identity and components in all three styles.
  Two additional public probes distinguish returning a dynamic color intact from
  resolving it recursively. `dynamic_provider_nested_resolution` returns a second
  provider-backed color with distinct fixed results for light, dark and unspecified
  styles. It records each provider's delivered styles and count at construction,
  after explicit resolution, after reading the result's Quartz color and after a
  second explicit resolution. Components, Quartz space and identity distinguish
  the inner dynamic color from each of its possible fixed results.
  `dynamic_provider_semantic_resolution` performs the same explicit style sequence
  with a provider returning `UIColor.label`, comparing identity and Quartz values
  with direct semantic resolution. The probes change no process-wide trait state.
  The goldens record both custom providers called once per explicit resolution,
  each with the requested light or dark style, including the repeated light
  resolution. The result is identical to the corresponding fixed color and
  differs from the inner dynamic color. Reading Quartz and resolving that fixed
  result again add no provider calls. The semantic-provider golden similarly
  records one outer call per resolution and components and space matching direct
  label resolution, with identity distinct from the dynamic label. These
  observations confirm that explicit resolution continues through returned
  dynamic colors using the requested traits.
- U35. `trait_style_roundtrip` records whether each of the three style cases
  is preserved by the initializer and getter, without relying on raw values.
  All three golden rows confirm exact style preservation.

The target judge after rebasing onto the trait inventory reports 211/223 public probes passing. All thirteen new
compile, trait style, semantic palette and explicit resolution probes pass,
including both nested resolution probes.
The twelve earlier failures remain listed in `docs/known-gaps/UIKit/UIColor.md`.
- The holdout in UIKit/UIColor samples explicit resolution across palette categories
  with a changed style sequence and dynamic provider invocation and identity with
  different returned colors and resolution order. Full coverage resides under
  `conformance/holdout/`.


## Equality of dynamic colors

Read 2026-12-20, one page at a time:

| Tag | Page |
|---|---|
| [Dyn] | https://developer.apple.com/documentation/uikit/uicolor/init(dynamicprovider:) |
| [C] | https://developer.apple.com/documentation/uikit/uicolor |
| [Eq] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isequal(_:) |
| [Op] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/==(_:_:) (declaration only, no text) |
| [OvO] | https://github.com/swiftlang/swift/blob/swift-5.0-RELEASE/stdlib/public/SDK/ObjectiveC/ObjectiveC.swift (Apple's official OSS, an old release) |

Documented behavior
- [Dyn] (iOS 13.0) says only that the color's components come from the block for the traits that
  are active, and that the block makes a new color from the trait collection it receives. It says
  nothing about comparing such a color, about whether the block runs during a comparison, or about
  the hash.
- [C] lists `Equatable` and `Hashable` among the conformances and has no topic on comparison.
- [Eq]: each class defines what equality means for it; two objects that compare equal must report
  the same hash. The receiver may be handed nil.
- [OvO]: the Swift overlay defines `==` on two `NSObject`s as a call of `isEqual(_:)` on the left
  operand, and `hashValue` as `hash`. [Op] carries the same declaration without text. So `==` and
  `isEqual(_:)` agree whenever the left operand is the receiver; whether `isEqual(_:)` is symmetric
  for colors is a property of `UIColor` and stays open (E5).

What the item needs
- The rule must hold in `UIColor` for every caller: a comparison where one or both colors are dynamic
  answers a Boolean and ends no process. Nashi's present behavior ends the process for such pairs
  (see "Not probed"); that is the defect to remove, not a property of the oracle.

Unspecified: confirm with a probe. Each answer is recorded for `isEqual(_:)` in both orders, for `==`
and `!=`, for `hash` equality, and for whether a `Set` of the pair holds one or two members. Each probe
also counts the provider calls made by the comparison alone, and records the styles they receive,
so that a rule that resolves the colors to compare them can be told from one that compares objects.
- E1. One dynamic color against itself (the same reference): equal or not.
- E2. Two colors made by `init(dynamicProvider:)` from one closure value stored in a variable:
  equal, or unequal because they are two objects.
- E3. Two colors from two distinct closures with identical bodies returning the same fixed colors
  for light, dark and unspecified: equal or not.
- E4. Two colors from closures that return different fixed colors in dark only, and in light only:
  equal or not. Together with E3 this separates "compare resolved values in the current style",
  "compare in every style" and "compare identity".
- E5. A dynamic color whose provider returns a fixed color for every style against that fixed
  color, each order: equal in neither, in one (asymmetric), or in both. Repeat with a provider that
  returns the fixed color only for light and another color for dark, under the host's standing
  style, which the probe records but does not change.
- E6. Two reads of each semantic color (for example `label`, `systemBackground`, `systemBlue`,
  `tintColor`): the same object or not, and equal or not.
- E7. Each semantic color against every other one. No rule on the pages generates which pairs are
  equal (`systemGray` has the same values in both styles by U33, and some backgrounds resolve alike
  per style), so the matrix of the semantic palette listed for U33 is recorded whole: one Boolean
  per ordered pair, plus `hash` equality per pair.
- E8. A semantic color against the fixed color it resolves to in the host style (for example
  `systemGray` against its resolved light color, `label` against `black` and against its own
  `resolvedColor(with:)` result), each order.
- E9. A dynamic color against `resolvedColor(with:)` of itself for light, and two results of
  resolving one dynamic color twice with the same style, which U34 shows are fixed colors.
- E10. A dynamic color against nil, a string and its own `cgColor` through `isEqual(_:)`.

If any comparison ends the process on the oracle, the memo records only that it ended, the pair,
and the probes on either side of it (R66).

The recorded answers to E1–E10 are under "Dynamic equality probe coverage" below.

## Probe coverage

The public oracle goldens answer the following:

- U1–U4. RGB and HSB use extended sRGB; white uses extended gray, contrary to the device-gray wording in [W]. Components and alpha retain Double precision. Components may be extended or nonfinite; alpha clamps infinities and out-of-range finite values, preserves NaN and signed zero (creation, range and nonfinite probes for RGB and white).
- U5–U6. The six HSB sextants use the usual hexagonal conversion with unrestricted saturation and brightness. Positive hue wraps; the initially sampled negative hues yield zero RGB (hsb_sextant_corners, hsb_sextant_interiors, hsb_hue_outside, hsb_range_0 through 3).
- U7–U9. CGColor initialization preserves space and components. Extended gray and extended sRGB return an equal but distinct Quartz object; the other six spaces retain object identity. Getter alpha preserves out-of-range values (cgcolor_preservation, cgcolor_getRed, cgcolor_getWhite, cgcolor_getHue, cgcolor_outside_alpha and its getter probes).
- U10–U15. Native gray repeats its component for RGB; RGB converts to gray through a color space conversion at Float precision. Hue is in the positive circle and saturation is zero when maximum RGB is nonpositive or there is no chroma. All optional-output combinations succeed for initialized colors (getRed_gray, getWhite_rgb, getHue_rgb, getHue_achromatic, getHue_extended, hsb_roundtrip and optional-output probes).
- U16–U17. Native colors clamp replacement alpha and retain identity for unchanged alpha. Non-extended Quartz colors preserve even out-of-range replacement alpha and return a distinct UIColor for unchanged alpha, contrary to the unconditional clamp wording in [A] (withAlpha_rgb, withAlpha_gray, withAlpha_cgcolor and withAlpha_same_*).
- U18–U19. All fixed colors have the documented components in the extended spaces. darkText is gray zero with alpha one; lightText is gray one with alpha 0.6. Each fixed color is a singleton (fixed_cgcolor, fixed_getRed, fixed_getWhite, fixed_getHue, fixed_identity).
- U20–U24. Native extended color equality requires matching space and Double components, including alpha. Signed zero compares equal, distinct NaNs compare unequal, and self-comparison succeeds. Noncolors compare unequal and equal pairs have equal hashes (equality_* and isEqual_other_types, fixed_equality_gray and fixed_equality_rgb). Nonnative Quartz-backed equality is covered separately below.
- U25–U26. Copying returns self. Descriptions use a space label and components formatted to six significant digits (copy_identity, description_format).
- U27. UIColor() compiles; both reads compare identical, and the three getters return false without modifying outputs (default_initializer, default_getRed, default_getWhite, default_getHue).
- U28. reflect_UIColor records UIColor.
- U29. The original spelling init(CGColor:) was rejected with a rename diagnostic indicating obsoletion in Swift 3; the repaired compile probe uses init(cgColor:).
- U30–U32. The sendable capture and subclass override compile and succeed. Compile-only probes cover the declared adaptable and trait-dependent members.

The first target judge reported 155/162 public probes passing. The remaining color getter
failures are the Float rounding of color space conversions, also unresolved in the
CoreGraphics memo. The no-argument initializer identity and reflected type name
also differ.

## Additional oracle observations

- The six `conversion_*_getRed` and `conversion_*_getWhite` probes confirm
  that every getter result matches the direct CGColor conversion to extended
  sRGB or extended gray, including the input alpha and exact component bits.
  For device RGB to extended sRGB, only 2 of 21 staged conversions match;
  for extended sRGB to itself, only 3 of 23 staged conversions match.
  All gray results of device RGB and extended sRGB match the staged route.
  Generic RGB to extended sRGB matches the staged conversion in all 21
  cases, but generic RGB to extended gray matches in only 13 of 21.
  The target therefore uses direct conversion where conversion is needed.
  The oracle intermediates reveal that the generic RGB direct linear-gray
  conversion can differ from a conversion via linear sRGB. The exact
  Float transfer-function and matrix arithmetic remains unresolved.
  Evaluating the usual sRGB power encoding with Double or Float powers,
  Float logarithm/exponential, fused multiply-add and reciprocal scaling on
  the 45 distinct sampled linear-gray inputs and output pairs matched at
  most 30 of the 45 pairs. These observations do not establish a complete
  rounding rule.
- `hsb_small_negative_hues` shows a truncating integer sector of the hue
  scaled to six sectors ("Hue arithmetic" below gives the order of the
  reduction and the scaling). Negative fractional
  sectors between -1 and zero use sector zero with a negative fraction;
  negative integer sectors give zero RGB. Negative integral hues wrap to
  red with the usual saturation. The `hsb_hue_*infinity` and
  `hsb_hue_nan` probes show hue infinity and NaN use sector zero with a
  signed NaN in the interpolated component. Nonfinite brightness or
  saturation propagates through the hexagonal arithmetic
  (`hsb_brightness_*`, `hsb_saturation_*`). Nonfinite alpha clamps
  infinities and keeps NaN (`hsb_alpha_*`).
- `cgcolor_extended_rgb_alpha_initialization` and
  `cgcolor_extended_gray_alpha_initialization` show that native extended
  colors keep the original alpha for all three UIColor getters, while
  their newly made CGColor clamps finite values outside 0 to 1 and
  preserves NaN. The corresponding `cgcolor_extended_*_alpha_replacement`
  probes confirm clamping and NaN preservation for the returned CGColor,
  with distinct UIColor identity for all three replacements.

After implementing these observations, the target judge reports 172/185 public
probes passing. All seventeen new HSB and alpha probes pass. The remaining
thirteen failures consist of eleven color-space conversion probes (five
original and six new), the no-argument initializer identity and the
reflected name.

## Equality with clamped Quartz alpha

The `cgcolor_extended_*_clamped_alpha_equality` probes establish that
UIColor equality and hash use the original component alpha even when the
Quartz colors have equal clamped alpha. Distinct negative original alphas
and distinct alphas greater than one compare unequal, including comparisons
with the corresponding endpoint. The equal-original-alpha controls compare
equal and have equal hashes. The `cgcolor_extended_*_clamped_alpha_identity`
probes show that replacing such a color's alpha with its original value,
another value clamped to the same endpoint, or the endpoint itself creates
a distinct and unequal UIColor with the clamped getter alpha and an equal
CGColor. The original alpha is compared to the clamped replacement alpha
when deciding whether to return self. The target judge reports 176/189
public probes passing, including all four of these new probes. The thirteen
previously recorded failures remain unchanged.

## Further conversion probes

The direct generic RGB to extended linear gray matrix and its accumulation
rounding are investigated at the CGColor conversion entry point in
`docs/spec/CoreGraphics/CGColor.md` U39. The new independent primary ramps
and mixed low-intensity probes establish the direct coefficients
0.241912841796875, 0.6736297607421875 and 0.0844573974609375. The
direct generic RGB-to-gray path uses these coefficients rather than the
composition via extended linear sRGB. All 168 low mixed observations
agree with the candidate but do not distinguish accumulation order. The
nonlinear transfer rounding still differs at several primary ramp inputs.
The target judge now reports 177/189 public probes passing.
The direct matrix correction makes `cgcolor_getWhite` pass, leaving twelve
previously recorded failures.

With the goldens of `compile_UIColor_init`, `compile_UIColor_description`
and `compile_UIColor_debugDescription`, the target judge reports 180/192
public probes passing. All three compile probes pass. The twelve failures
remain those named in `docs/known-gaps.md`, with representative exact
oracle and target bits from the current judge diagnostics recorded there.

## Additional oracle observations of nonfinite values and descriptions

- U6. `hsb_hue_multiplication_boundary` records extended sRGB with the same
  sector-zero, zero-fraction components for all eight finite hues, of both signs,
  on either side of multiplication overflow and at the largest finite magnitude.
  `hsb_nonfinite_combinations` records extended sRGB and alpha 0.7 throughout.
  For hue 0.35, green retains brightness and red and blue follow the sextant's
  arithmetic, including NaN when saturation or brightness is NaN and signed
  infinities when the interpolated factors and brightness are infinite. For
  NaN or infinite hue, red retains brightness, blue is brightness times
  (1 - saturation), and green is a quiet NaN with the hue's sign, even when
  saturation and brightness are nonfinite.
- U13. In `getHue_nonfinite`, both getters succeed in all twelve cases and
  `getRed` preserves the components and alpha. The following are the observed
  hue, saturation and brightness for each input (other RGB components are
  0.2, 0.4, 0.6, respectively; alpha is always 0.7). All recorded NaNs in the
  hue getter have positive sign.

  | Nonfinite component | NaN | +infinity | -infinity |
  |---|---|---|---|
  | Red | NaN, NaN, 0.6 | NaN, NaN, +infinity | 1/2, +infinity, 0.6 |
  | Green | NaN, 2/3, 0.6 | NaN, NaN, +infinity | 5/6, +infinity, 0.6 |
  | Blue | 0, 0, NaN | NaN, NaN, +infinity | 1/6, +infinity, 0.4 |
  | White | 0, 0, NaN | 0, 0, +infinity | 0, 0, -infinity |

- U26. `description_cgcolor_spaces` records identical description and debug
  description strings with no addresses in all eight spaces. Device RGB,
  sRGB and generic RGB use `kCGColorSpaceModelRGB`, and device gray, gamma
  2.2 gray and generic gray use `kCGColorSpaceModelMonochrome`. The extended
  nonlinear spaces use `UIExtendedSRGBColorSpace` and `UIExtendedGrayColorSpace`.
  Each label is followed by the space-separated formatted components.
- U7, U9, U16–U17, U26. `cgcolor_extended_linear_preservation` covers the
  two extended linear spaces from CoreGraphics/CGColor U30. Both retain the
  original Quartz object and components, including out-of-range source alphas.
  Every alpha replacement creates a distinct UIColor and preserves the
  specified alpha, including values outside 0...1. An unchanged alpha yields
  the same Quartz object and an equal UIColor, while changed alpha yields
  a distinct Quartz object and unequal UIColor. In
  `description_extended_linear_spaces`, both descriptions use their model
  labels and components. Extended linear RGB additionally appends
  ` contentHeadroom=undefined`; extended linear gray has no suffix.

The target judge reports 186/198 public probes passing, including all six
additional probes above. The twelve documented failures remain unchanged.

## Further oracle observations of extreme RGB components

- U13. `getHue_nonfinite_combinations` records successful getters with
  alpha 0.7 across all 64 combinations of finite controls, NaN and both
  infinities in RGB, and all 24 finite extreme permutations. NaN in any
  RGB position makes the brightness equal to blue. When brightness is
  nonpositive or NaN, hue and saturation are zero. Three positive-infinite
  RGB components give positive NaN hue and saturation and infinite brightness
  (native white at positive infinity instead gives zero hue and saturation,
  as recorded by `getHue_nonfinite`). Two negative-infinite components and
  a positive finite component give NaN hue and infinite saturation. With
  positive-infinite red, NaN green and finite positive blue, the saturation
  is negative infinity and hue is NaN. The finite extreme permutations at
  and below half the largest finite magnitude have saturation 2. The six hues
  for the permutations of (+m, -m, 0), (+m, 0, -m), (-m, +m, 0),
  (0, +m, -m), (-m, 0, +m), (0, -m, +m) are 11/12, 1/12, 5/12,
  1/4, 7/12, 3/4. Immediately above that boundary and at 1e308, saturation
  becomes positive infinity and the corresponding hues are 5/6, 1/6, 1/2,
  1/6, 1/2, 5/6. These observations agree with selecting the maximum by
  ordered comparisons before comparing the remaining two components for
  the minimum, and with unit distance for the unique minimum when finite
  brightness and infinite chroma would otherwise yield infinity/infinity.
- U26. `description_number_boundaries` records identical descriptions and
  debug descriptions for native RGB and white, with no addresses. Six
  significant digits are used, switching to exponent notation below 1e-4
  or at 1e6 after rounding. For instance, 0.0000999999 prints `9.99999e-05`,
  0.00009999999 prints `0.0001`, 999999.9 prints `1e+06`, and 1e308 prints
  `1e+308`. Signed zeros print `0` and `-0`, infinities `inf` and `-inf`,
  and both NaN signs print `nan`.

The target judge reports 188/200 public probes passing. Both additional
probes pass and the twelve documented known gaps remain unchanged.

## Additional oracle observations of Quartz-backed equality and descriptions

- U20–U24. `equality_nonnative_cgcolor` records equal UIColor pairs for
  separately constructed Quartz colors with identical component bits,
  including a quiet NaN, and for two UIColors backed by the same NaN-containing
  Quartz color. Opposite signs of zero and differing components compare
  unequal. All eight tested nonnative RGB and gray spaces, including the two
  linear spaces, agree on these results. Equal-component cross-space pairs
  (device RGB and sRGB, device gray and gamma 2.2 gray) compare unequal.
  Equality is symmetric and equal pairs have equal hashes and collapse to
  one Set member; unequal pairs retain two. These observations agree with
  delegating equality and hashing to the retained CGColor, whose equality
  compares component bits and space (CoreGraphics/CGColor memo).
- U26. `description_cgcolor_alpha` records the original alpha in both
  description properties for all five tested spaces. Native extended sRGB
  and extended gray print `-0.5` and `1.5` although their exposed `cgColor`
  clamps those alphas to zero and one. The sRGB and extended linear spaces
  retain and print the supplied alpha. All five print `nan` for NaN alpha.
  Extended linear RGB keeps its `contentHeadroom=undefined` suffix.

The target judge reports 190/202 public probes passing, including both
additional probes. The twelve documented known gaps remain unchanged.

## Hue arithmetic and alpha replacement of native colors

Four probes with goldens combine inputs that the earlier ones vary one at a time. The rules below are
in `Double`, rounded after each operation in the order written. They were evaluated against the
goldens named and give every recorded RGB or HSB bit of them.

- U5, U6. HSB to RGB. Reduce the hue first and scale it after: `x = fmod(hue, 1) * 6`, sector `i` the
  integer part of `x` toward zero, `f = x - i`. With `s` and `b` for saturation and brightness:
  `p = b * (1 - s)`, `q = b * (1 - s * f)`, `t = b * (1 - s * (1 - f))`. Sectors 0 to 5 give
  (b, t, p), (q, b, p), (p, b, t), (p, q, b), (t, p, b), (b, p, q); a negative sector gives zero RGB.
  `fmod(hue * 6, 6)` is not the rule: in `hsb_finite_sector_boundaries` it misses the last bits
  of green for the hue next above 1, in two of the three saturation and brightness pairs. Goldens:
  `hsb_finite_sector_boundaries` (63 colors), `hsb_finite_extended_interactions` (50),
  `hsb_small_negative_hues`, `hsb_hue_outside`, `hsb_hue_multiplication_boundary`.
- U12, U13. RGB to HSB for finite components. `M` is the largest component, `d` is `M` less the
  smallest. When maximum components compare equal, brightness preserves the first maximum in RGB
  order, including its signed zero (`getHue_finite_component_orderings`). If `M <= 0` or `d` is 0,
  hue and saturation are 0. Otherwise saturation is `d / M`, and with
  `r' = (M - r) / d`, and `g'` and `b'` likewise, `k` is `b' - g'` when red equals `M`, else
  `2 + (r' - b')` when green does, else `4 + (g' - r')`. The hue is `k / 6`, or `(k + 6) / 6` when `k`
  is negative. Dividing the difference of two components by `d` directly, or adding 1 after the
  division by 6, misses recorded bits of `getHue_finite_component_orderings`. Goldens:
  `getHue_finite_component_orderings` (60 colors, with ties, subnormal chroma and signed zeros; every
  call returns true), `getHue_rgb`, `getHue_extended`, `hsb_roundtrip`. Nonfinite components and chroma
  that overflows follow the section on extreme components above.
- U16, U17. `withAlpha_native_getter_interaction`: on RGB, white, HSB and fixed named colors the
  replacement keeps the stored color components, `getRed` succeeds, and its alpha has the bits of the
  alpha of `cgColor`. 0.43 is kept, positive infinity becomes 1, NaN stays NaN. Negative infinity
  becomes positive zero, and -0.0 keeps its sign, unless the original alpha is a zero of either sign:
  then every replacement that clamps to zero gives the original's zero, with its sign. This agrees
  with returning the receiver when the clamped replacement compares equal to its alpha. The
  original color keeps its components and alpha.

## Equality after alpha replacement

The public `equality_after_alpha_replacement` probe records three equal pairs
of native extended RGB, gray and fixed named colors after alpha replacement,
compared with independently constructed colors with the resulting components
and clamped alpha. All three pairs compare equal in both directions, agree in
`hash` and `hashValue`, and have Set cardinality one (U16, U20–U24).

The target judge after the latest oracle run reports 195/207 public probes passing, including the four
hue and alpha interaction probes and the equality-after-alpha-replacement probe.
The twelve documented known gaps remain unchanged.

## Holdout sample of fixed-color behavior

The holdout in UIKit/UIColor also covers HSB initialization with nonfinite
hue, saturation and brightness, tiny negative hues, sector boundaries and
extended finite inputs. It samples native hue getters with nonfinite, tied
and overflowing components; extended-space alpha initialization, replacement
and equality; equality of nonnative Quartz-backed colors; extended linear
space component preservation and alpha replacement; native numeric and Quartz
color descriptions; optional output pointers; and fixed-color equality with
independently constructed colors. These cases use alternative inputs from
the corresponding public behaviors in U5–U7, U9, U12–U17, U20–U24 and U26.
The added sample records neither instance identity nor conversion arithmetic.
The full sample resides under `conformance/holdout/`.

## Ended the process

- Oracle request `001797650861441-b34cfb2c`: reading `cgColor` on a `UIColor`
  created with `UIColor()` (no arguments and no color components supplied)
  terminates the process with an invalid-argument exception. Accessing `cgColor`
  requires a color with a defined color space. The repaired default-initializer
  probe stops after construction and compares object identity. The three
  default getter probes record conversion failure, and a nearby explicitly
  initialized zero-white, zero-alpha color probes Quartz access.

## Dynamic equality probe coverage (E1–E10)

- E1 (`dynamic_equality_self`): a dynamic object equals itself, has the same hash and occupies one set entry.
- E2–E4 (`dynamic_equality_shared_provider`, `dynamic_equality_distinct_providers`, `dynamic_equality_different_providers`): distinct dynamic objects compare unequal even when they share a provider or return identical colors. The observed hashes differ and the set contains two members.
- E5 (`dynamic_equality_fixed`): both constant and varying dynamic colors compare unequal to the fixed color in both orders. The preliminary `cgColor` access sends the light style (raw value 1) to the provider. The target uses the host's standing light style until a trait environment is implemented.
- E6–E7 (`semantic_equality_repeated`, `semantic_equality_matrix`): repeated access to each named semantic color returns the same object. The equality and hash-equality matrices have true entries on the diagonal only.
- E8 (`semantic_equality_resolved`): adaptable colors compare unequal to their resolved fixed colors in light, dark and unspecified styles, and `label` compares unequal to `black`. Fixed legacy text colors retain identity and equality on resolution.
- E9 (`dynamic_equality_resolved`): a provider color compares unequal to its resolved result, while two equal fixed results compare equal and have equal hashes.
- E10 (`dynamic_equality_other_types`): nil, a string and the Quartz color all compare unequal.

All recorded comparisons agree with `==` and `!=` and make no provider calls. The target compares a dynamic color by object identity and hashes that identity. Fixed color equality continues to compare color values. The behavior of `cgColor` in a changing trait environment remains unprobed.

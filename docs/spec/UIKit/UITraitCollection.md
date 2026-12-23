<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UITraitCollection

Spec memo for `UITraitCollection` as a value, `UIMutableTraits`, `UITraitDefinition`, `UITrait` and the enumerations
the collection's members name. How traits reach views, view controllers, windows and scenes (the trait environment,
registering for changes, overrides) belongs to the areas of those types.

## Sources

Read 2026-12-23, one page at a time and more than one second apart, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`. `U` stands for
`https://developer.apple.com/documentation/uikit`; `C` for `U/uitraitcollection`. Each `api-docs` entry carries the
URL of the page that states its declaration and availability.

| Tag | Page |
|---|---|
| [TC] | C |
| [current] | C/current |
| [perform] | C/performascurrent(_:) |
| [differs] | C/hasdifferentcolorappearance(comparedto:) |
| [contains] | C/containstraits(in:) |
| [merge] | C/init(traitsfrom:) |
| [inits] | the pages of the single-trait initializers under C |
| [props] | the pages of the trait properties under C |
| [MT] | U/uimutabletraits-13ja5 |
| [TD] | U/uitraitdefinition-64c15 |
| [trait] | U/uitrait-9423 |
| [resolved] | U/uicolor/resolvedcolor(with:) |
| [font] | U/uifont/preferredfont(fortextstyle:compatiblewith:) |

The members of `UIUserInterfaceStyle` and the compile behavior already recorded for it are in
[TraitStyleInventory.md](TraitStyleInventory.md). `UIContentSizeCategory` is described in
[UIFontMetrics.md](UIFontMetrics.md) and its entries stay in `UIKit/UIContentSizeCategory`.

## Scope

- `UITraitCollection` is transcribed whole in this area, and so are the two protocols, the `UITrait` alias and every
  enumeration filed here. Members of `UIColor`, `UIFont`, `UIImage` and `UIContentSizeCategory` stay in the areas that
  own those types.
- Entries for symbols introduced after iOS 26.2, the pinned oracle, are listed and not declared.
- The traits that the target apps of `apps/` pass to initializers are the interface style, the content size category,
  the two size classes and the interface idiom, and they merge collections with `init(traitsFrom:)`. They also read
  the display scale and layout direction, and name the legibility weight's trait type.

## Creating a collection

- `init()` gives a collection whose traits are all unspecified [inits].
- Each single-trait initializer gives a collection that contains only that trait [inits]: interface idiom, horizontal
  and vertical size class, interface style, accessibility contrast, user interface level, legibility weight, force
  touch capability, display scale, display gamut, layout direction, content size category, and the newer traits.
  The page of `init(legibilityWeight:)` describes its result by the name of another trait; its abstract says the
  legibility weight.
- `init(traitsFrom:)` merges an array: for a trait more than one element specifies, the one at the highest index
  wins [merge]. Deprecated in iOS 17 for `init(mutations:)` and `modifyingTraits(_:)`.
- `init(mutations:)` hands the closure a `UIMutableTraits` to set several traits at once [MT].
  `modifyingTraits(_:)` returns a collection and takes the same kind of closure, `TraitMutations`.
- A collection is immutable. `UIMutableTraits` is the read-write view of the same traits [MT].

## Traits read back

The defaults the pages state [props]:

| Trait | Value in a collection that does not specify it |
|---|---|
| `horizontalSizeClass`, `verticalSizeClass` | `.unspecified` |
| `userInterfaceIdiom` | `.unspecified` |
| `displayScale` | `0.0` |
| `toolbarItemPresentationSize` | `.unspecified` (outside an `NSToolbar`) |
| `forceTouchCapability` | a missing value means `.unknown` |

- The page of `userInterfaceStyle` says its default follows the device's appearance setting [props]; see U2.
- `displayScale` 1.0 is a non-Retina display, 2.0 Retina and 3.0 Super Retina [props].

## Current collection

- `current` is a settable class property. UIKit sets it before it calls the drawing and layout methods of views, view
  controllers and presentation controllers; elsewhere the caller is responsible for it, and its contents are
  undefined [current].
- It is stored per thread; setting it off the main thread leaves the main thread's value alone [current].
- `performAsCurrent(_:)` makes the receiver current while the closure runs and then restores what was current. It may
  be called from any thread [perform]. The closure takes nothing and returns nothing.
- A dynamic color resolved to `cgColor` or components uses `current` [current]; `resolvedColor(with:)` uses the
  collection passed and does not depend on `current` [current][resolved].

## Comparing

- `containsTraits(in:)` is true when the receiver holds all the trait values of the argument, which is optional
  [contains]. Deprecated in iOS 17.
- `hasDifferentColorAppearance(comparedTo:)` is true when changing between the two collections would change color
  values; the style and the accessibility contrast are the examples [differs]. The argument is optional.
- `UITraitCollection` conforms to `Equatable` and `Hashable` through `NSObject`, and to `NSCopying`, `NSSecureCoding`
  and `Sendable` [TC].

## Use by colors and fonts

- `UIColor.resolvedColor(with:)` returns the version of the color for the collection passed, any collection [resolved].
- `UIFont.preferredFont(forTextStyle:compatibleWith:)` returns the system font for the style and the traits passed;
  the argument is optional and any collection is valid [font]. `UIFontDescriptor` and `UIFontMetrics` have the same
  kind of argument.

## Trait definitions

- `UITraitDefinition` has an associated type `Value`, the type of `defaultValue`; conforming needs only
  `defaultValue`. `name` and `identifier` have default implementations; a trait that dynamic colors depend on returns
  true from `affectsColorAppearance` [TD].
- A trait type is the key of a subscript, of `init(_:value:)` and of `replacing(_:value:)`; `UITrait` is
  `any UITraitDefinition.Type` [trait].

## Oracle answers

Each answer names the public probe under `conformance/probes/UIKit/UITraitCollection/` that shows it (iOS 26.2).

- U1, U2. A collection holds only the traits it was given. The others read unspecified: scale 0, category
  `.unspecified`, force touch `.unknown`, language nil, and `resolvesNaturalAlignmentWithBaseWritingDirection` true.
  `userInterfaceStyle` is `.unspecified`, not the device's `.light`. A negative or fractional scale is kept
  (`empty_collection_traits`, `empty_collection_newer_traits`, the `single_*` probes).
- U3. An unspecified value in a later element does not override (`merge_unspecified_after_value`). An empty array
  equals `init()`, and an array of one collection gives that collection itself (`merge_empty_and_single_element`).
  Of custom traits the result holds the first element's. A later element replaces or adds one only when its value is
  optional and not nil, against the documented rule (`custom_trait_merge_of_several_elements`,
  `custom_trait_mutations_merge_and_equality`).
- U4. `init(mutations:)` starts from unspecified values, inside `performAsCurrent` too
  (`mutations_values_before_set`). `modifyingTraits(_:)` starts from the receiver
  (`modifying_keeps_other_traits`), and a trait set back to unspecified is gone
  (`modifying_sets_back_to_unspecified`).
- U5. Collections of the same traits are equal with equal hashes, an unspecified value being no trait. The
  initializers that take one trait, and `init()`, give the same object again; a merge and a mutation closure give
  other objects (`equality_*`).
- U6. `containsTraits(in:)` is true for nil and for every trait the argument leaves unspecified
  (`contains_*`). It ignores custom traits (`custom_trait_mutations_merge_and_equality`).
- U7. Outside a callback `current` is the device: light, large, compact by regular, phone, scale 3, normal contrast,
  base level, regular weight, P3, left to right, active, force touch unavailable, headroom active, capture inactive,
  standard range. Each read is a new, equal object (`current_outside_callbacks`). A collection made current takes
  style, category, contrast, direction, gamut, idiom, level, scale and weight from the device where it lacks them,
  but no size class, active appearance or force touch (`current_set_reads_back`), and is stored per thread
  (`current_is_per_thread`).
- U8. Inside `performAsCurrent(_:)`, `current` is the receiver filled as above, not merged over the previous
  `current`; the previous one returns afterwards (`perform_*`).
- U9. `hasDifferentColorAppearance(comparedTo:)` is true for nil. It is true when style, contrast, level, gamut, idiom
  or list environment differ, unspecified counting as a value of its own, and false for size classes, category, scale,
  direction, legibility weight, active appearance, force touch, toolbar item size, scene capture, image dynamic range,
  typesetting language, natural alignment and headroom (`color_difference_*`). A custom trait counts when it affects
  color appearance (`custom_trait_color_appearance`).
- U10. `resolvedColor(with:)` hands the provider the collection passed, once (`resolved_color_without_style`).
  `cgColor` and components use `current` (`dynamic_color_components_follow_current`). The elevated level leaves light
  colors as they are and changes, in the dark, the backgrounds only; high contrast changes most system colors
  (`resolved_system_colors_contrast_and_level`, every system color in the eight combinations).
- U11. Nil traits and traits without a category give the device's `large`, whatever `current` holds
  (`preferred_font_without_category`, `preferred_font_unspecified_category`). With `legibilityWeight: .bold` the line
  metrics, the bold symbolic trait and the descriptor's weight stay those of the style: 0, 0.3 for headline, 0.4 for
  the extra large titles (`preferred_font_bold_legibility`, all thirteen styles). The documentation makes it a bolder
  face, which here is the bold face.
- U12. The raw values are those of `CoreGraphics/UIKitTypes.h` (`raw_values_of_*`). `init(rawValue:)` keeps any value
  and never gives nil (`raw_value_initializer_outside_*`). `UIImage.DynamicRange` has -1, 0, 1 and 2
  (`raw_values_of_newer_trait_enumerations`) and keeps other values too
  (`raw_value_initializer_outside_newer_cases`).
- U13. `copy()` gives the receiver, the description names the style `UserInterfaceStyle` with `Dark`
  (`description_and_copy`), and secure coding gives an equal collection (`secure_coding_round_trip`).
- U14. `changedTraits(from:)` lists the system traits in one order, that of `TraitField.all` but for headroom, which
  was not among them, and then custom traits in the order they were set, neither by name nor against identifier; nil
  stands for an empty collection (`changed_traits_names_and_order`). The two trait lists are in `system_trait_lists`.
  `imageConfiguration` carries the collection (`image_configuration_traits`).
- U15. `name` defaults to the type's name, `identifier` to the empty string and `affectsColorAppearance` to false
  (`custom_trait_requirement_defaults`). An unspecified custom trait reads its default value, and holding the default
  is the same as not holding the trait (`custom_trait_mutations_merge_and_equality`).

## Not probed

- Merging custom traits whose values are optionals other than `Int?`, or are objects or structures, and an optional
  trait that only a later element holds. Optionals follow `Int?`; the others are taken from the first element only.
- The order of custom traits in `changedTraits(from:)` when the order of first use and of identifiers differ (first
  use is taken here), and the place of the headroom trait (last of the system's).
- Which newer traits a collection made current takes from the device beyond those recorded: none.
- A view's `traitCollection` in this area's terms; here it is the device's traits with the view's style.
- A NaN display scale: kept as given, and the collection equals only itself.
- Custom values that are not `Equatable` equal only themselves; archiving custom traits traps.
- The description of traits other than the style.
- With bold legibility: the face's weight, whether the font equals the one without it (a headline or extra large
  title does here), and its variants made through descriptors.
- The descriptor traits of system fonts other than the upright ones of text styles: these trap.
- `UIImage.Configuration` beyond the traits `imageConfiguration` carries: locales, `applying(_:)`,
  `withTraitCollection(_:)`, `withLocale(_:)`, coding and equality. All but equality trap.

## Probes

The public probes are under `conformance/probes/UIKit/UITraitCollection/`; the compile behavior of the two members of
`UITraitCollection` and of `UIUserInterfaceStyle` that already had goldens is in
[TraitStyleInventory.md](TraitStyleInventory.md). The holdout repeats behaviors of the public set with other inputs.
The oracle's compiler refuses `init(traitsFromCollections:)` and `init(HDRHeadroomUsageLimit:)`, which the
documentation lists: they are obsoleted Swift spellings of `init(traitsFrom:)` and `init(hdrHeadroomUsageLimit:)`
(build diagnostics of `compile_UITraitCollection_alternate_spellings`, iOS 26.2 SDK). They have no `api-docs` entry
and are not to be declared; that probe references the current spellings.

Probes that set `current` restore the value they found. Values that depend on the device's settings are read under the
simulator's standing state.

The entries constrained to `_UICustomRawRepresentableTraitDefinition` cannot be referenced by documented API, so they
name `compile_undeclared_trait_members` as their compile probe.

`UIImage.DynamicRange` and `UIImage.Configuration` are transcribed whole under `UIKit/UIImage`, because the traits
`imageDynamicRange` and `imageConfiguration` name them; their compile probes are in this area. Font probes record the
bold symbolic trait and line metrics, not the system font's name, which differs by design
([UIFontTextStyles.md](UIFontTextStyles.md)).

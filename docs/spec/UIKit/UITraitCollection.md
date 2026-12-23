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

## Unspecified: confirm with a probe

- U1. For each single-trait initializer, what the other traits read: all unspecified, or some taken from the device or
  from `current`. Probe the collection of each initializer through every getter.
- U2. `userInterfaceStyle` of `UITraitCollection()` and of a collection made for another trait: `.unspecified`, or the
  device's `.light`. The same question for `preferredContentSizeCategory` (`.unspecified` or `.large`),
  `layoutDirection`, `accessibilityContrast`, `userInterfaceLevel`, `legibilityWeight`, `activeAppearance`,
  `displayGamut`, `forceTouchCapability` and the newer traits.
- U3. `init(traitsFrom:)`: whether an element holding a trait's unspecified value (for example
  `userInterfaceStyle: .unspecified` after `.dark`) overrides the earlier one; what an empty array gives.
- U4. `init(mutations:)`: whether the closure starts from unspecified values or from `current`'s; what reading a trait
  in the closure gives before it is set; `modifyingTraits(_:)` keeping the receiver's other traits, and whether
  setting a trait back to unspecified removes it.
- U5. Equality and `hash`: two collections from the same initializer and arguments; a merged collection against one
  made by mutations with the same traits; `init()` against `init(userInterfaceStyle: .unspecified)`; a collection
  against one with an extra trait.
- U6. `containsTraits(in:)`: nil; an empty argument; an argument whose trait is unspecified; a receiver without the
  trait; direction (a.contains(b) against b.contains(a)).
- U7. `current` outside any callback in a launched app, and in a test process: which traits it holds (the device's
  style, idiom, scale, size classes, content size category) or none. What a set `current` reads back, the same object
  or an equal one; a set partial collection (whether unspecified traits are filled in from the device).
- U8. `performAsCurrent(_:)`: inside, is `current` the receiver itself, or the receiver's traits merged over the
  previous `current` (receiver with only the style; read the idiom inside). Nesting, restoration after the closure,
  and a `current` set inside the closure.
- U9. `hasDifferentColorAppearance(comparedTo:)`: nil; light against dark; equal collections; unspecified style
  against `.light`; a change of size class, idiom, contrast, level, gamut, legibility weight or content size category
  alone.
- U10. `resolvedColor(with:)` for a collection that does not specify the style (`.light`, or the style of `current`),
  and what the dynamic provider receives (the collection passed, or a filled-in one). Whether the accessibility
  contrast and user interface level change the system colors.
- U11. `preferredFont(forTextStyle:compatibleWith:)`: nil and a collection without a category (the device's category,
  or `current`'s, or `.large`); `.unspecified`; a category given by a merged collection or by mutations; a collection
  with `legibilityWeight: .bold`.
- U12. The raw values of the cases of every enumeration here, and `init(rawValue:)` for a value that is none of them.
  No rule generates them; record each enumeration's cases whole. For `UIUserInterfaceStyle` see
  TraitStyleInventory.md.
- U13. The description of a collection, `copy()` identity, and secure-coding round trip.
- U14. `changedTraits(from:)` (nil, order of the result), the `systemTraitsAffecting...` arrays (which traits), and
  `imageConfiguration` of a collection.
- U15. The defaults of `UITraitDefinition`'s `name`, `identifier` and `affectsColorAppearance`; a subscript read of a
  custom trait that a collection does not specify.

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

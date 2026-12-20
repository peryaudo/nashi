<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/TraitStyleInventory

Spec memo for `UIUserInterfaceStyle` and for the two members of `UITraitCollection` that carry it. It is a
baseline item (PROMPT.md §7.6): `api-docs` entries, a compile probe for each, and nothing under `Sources/`.
`UIKit/SystemColorsOnTarget` uses the entries to resolve a colour for a light or a dark style.

## Sources

Read 2026-12-20, one page at a time and more than one second apart, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`.
`U` stands for `https://developer.apple.com/documentation/uikit`.

| Tag | Page |
|---|---|
| [TC] | U/uitraitcollection |
| [init] | U/uitraitcollection/init(userinterfacestyle:) |
| [style] | U/uitraitcollection/userinterfacestyle |
| [S] | U/uiuserinterfacestyle |
| [cases] | U/uiuserinterfacestyle/unspecified, /light, /dark |
| [rawInit] | U/uiuserinterfacestyle/init(rawvalue:) |
| [scheme] | U/uiuserinterfacestyle/init(_:) |
| [raw] | https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue-swift.property |

## Scope

- All entries have the area `UIKit/UITraitCollection`, which owns the types and is not listed in
  `conformance/TARGET_AREAS.txt`. The entries this item adds name probes under `UIKit/TraitStyleInventory/`.
- The type entry of `UITraitCollection` was there under `UIKit/UIColor`. It moves to the area above and keeps its
  probe, `UIKit/UIColor/compile_type_UITraitCollection`, which has a golden. Its `membersTranscribed` stays
  false: [TC] lists many more members, and only the two here are transcribed.
- `UIUserInterfaceStyle` is transcribed whole, so its `membersTranscribed` is true: the three cases, both
  initializers and the conformances that [S] lists, and `rawValue`, which has no page under the type and cites [raw].
- The conformances of `UITraitCollection` have no entry, since the type is not transcribed whole. [TC] lists
  `NSCopying`, `NSSecureCoding` and `Sendable` beside those every `NSObject` has.

## What the declarations say

- `UITraitCollection` is a class whose superclass is `NSObject`. Its declaration shows no `@MainActor` [TC].
- `init(userInterfaceStyle:)` is not failable and takes a `UIUserInterfaceStyle` [init]. `userInterfaceStyle`
  is read-only and not optional [style].
- `UIUserInterfaceStyle` is an enumeration with the cases `unspecified`, `light` and `dark` [S] [cases]. Its raw
  type is `Int`, and `init(rawValue:)` is failable [rawInit].
- `init(_:)` takes an optional SwiftUI `ColorScheme` and is not failable [scheme]. The page files it under
  UIKit, but its parameter type is SwiftUI's.
- Availability: iOS 12.0 for everything but `UITraitCollection` itself, iOS 8.0, and `init(_:)`, iOS 14.0. No
  page marks anything deprecated. A platform that a page names without a version is left out of `availability`,
  because null would say that the platform lacks the symbol: tvOS for `UITraitCollection` and visionOS for
  `init(_:)`.

## Documented behavior, for the areas that will test it

- B1. The initializer gives a collection that specifies the style and no other trait [init].
- B2. The style says whether the interface should look light or dark. Its default follows the appearance setting
  of the device [style].
- B3. `unspecified` is the choice for following the system's style [cases].

## Compile probes

One for each `compileProbe` name in the entries; the conformances of the enumeration share one. Each only
type-checks its reference and records that it compiled. Closures are never called.

- Type: the enumeration is named.
- Conformances: the type is passed to generic functions constrained to each listed protocol.
- Cases: given to a name annotated with the type.
- Properties: read in a closure with an annotated result, `rawValue` as `Int`.
- Initializers: called in a closure whose parameter and result are annotated; `init(rawValue:)` returns an
  optional. `init(_:)` takes a `ColorScheme?`, whose name needs `SwiftUI` imported beside `UIKit`.

## Oracle answers to unspecified compile behavior

- U1. All ten public compile probes in `UIKit/TraitStyleInventory/` record `compiled: true` in their oracle
  goldens. The pinned SDK accepts the references described above.
- U2. Both `compile_UITraitCollection_init_userInterfaceStyle` and `compile_UITraitCollection_userInterfaceStyle`
  record `compiled: true`. Their annotated closures in nonisolated functions compile on the oracle.

## Not probed

The oracle goldens record compilation only. Runtime behavior awaits the owning areas.

- B1 to B3. For B1: the style read back from a collection made with each of the three cases, and the other
  traits of that collection.
- What `userInterfaceStyle` is for a collection that does not specify it.
- The raw values of the three cases, and what `init(rawValue:)` gives for an integer that is none of them. No
  rule generates the raw values: whoever probes them records all three.
- What `init(_:)` gives for nil, `.light` and `.dark`: the whole domain is three inputs.

<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/AssetImages

The behavior this area covers is in [the memo](../../spec/SwiftUI/AssetImages.md). The following is not covered. None of
these names is declared on the target. The names are on https://developer.apple.com/documentation/swiftui/image
(read 2026-12-23).

## Members beside the goal

- `Image(_:variableValue:bundle:)` and `Image(_:)` for an `ImageResource`.
- Labeled and decorative forms: `Image(_:bundle:label:)`, `Image(_:variableValue:bundle:label:)`,
  `Image(decorative:bundle:)`, `Image(decorative:variableValue:bundle:)`.
- From a `CGImage` or drawing instructions: `Image(_:scale:orientation:label:)`, `Image(decorative:scale:orientation:)`,
  `Image(size:label:opaque:colorMode:renderer:)`, `Image.Orientation`.
- System symbols: `Image(systemName:)`, `Image(systemName:variableValue:)`, `symbolRenderingMode(_:)`,
  `symbolColorRenderingMode(_:)`, `symbolVariableValueMode(_:)`, `Image.Scale`.
- Rendering: `antialiased(_:)`, `allowedDynamicRange(_:)`, `Image.DynamicRange`, `widgetAccentedRenderingMode(_:)`.
- Conformances: `Transferable`, `JournalingSuggestionAsset`, `Copyable`, `Escapable`.

## Public probes that fail on the target

- `interpolation_downscale`, `interpolation_high_reductions`: `.high` on a reduced image traps
  (`Image.interpolation(_:) .high reducing`). The records give the filter at the factors 2, 20 to 7 and 10 only, not
  how its width follows the factor ([the memo](../../spec/SwiftUI/AssetImages.md), A17).

- `named_template_and_original`: `View.tint(_:)` above a `NavigationStack` and on a `NavigationLink` traps
  ([Shapes](Shapes.md)).

## Not covered inside the goal

- The accessibility label of an image made by name and its localization.
- Which scale of a set follows the environment's `displayScale`: `EnvironmentValues.displayScale` is not declared
  and has no api-docs entry.
- HEIC files, and the catalog contents `nashi build` diagnoses: symbol and vector sets, other idioms, gamuts and
  appearances ([Resources](../../spec/nashi/Resources.md)).
- `interpolation(.none)` with cap insets or tiling traps.
- A resampled image of more than 67,108,864 device pixels is filtered as an image view filters it; `.none` traps there.
- Finding an image set in a bundle other than the main one is not recorded on iOS: `nashi build` makes no second bundle
  with a catalog (a local package with resources is not supported).
- Feedback that does not come to rest, and degenerate input (empty images, zero, negative or non-finite ratios).

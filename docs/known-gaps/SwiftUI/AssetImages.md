<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/AssetImages

The behavior this area covers is in [the memo](../../spec/SwiftUI/AssetImages.md). The following is not covered. None of
these names is declared on the target. The names are on https://developer.apple.com/documentation/swiftui/image
(read 2026-12-23).

All public probes of the area pass, so none is named as left failing over single pixels of a reduced or enlarged
image.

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

## Not covered inside the goal

- The accessibility label of an image made by name and its localization.
- Which scale of a set follows the environment's `displayScale`: `EnvironmentValues.displayScale` is not declared
  and has no api-docs entry.
- HEIC files, and the catalog contents `nashi build` diagnoses: symbol and vector sets, other idioms, gamuts and
  appearances ([Resources](../../spec/nashi/Resources.md)).
- `.high` reducing by more than 10, or two axes by different factors, is not recorded: the target applies the rule of
  the memo's A17.
- A system symbol given as `Image(uiImage:)` that is a template traps without `renderingMode(.template)`, as does one
  made `alwaysTemplate` and then given `.original` or `nil`.
- An image made by name, or one with `renderingMode(_:)` or `interpolation(_:)`, as the image of a `tabItem(_:)`
  traps.
- A template image under a gradient foreground style traps as `View.foregroundStyle(_:)`.
- `interpolation(.none)` with cap insets or tiling traps.
- A resampled image of more than 67,108,864 device pixels is filtered as an image view filters it; `.none` traps there.
- Finding an image set in a bundle other than the main one is not recorded on iOS: `nashi build` makes no second bundle
  with a catalog (a local package with resources is not supported).
- Feedback that does not come to rest, and degenerate input (empty images, zero, negative or non-finite ratios).
- Review finding open, not verified against the oracle: `Sources/SwiftUI/AssetImages.swift`:133: `Image(uiImage:)` of an animated `UIImage`, resizable or otherwise drawn at a size other than its pixel size: what iOS shows is not verified against the oracle.

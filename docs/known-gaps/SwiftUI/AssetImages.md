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

## Not covered inside the goal

- The accessibility label of an image made by name and its localization.
- HEIC files, and the catalog contents `nashi build` diagnoses: symbol and vector sets, other idioms, gamuts and
  appearances ([Resources](../../spec/nashi/Resources.md)).
- Feedback that does not come to rest, and degenerate input (empty images, zero, negative or non-finite ratios).

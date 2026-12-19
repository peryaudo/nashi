<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIImageView

`api-docs/UIKit.json` holds every member and conformance that
https://developer.apple.com/documentation/uikit/uiimageview lists (read 2026-12-19), except `Copyable` and
`Escapable`. The memo is `docs/spec/UIKit/UIImageView.md`.

## Entries without specified behavior

Transcribed for the inventory. Their compile probes observe the declaration only.

- Symbol images: `preferredSymbolConfiguration`, the `addSymbolEffect` and `removeSymbolEffect` methods,
  `setSymbolImage(_:contentTransition:options:completion:)`, `removeAllSymbolEffects(options:animated:)`. The
  glyphs are Apple's assets and cannot be in the repository (PROMPT.md §2.1 item 8).
- High dynamic range: `imageDynamicRange`, `preferredImageDynamicRange`.
- `adjustsImageSizeForAccessibilityContentSizeCategory`, which matters for images with vector data.
- The conformances, beyond being there.

Types these declarations name that have no entry in any area yet: `UIImage.SymbolConfiguration`,
`UIImage.DynamicRange`, `UISymbolEffectCompletion`, `UIAccessibilityContentSizeCategoryImageAdjusting`, and the
types of the Symbols framework.

## Entries without a compile probe

- tvOS only: `adjustsImageWhenAncestorFocused`, `focusedFrameGuide`, `masksFocusEffectToContents`,
  `overlayContentView`.
- Not on iPhone: the conformance to `NSTouchBarProvider`.
- Introduced after the pinned iOS 26.2: the conformances to `CLBodyIdentifiable` and `CMBodyIdentifiable`.

## Not observed

- The course of an animation over time (which frame shows when). Only the properties and `isAnimating` are
  recorded.
- State restoration, accessibility traits and Interface Builder attributes, which the class page describes.

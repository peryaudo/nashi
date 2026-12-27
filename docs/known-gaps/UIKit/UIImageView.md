<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIImageView

`api-docs/UIKit.json` holds every member and conformance that
https://developer.apple.com/documentation/uikit/uiimageview lists (read 2026-12-19), except `Copyable` and
`Escapable`. The memo is `docs/spec/UIKit/UIImageView.md`.

## Target run

The area is on the target. On 2026-12-22 `make build` succeeded with zero errors and
warnings, and `make conform FILTER=UIKit/UIImageView` reported `144/160 PASS (12 FAIL, 4 TRAP)`.
The nonpassing probes follow, grouped by cause. Oracle answers are cited from the area memo.

### Zero-width caps drawn smaller than the source

- `cap_zero_center_outer_edge` and `cap_zero_center_reduced` trap in `CALayer.render(in:)`.
  Cause: no rule for placing the two cap intervals in a destination smaller than the source
  has been derived from their rows (memo Q48). In the outer-edge probe these are the
  stretched rows at 5×4; its tiled rows, at every size, are implemented and held by the unit
  test `testImageViewTiledZeroCapCenterAtOuterEdge`.

### Reductions to between one and two pixels

- `reduction_fractional_width_below_two` and `reduction_fractional_height_below_two` trap in
  `CALayer.render(in:)`. Cause: the rows of the first pixel at its first and last source
  pixels fit no variant of the reduction model that was tried (memo Q52).

### Not matched

- Animation frames are not drawn. The model layer keeps the still image (Q36), and no
  probe observes on-screen playback. `drawHierarchy` and the session screenshot trap when
  frames that differ from the layer would show.

### Symbol and range declarations

The following compile probes record successful compilation on the oracle. The declarations they
name are in `Symbols` and in `UIImageView+SymbolEffects.swift`, and the methods trap; this file
records no passing run of these probes on the target:

- `compile_UIImageView_addSymbolEffect_discrete`
- `compile_UIImageView_addSymbolEffect_discrete_indefinite`
- `compile_UIImageView_addSymbolEffect_indefinite`
- `compile_UIImageView_removeAllSymbolEffects`
- `compile_UIImageView_removeSymbolEffect_discrete`
- `compile_UIImageView_removeSymbolEffect_discrete_indefinite`
- `compile_UIImageView_removeSymbolEffect_indefinite`
- `compile_UIImageView_setSymbolImage`

The dynamic range properties are declared with unimplemented accessors using the existing
`UIImage.DynamicRange` type. The type is represented by a struct with no public initializer
until its member inventory is available. An empty Swift enum makes the setter unreachable
and fails the warning-free module build. Both `compile_UIImageView_imageDynamicRange` and
`compile_UIImageView_preferredImageDynamicRange` now pass. Range values and runtime behavior
remain deferred.

`mode_sizes` records 32×16 for all modes and after symbol configuration (Q8). The run of
2026-12-22 could not compile `UIImage.SymbolConfiguration(pointSize:)`, which
`UIKit/SymbolLookup` has since declared.

### Missing prerequisites in other areas

- `compile_conformances_UIImageView`: oracle compiles all inherited conformances (Q coverage).
  Target lacks `CALayerDelegate`,
  `UIActivityItemsConfigurationProviding`, `UIAppearance`, `UIAppearanceContainer`,
  `UICoordinateSpace`, `UIDynamicItem`, `UIFocusEnvironment`, `UIFocusItem`,
  `UIFocusItemContainer`, `UILargeContentViewerItem`, `UIPasteConfigurationSupporting`,
  `UIPopoverPresentationControllerSourceItem`, `UIResponderStandardEditActions`,
  `UITraitChangeObservable`, `UITraitEnvironment`, `UIUserActivityRestoring`, and
  `UIAccessibilityContentSizeCategoryImageAdjusting`.
- `constraints_resize`: oracle frame stays (0,0,32,16) with two pinned edges (Q9);
  target lacks `NSLayoutConstraint` and the leading and top anchors.

### Layout priority prerequisite

- `defaults`: Q2 records the empty view and layer defaults, including priorities. The
  corrected recorder compiles its image type checks but the target lacks the layout priority
  type and `contentHuggingPriority(for:)` and `contentCompressionResistancePriority(for:)`.

## Entries without specified behavior

Transcribed for the inventory. Their compile probes observe the declaration only.

- Symbol effects: the `addSymbolEffect` and `removeSymbolEffect` methods,
  `setSymbolImage(_:contentTransition:options:completion:)`, `removeAllSymbolEffects(options:animated:)`.
  `preferredSymbolConfiguration` is specified by `docs/spec/UIKit/SymbolLookup.md`.
- High dynamic range: `imageDynamicRange`, `preferredImageDynamicRange`.
- `adjustsImageSizeForAccessibilityContentSizeCategory`, which matters for images with vector data.
- The conformances, beyond being there.

Types these declarations name that have no entry in any area yet:
`UIAccessibilityContentSizeCategoryImageAdjusting`. The types of the Symbols module are under
`Symbols/SymbolEffects`.

## Entries without a compile probe

- tvOS only: `adjustsImageWhenAncestorFocused`, `focusedFrameGuide`, `masksFocusEffectToContents`,
  `overlayContentView`.
- Not on iPhone: the conformance to `NSTouchBarProvider`.
- Introduced after the pinned iOS 26.2: the conformances to `CLBodyIdentifiable` and `CMBodyIdentifiable`.

## Not observed

- On-screen playback of an animated UIImage, including whether it begins automatically and
  which frame shows when. The public probes record the image and view properties,
  `isAnimating` and, for identical frames, model layer contents. These observations leave
  on-screen playback undecided.
- State restoration, accessibility traits and Interface Builder attributes, which the class page describes.

## Behavior without an observation

- Reduction filter: coefficient rounding and phase boundaries are inferred from the Q13
  impulse, periodic and mixed scaling goldens. No golden separates further candidates.
  A reduction to between one and two destination pixels traps (Q52).
- Caps: stretched zero centers drawn smaller than the source, a tiled outer-edge center
  reduced by the device transform or beside an axis with other caps, overlapping, negative or fractional source-pixel caps, and caps on an oriented
  image trap.
- Tile mode with a center of nonzero width, other than the uncapped axis beside a zero
  center at an outer edge, is drawn by stretching it. The flat cells of
  Q17 cannot tell the two apart; Q48 shows that the oracle repeats pixels in tile mode.
- The cases under "Not probed" in the memo.

## Appearance

- Review finding open, not verified against the oracle: `Sources/UIKit/UIImageView.swift`:32: An image view shows the
  variant of its own style even for an image looked up with explicit traits of the other style. Unobserved: which pixels
  show in a light view for `UIImage(named:in:compatibleWith:)` with dark traits, and what `image.cgImage` and `size`
  give after `overrideUserInterfaceStyle` changes. No probe host has an asset catalog, so this needs a recording of a
  test app.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImageView.swift`:85: SwiftUI Image(uiImage:) of an image with its own dynamic tint (withTintColor(_:)) under .environment(\.colorScheme, .dark) on a light device: the tint resolves for the device's style, not the content's.
- `UISymbolEffectCompletionContext`, its three properties and two conformances have no compile probe on
  the oracle: the probe `api-docs/UIKit.json` names for them does not exist, so their isolation,
  conformances and property types are not verified. The symbol effect compile probes verify only the
  name `UISymbolEffectCompletion` as the parameter type. A compile probe that reads the three properties
  would settle it.

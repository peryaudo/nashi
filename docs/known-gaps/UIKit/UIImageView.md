<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIImageView

`api-docs/UIKit.json` holds every member and conformance that
https://developer.apple.com/documentation/uikit/uiimageview lists (read 2026-12-19), except `Copyable` and
`Escapable`. The memo is `docs/spec/UIKit/UIImageView.md`.

## Target run

The area is on the target. On 2026-12-22 `make build` succeeded with zero errors and
warnings, and `make conform FILTER=UIKit/UIImageView` reported `116/135 PASS (19 FAIL)`.
The nonpassing probes follow, grouped by cause. Oracle answers are cited from the area memo.

### Probes that import CoreFoundation

The target has no CoreFoundation module. These probes import it unconditionally, to test
`layer.contents` with `CFGetTypeID`; the passing layer recorders guard the import with
`#if canImport(Darwin)` and use `as? CGImage` elsewhere.

- `animated_image_in_window`
- `animation_model_pixels`
- `cap_template`
- `shown_window_template`
- `tint_samples_alwaysOriginal`
- `tint_samples_alwaysTemplate`
- `tint_samples_automatic`

The behavior they record is implemented (memo, "Tinting on the target" and "Animation on
the target"); the unit test `testImageViewTintsTemplatesAndTracksAnimationState` holds the
tint values and the animation state.

### Not matched

- Animation frames are not drawn. The model layer keeps the still image (Q36), and no
  probe observes on-screen playback. `drawHierarchy` and the session screenshot trap when
  frames that differ from the layer would show.

### Symbol and range declarations

The following compile probes record successful compilation on the oracle; the target lacks
Symbols:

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

`mode_sizes` records 32×16 for all modes and after symbol configuration (Q8). The target
cannot compile `UIImage.SymbolConfiguration(pointSize:)`: `api-docs/UIKit.json` lists the
class and none of its initializers.

### Missing prerequisites in other areas

- `compile_conformances_UIImageView`: oracle compiles all inherited conformances (Q coverage).
  Target lacks `CALayerDelegate`, `UIAccessibilityIdentification`,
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

- On-screen playback of an animated UIImage, including whether it begins automatically and
  which frame shows when. The public probes record the image and view properties,
  `isAnimating` and, for identical frames, model layer contents. These observations leave
  on-screen playback undecided.
- State restoration, accessibility traits and Interface Builder attributes, which the class page describes.

## Behavior without an observation

- Reduction filter: coefficient rounding and phase boundaries are inferred from the Q13
  impulse, periodic and mixed scaling goldens. No golden separates further candidates.
- Interpolated reduction of an axis to less than two destination pixels traps: the
  inferred model aligns the first and last pixel centers, which needs two, and no golden
  records such a reduction.
- Caps: a zero-width center at an outer source edge, reduction of a zero-center image,
  overlapping, negative or fractional source-pixel caps, and caps on an oriented image
  trap. No golden records their pixels.
- The cases under "Not probed" in the memo for tint and animation.

<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIImageView

`api-docs/UIKit.json` holds every member and conformance that
https://developer.apple.com/documentation/uikit/uiimageview lists (read 2026-12-19), except `Copyable` and
`Escapable`. The memo is `docs/spec/UIKit/UIImageView.md`.

## Target run

The area is on the target. On 2026-12-20 `make build` succeeded with zero errors and
warnings. With the refreshed probes and goldens, `make conform FILTER=UIKit/UIImageView`
exited 2 and reported `100/135 PASS (19 FAIL, 16 TRAP)`.
The following nonpassing probes are grouped
by the actual target result, with oracle answers cited from the area memo.

### Deferred animation

`UIImage.animatedImage(with:duration:)` traps on the target:

- `animated_distinct_frame_values`
- `animated_image_values`

The oracle preserves the animated image identity and reports a still view's values, with
32×16 sizing (Q37). The distinct-frame probe also records both frame identities and durations
1 and 0.066667.

The animation lifecycle APIs `UIImageView.startAnimating()`, `stopAnimating()` and
`isAnimating` trap as unimplemented:

- `animation_change_array`
- `animation_change_duration`
- `animation_change_highlight`
- `animation_change_image`
- `animation_change_repeat`
- `animation_size_selection`
- `animation_sizes`
- `animation_start_stop`
- `highlighted_animation`
- `shown_window_animation`
- `window_animation_array_states`

The oracle reports true after starting with a selected array, including an empty one, and
false after stopping. Changing array, duration, repeat or highlight stops animation; changing
the still image does not. The first applicable array image determines sizing (Q8, Q34–Q35).
The target implements property storage and sizing, but has no animation playback.

`animated_image_in_window` and `animation_model_pixels` fail to compile because their layer
recorders import the absent CoreFoundation module. Oracle Q36–Q37 records the model image
and contents identity before, during and after animation, and animated UIImage view values.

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
cannot compile `UIImage.SymbolConfiguration(pointSize:)`.

### Tint and hierarchy rendering

- `cap_template`, `shown_window_template`, `tint_samples_alwaysTemplate`,
  `tint_samples_alwaysOriginal`, `tint_samples_automatic`: target compilation fails at
  `import CoreFoundation`. The oracle records original CGImage identity and center for
  cap images, tint multiplied by template alpha, and unchanged automatic/original colors
  (Q24–Q29).
- `highlight_template`: oracle uses blue tint on highlighted T (Q29); target traps in
  `CALayer.render(in:)` for template contents.
- `tinted_copy`: oracle records red original and blue template pixels with preserved
  alpha (Q28); target traps in `UIImage.withTintColor(_:renderingMode:)`.
- `hierarchy_tint_highlight`: oracle records unchanged highlighted A and tinted template
  pixels (Q21, Q26); target traps in `UIGraphicsImageRenderer.init(size:format:)`.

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

The corrected `fractional_filtering` probe passed before the review fixes. The earlier clear
pixels came from an image view whose convenience initializer did not publish the image to
its layer. The recorder sets the view frame before rendering on both platforms. The initializer
now explicitly updates layer contents, independent of property observers.

The corrected ordinary layer recorders now compile and pass, including image assignment,
content modes, cap insets, all eight orientations and highlight transitions. All thirteen
mode sample probes, the five scaled mode sample probes, fractional magnification, overflow,
ordinary highlight and sizing probes passed, as did `highlight_replacement`. Both
reduction impulse probes, the three signed impulse probes, `reduction_filtering`,
and `reduction_mixed_alpha` also passed.
Non-finite animation-duration value probes also passed.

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

## Open for UIKit/UIImageViewRemainder

- Exact coefficient rounding and phase boundaries of the bitmap reduction filter beyond the
  signed impulse and mixed scaling observations in Q13.
- Interpolated reductions to less than two destination pixels, which the target rejects.
- Zero-width cap centers at outer source edges, reduction of zero-center bands, fractional or
  overlapping source caps, and oriented cap placement. The current implementation's supported
  cap geometry and natural-scale roundoff handling are described in the target cap boundary
  section of the spec memo.
- The animation and tint layer recorders that import CoreFoundation can use the conditional
  CGImage cast already used by the ordinary layer recorders when their coverage is revisited.

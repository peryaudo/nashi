<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIImageView

`api-docs/UIKit.json` holds every member and conformance that
https://developer.apple.com/documentation/uikit/uiimageview lists (read 2026-12-19), except `Copyable` and
`Escapable`. The memo is `docs/spec/UIKit/UIImageView.md`.

## Target run

The area is on the target. On 2026-12-20 `make build` succeeded with zero errors and
warnings. With the refreshed probes and goldens, `make conform FILTER=UIKit/UIImageView`
exited 2 and reported `67/128 PASS (45 FAIL, 16 TRAP)`.
The following nonpassing probes are grouped
by the actual target result, with oracle answers cited from the area memo.

### Deferred animation

`UIImage.animatedImage(with:duration:)` traps on the target:

- `animated_distinct_frame_values`
- `animated_image_values`

The oracle preserves the animated image identity and reports a still view's values, with
32×16 sizing (Q37). The distinct-frame probe also records both frame identities and durations
1 and 0.066667.

`UIImageView.startAnimating()` traps when an animation array is selected:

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
Symbols, or in the dynamic range case lacks the view properties:

- `compile_UIImageView_addSymbolEffect_discrete`
- `compile_UIImageView_addSymbolEffect_discrete_indefinite`
- `compile_UIImageView_addSymbolEffect_indefinite`
- `compile_UIImageView_removeAllSymbolEffects`
- `compile_UIImageView_removeSymbolEffect_discrete`
- `compile_UIImageView_removeSymbolEffect_discrete_indefinite`
- `compile_UIImageView_removeSymbolEffect_indefinite`
- `compile_UIImageView_setSymbolImage`
- `compile_UIImageView_imageDynamicRange`
- `compile_UIImageView_preferredImageDynamicRange`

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

### Layer recorder setup

The following probes failed at `import CoreFoundation` in the last target run. The
recorder's `os(Linux)` guard selected the simulator branch on the target. The revised
recorder tests `canImport(Darwin)` and uses the checked `CGImage` cast when Darwin is
unavailable. The ordinary bitmap probes in both sets now use this guard. The revised
probes await the oracle and target judge.

- `defaults`: Q2 records the empty view and layer defaults, including priorities which
  also await UIKit's layout priority declarations.
- `layer_contents`, `window_layer_replacement`: Q10 records original CGImage identity,
  scale, center and opacity on image assignment, and nil contents on clearing.
- `contents_scale`, `contents_scale_reversed`, `shown_window_layer`: Q11 records image
  scale after assignment and view scale after setting that property.
- `content_modes_layer`, `window_modes_0_3`, `window_modes_4_8`, `window_modes_9_12`:
  Q12 records all mode gravities and redraw behavior.
- `contents_identity_changes`: Q16 records unchanged CGImage identity across mode and size changes.
- `cap_samples_center`, `cap_samples_scaleAspectFit`, `cap_samples_scaleToFill`: Q17
  records center metadata and sampled nine-part colors.
- `orientation_down`, `orientation_downMirrored`, `orientation_left`,
  `orientation_leftMirrored`, `orientation_right`, `orientation_rightMirrored`,
  `orientation_up`, `orientation_upMirrored`: Q18 records CGImage identity and the
  corresponding corner colors.
- `highlight_switch`, `window_highlight_layer`: Q20 records immediate A,H,A contents and
  corresponding samples.

### Fractional filtering probe setup

- `fractional_filtering`: oracle Q13 records the same smoothed edge for both interpolation
  flags, with gray bytes 31 and 192 at the two intermediate points. The target records
  nine clear pixels for both flags. The probe constructs an 8×8 image view and never sets
  its frame to the 19×19 destination; the sampled y coordinate 9 is outside the view's
  initial bounds. The revised probe sets the frame explicitly to exercise the intended
  scaled rendering on both platforms; a fresh oracle and target run are pending.

All thirteen mode sample probes, the five scaled mode sample probes, overflow, ordinary
highlight and sizing probes passed, as did the new `highlight_replacement` probe.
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

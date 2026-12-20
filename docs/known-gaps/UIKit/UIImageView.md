<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIImageView

`api-docs/UIKit.json` holds every member and conformance that
https://developer.apple.com/documentation/uikit/uiimageview lists (read 2026-12-19), except `Copyable` and
`Escapable`. The memo is `docs/spec/UIKit/UIImageView.md`.

## Linux baseline

2026-12-19: `make conform FILTER=UIKit/UIImageView` exited 2 and reported
`UIKit/UIImageView: public 0/126 PASS (126 FAIL)` and
`conform: 0/126 PASS (126 FAIL); not everything passes`.
The compiler diagnostic is `no such module 'UIKit'`. There were no TRAP or NO_GOLDEN results.
The later area item owes all 126 public probes when UIKit and its image, view, layer and
rendering prerequisites are available. Each probe below has result FAIL.

- `alignment_samples`
- `alpha_compositing_false`
- `alpha_compositing_true`
- `animated_distinct_frame_values`
- `animated_image_in_window`
- `animated_image_values`
- `animation_change_array`
- `animation_change_duration`
- `animation_change_highlight`
- `animation_change_image`
- `animation_change_repeat`
- `animation_duration_values`
- `animation_model_pixels`
- `animation_size_selection`
- `animation_sizes`
- `animation_start_stop`
- `aspect_fill_square_overflow`
- `assigned_identity`
- `cap_samples_center`
- `cap_samples_scaleAspectFit`
- `cap_samples_scaleToFill`
- `cap_template`
- `compile_UIImageView_addSymbolEffect_discrete`
- `compile_UIImageView_addSymbolEffect_discrete_indefinite`
- `compile_UIImageView_addSymbolEffect_indefinite`
- `compile_UIImageView_adjustsImageSizeForAccessibilityContentSizeCategory`
- `compile_UIImageView_animationDuration`
- `compile_UIImageView_animationImages`
- `compile_UIImageView_animationRepeatCount`
- `compile_UIImageView_highlightedAnimationImages`
- `compile_UIImageView_highlightedImage`
- `compile_UIImageView_image`
- `compile_UIImageView_imageDynamicRange`
- `compile_UIImageView_init_image`
- `compile_UIImageView_init_image_highlightedImage`
- `compile_UIImageView_isAnimating`
- `compile_UIImageView_isHighlighted`
- `compile_UIImageView_isUserInteractionEnabled`
- `compile_UIImageView_preferredImageDynamicRange`
- `compile_UIImageView_preferredSymbolConfiguration`
- `compile_UIImageView_removeAllSymbolEffects`
- `compile_UIImageView_removeSymbolEffect_discrete`
- `compile_UIImageView_removeSymbolEffect_discrete_indefinite`
- `compile_UIImageView_removeSymbolEffect_indefinite`
- `compile_UIImageView_setSymbolImage`
- `compile_UIImageView_startAnimating`
- `compile_UIImageView_stopAnimating`
- `compile_UIImageView_tintColor`
- `compile_conformances_UIImageView`
- `compile_type_UIImageView`
- `constraints_resize`
- `content_modes_layer`
- `contents_identity_changes`
- `contents_scale`
- `contents_scale_reversed`
- `defaults`
- `draw_override`
- `duration_infinity`
- `duration_nan`
- `duration_negative_infinity`
- `fitting_proposals`
- `hierarchy_tint_highlight`
- `highlight_fallback`
- `highlight_order`
- `highlight_switch`
- `highlight_template`
- `highlighted_animation`
- `highlighted_sizes`
- `initializer_images`
- `intrinsic_sizes`
- `layer_contents`
- `manual_gravity`
- `mode_samples_0`
- `mode_samples_1`
- `mode_samples_10`
- `mode_samples_11`
- `mode_samples_12`
- `mode_samples_2`
- `mode_samples_3`
- `mode_samples_4`
- `mode_samples_5`
- `mode_samples_6`
- `mode_samples_7`
- `mode_samples_8`
- `mode_samples_9`
- `mode_sizes`
- `opaque_state`
- `orientation_down`
- `orientation_downMirrored`
- `orientation_left`
- `orientation_leftMirrored`
- `orientation_right`
- `orientation_rightMirrored`
- `orientation_up`
- `orientation_upMirrored`
- `overflow_clipping`
- `repeat_values`
- `resize_to_fit`
- `scaled_mode_samples_1`
- `scaled_mode_samples_12`
- `scaled_mode_samples_2`
- `scaled_mode_samples_4`
- `scaled_mode_samples_9`
- `shown_window_animation`
- `shown_window_layer`
- `shown_window_template`
- `snapshot_child`
- `snapshot_empty`
- `snapshot_highlight`
- `snapshot_ordinary`
- `snapshot_rounded`
- `snapshot_tinted`
- `tint_inheritance`
- `tint_samples_alwaysOriginal`
- `tint_samples_alwaysTemplate`
- `tint_samples_automatic`
- `tinted_copy`
- `user_interaction_values`
- `values_animationImages`
- `values_highlightedAnimationImages`
- `window_animation_array_states`
- `window_highlight_layer`
- `window_layer_replacement`
- `window_modes_0_3`
- `window_modes_4_8`
- `window_modes_9_12`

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

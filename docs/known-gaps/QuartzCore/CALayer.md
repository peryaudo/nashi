<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: QuartzCore/CALayer

`api-docs/QuartzCore.json` holds every member that the page of `CALayer`
(https://developer.apple.com/documentation/quartzcore/calayer) lists, with its nested types `DynamicRange` and
`ToneMapMode`, so `membersTranscribed` is true. The memo `docs/spec/QuartzCore/CALayer.md` is about the layer as
a model and was written before that. Where its "Scope" counts the entries or gives the flag as false,
`api-docs` is right. The results of the area's earlier probes are under `QuartzCore/CALayer` in `docs/known-gaps.md`.

## Linux baseline result

On 2026-12-19, `make conform FILTER=QuartzCore/CALayer` reported
`QuartzCore/CALayer: public 0/341 PASS (341 FAIL)`, with zero TRAP.
The target build cannot import QuartzCore for this area. All 249 earlier
probes still fail as recorded in `docs/known-gaps.md`, awaiting
`fix QuartzCore/CALayerOnTarget`. The 92 added compile probes also fail
and remain unskipped. All names below are relative to `QuartzCore/CALayer`.

Model members await `fix QuartzCore/CALayerOnTarget`:

- `compile_CALayer_init_layer`
- `compile_CALayer_model`
- `compile_CALayer_mask`
- `compile_CALayer_isDoubleSided`
- `compile_CALayer_maskedCorners`
- `compile_CALayer_isOpaque`
- `compile_CALayer_isGeometryFlipped`
- `compile_CALayer_hitTest`
- `compile_CALayer_contains`
- `compile_CALayer_visibleRect`
- `compile_CALayer_cornerCurve`
- `compile_CALayer_cornerCurveExpansionFactor`

The rendering declaration is present and traps pending `fix QuartzCore/LayerRender`.
On 2026-12-19, the focused target check
`make conform FILTER=QuartzCore/CALayer/compile_CALayer_render_in` reported
0/1 PASS (1 FAIL), with `no such module 'CoreGraphics'` at the probe's import.
The compile probe awaits the area's target build setup in
`fix QuartzCore/CALayerOnTarget`:

- `compile_CALayer_render_in`

The remaining compile probes await their respective declarations on the target:

- `compile_CALayer_conforms_CAMediaTiming`
- `compile_CALayer_conforms_NSCoding`
- `compile_CALayer_conforms_NSSecureCoding`
- `compile_CALayer_init_remoteClientId`
- `compile_CALayer_presentation`
- `compile_CALayer_delegate`
- `compile_CALayer_contents`
- `compile_CALayer_contentsRect`
- `compile_CALayer_contentsCenter`
- `compile_CALayer_display`
- `compile_CALayer_draw_in`
- `compile_CALayer_contentsGravity`
- `compile_CALayer_shadowOpacity`
- `compile_CALayer_shadowRadius`
- `compile_CALayer_shadowOffset`
- `compile_CALayer_shadowColor`
- `compile_CALayer_shadowPath`
- `compile_CALayer_style`
- `compile_CALayer_allowsEdgeAntialiasing`
- `compile_CALayer_allowsGroupOpacity`
- `compile_CALayer_filters`
- `compile_CALayer_compositingFilter`
- `compile_CALayer_backgroundFilters`
- `compile_CALayer_minificationFilter`
- `compile_CALayer_minificationFilterBias`
- `compile_CALayer_magnificationFilter`
- `compile_CALayer_edgeAntialiasingMask`
- `compile_CALayer_contentsAreFlipped`
- `compile_CALayer_drawsAsynchronously`
- `compile_CALayer_shouldRasterize`
- `compile_CALayer_rasterizationScale`
- `compile_CALayer_contentsFormat`
- `compile_CALayer_contentsScale`
- `compile_CALayer_setNeedsDisplay`
- `compile_CALayer_setNeedsDisplay_rect`
- `compile_CALayer_needsDisplayOnBoundsChange`
- `compile_CALayer_displayIfNeeded`
- `compile_CALayer_needsDisplay`
- `compile_CALayer_needsDisplay_forKey`
- `compile_CALayer_add_forKey`
- `compile_CALayer_animation_forKey`
- `compile_CALayer_removeAllAnimations`
- `compile_CALayer_removeAnimation_forKey`
- `compile_CALayer_animationKeys`
- `compile_CALayer_setNeedsLayout`
- `compile_CALayer_layoutSublayers`
- `compile_CALayer_layoutIfNeeded`
- `compile_CALayer_needsLayout`
- `compile_CALayer_preferredFrameSize`
- `compile_CALayer_action_forKey`
- `compile_CALayer_actions`
- `compile_CALayer_defaultAction_forKey`
- `compile_CALayer_convertTime_from`
- `compile_CALayer_convertTime_to`
- `compile_CALayer_scroll`
- `compile_CALayer_scrollRectToVisible`
- `compile_CALayer_name`
- `compile_CALayer_shouldArchiveValue_forKey`
- `compile_CALayer_defaultValue_forKey`
- `compile_CALayer_preferredDynamicRange`
- `compile_CALayer_contentsHeadroom`
- `compile_CALayer_wantsExtendedDynamicRangeContent`
- `compile_CALayer_init_coder`
- `compile_CALayer_toneMapMode`
- `compile_type_CALayer_DynamicRange`
- `compile_conformances_CALayer_DynamicRange`
- `compile_CALayer_DynamicRange_init_rawValue`
- `compile_CALayer_DynamicRange_rawValue`
- `compile_CALayer_DynamicRange_automatic`
- `compile_CALayer_DynamicRange_standard`
- `compile_CALayer_DynamicRange_constrainedHigh`
- `compile_CALayer_DynamicRange_high`
- `compile_type_CALayer_ToneMapMode`
- `compile_conformances_CALayer_ToneMapMode`
- `compile_CALayer_ToneMapMode_init_rawValue`
- `compile_CALayer_ToneMapMode_rawValue`
- `compile_CALayer_ToneMapMode_automatic`
- `compile_CALayer_ToneMapMode_never`
- `compile_CALayer_ToneMapMode_ifSupported`

## Entries without specified behavior

Transcribed on 2026-12-19 for the inventory. The memo says nothing of what they do, and their compile probes
observe the declaration only.

- Copies and archiving: `init(layer:)`, `init(coder:)`, `init(remoteClientId:)`, `presentation()`, `model()`,
  `shouldArchiveValue(forKey:)`, `defaultValue(forKey:)`, the conformances to `NSCoding` and `NSSecureCoding`.
- Animations, actions and time: `add(_:forKey:)`, `animation(forKey:)`, `animationKeys()`, the two methods that
  remove animations, `action(forKey:)`, `actions`, `defaultAction(forKey:)`, `convertTime(_:from:)`,
  `convertTime(_:to:)`, the conformance to `CAMediaTiming`.
- Contents, display and layout: `delegate`, `contents` and the properties named after it, the display and layout
  methods, `needsDisplayOnBoundsChange`, `drawsAsynchronously`, `draw(in:)`, `render(in:)`, `preferredFrameSize()`.
- Appearance: `mask`, `maskedCorners`, `cornerCurve`, `cornerCurveExpansionFactor(_:)`, `isDoubleSided`,
  `isGeometryFlipped`, `contentsAreFlipped()`, `isOpaque`, the shadow properties, the filters, rasterization, edge
  antialiasing, `allowsGroupOpacity`, `style`, dynamic range and tone mapping.
- Others: `hitTest(_:)`, `contains(_:)`, `visibleRect`, `scroll(_:)`, `scrollRectToVisible(_:)`, `name`.
- The key-value coding extensions of Core Animation
  (https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreAnimation_guide/Key-ValueCodingExtensions/Key-ValueCodingExtensions.html)
  are not members and have no entry.

## Entries not on iOS

Their pages name no iOS, so `availability.iOS` is null and they have no compile probe.

- macOS and Mac Catalyst: `layoutManager`, `autoresizingMask`, `constraints`, `addConstraint(_:)`,
  `resize(withOldSuperlayerSize:)`, `resizeSublayers(withOldSize:)`.
- visionOS: `wantsDynamicContentScaling`.

## Unspecified: confirm with a probe

- The pages of `init(remoteClientId:)`, `visibleRect`, `scroll(_:)` and `scrollRectToVisible(_:)` name iOS without
  a version, so their `availability` leaves the version out. Whether each is there when built for iOS is
  answered by its compile probe: it builds, or the compiler refuses the name.
- The page of `CALayer.ToneMapMode` lists only `init(rawValue:)`. Its values `automatic`, `never` and
  `ifSupported` have pages of their own, for example
  https://developer.apple.com/documentation/quartzcore/calayer/tonemapmode-swift.struct/automatic. Their
  compile probes tell whether each is a member of the type.

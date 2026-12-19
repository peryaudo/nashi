<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: QuartzCore/CALayer

`api-docs/QuartzCore.json` holds every member that the page of `CALayer`
(https://developer.apple.com/documentation/quartzcore/calayer) lists, with its nested types `DynamicRange` and
`ToneMapMode`, so `membersTranscribed` is true. The memo `docs/spec/QuartzCore/CALayer.md` is about the layer as
a model. The results of the area's earlier baseline probes are under `QuartzCore/CALayer` in `docs/known-gaps.md`.

## Target result

`make conform FILTER=QuartzCore/CALayer` reported public 318/341 PASS (23 FAIL).
All probes below remain unskipped.

## Pending target declarations and transaction behavior

These probes await QuartzCore types that have no target declaration in this area:

- `compile_CALayer_conforms_CAMediaTiming` — CAMediaTiming.
- `compile_CALayer_delegate` — CALayerDelegate.
- `compile_CALayer_contentsGravity` — CALayerContentsGravity.
- `compile_CALayer_maskedCorners` — CACornerMask.
- `compile_CALayer_minificationFilter`, `compile_CALayer_magnificationFilter` — CALayerContentsFilter.
- `compile_CALayer_edgeAntialiasingMask` — CAEdgeAntialiasingMask.
- `compile_CALayer_contentsFormat` — CALayerContentsFormat.
- `compile_CALayer_add_forKey`, `compile_CALayer_animation_forKey` — CAAnimation.
- `compile_CALayer_action_forKey`, `compile_CALayer_actions`, `compile_CALayer_defaultAction_forKey` — CAAction.
- `compile_CALayer_cornerCurve`, `compile_CALayer_cornerCurveExpansionFactor` — CALayerCornerCurve.
- `sublayers_lifetime_flushed`, `sublayers_lifetime_repeated_commits`,
  `superlayer_lifetime_flushed` — CATransaction.

The model tree holds children strongly and parents weakly. The unflushed
`superlayer_lifetime` probe observes additional temporary parent retention,
and `sublayers_lifetime` observes temporary child retention after removal.
Both await transaction lifetime behavior, including release at flush or commit.

- `class_names` — the Objective-C name matches, but Swift reflects `QuartzCore.CALayer`
  on the target and `CALayer` on the oracle.
- `compile_CALayer_convertTime_from`, `compile_CALayer_convertTime_to` — import
  CoreFoundation, which the target lacks. The time argument and result can use
  Double in a compile probe instead.

The rendering declaration is present and traps pending `fix QuartzCore/LayerRender`.
Before the CALayer target build setup, on 2026-12-19, the focused check
`make conform FILTER=QuartzCore/CALayer/compile_CALayer_render_in` reported
0/1 PASS (1 FAIL), with `no such module 'CoreGraphics'` at the probe's import.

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

## Compile probe observations

- The pages of `init(remoteClientId:)`, `visibleRect`, `scroll(_:)` and `scrollRectToVisible(_:)` name iOS without
  a version, so their `availability` leaves the version out. Whether each is there when built for iOS is
  confirmed by `compile_CALayer_init_remoteClientId`, `compile_CALayer_visibleRect`,
  `compile_CALayer_scroll` and `compile_CALayer_scrollRectToVisible`, each recording compiled=true.
- The page of `CALayer.ToneMapMode` lists only `init(rawValue:)`. Its values `automatic`, `never` and
  `ifSupported` have pages of their own, for example
  https://developer.apple.com/documentation/quartzcore/calayer/tonemapmode-swift.struct/automatic. Their
  compile probes `compile_CALayer_ToneMapMode_automatic`, `compile_CALayer_ToneMapMode_never` and
  `compile_CALayer_ToneMapMode_ifSupported` record compiled=true.

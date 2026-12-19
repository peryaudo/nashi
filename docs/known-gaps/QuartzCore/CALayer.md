<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: QuartzCore/CALayer

`api-docs/QuartzCore.json` holds every member that the page of `CALayer`
(https://developer.apple.com/documentation/quartzcore/calayer) lists, with its nested types `DynamicRange` and
`ToneMapMode`, so `membersTranscribed` is true. The memo `docs/spec/QuartzCore/CALayer.md` is about the layer as
a model and was written before that. Where its "Scope" counts the entries or gives the flag as false,
`api-docs` is right. The results of the area's earlier probes are under `QuartzCore/CALayer` in `docs/known-gaps.md`.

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

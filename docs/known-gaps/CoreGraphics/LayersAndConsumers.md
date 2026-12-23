<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/LayersAndConsumers

- 2026-12-22 (spec): PDF output to a consumer (`CGContext(consumer:mediaBox:_:)`) and tone mapping
  (`draw(_:in:by:options:)`, `contentToneMappingInfo`) are declared and trap.
- 2026-12-22 (spec): `CGToneMapping.headroomAdaptiveGainCurve` is new in iOS 27.0, later than the
  pinned simulator, and is not declared.
- 2026-12-23 (implementer): a layer made from the context of a view's `CGLayer`, in a view at a scale below one, with a
  side that the view's scale does not take to whole pixels, or from a context of more than 8 bits per
  component traps (memo, "Not probed").
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/ImageDrawing.swift`:695: `draw(_:in:)` of an image or a layer under `CGBlendMode.destinationAtop` into the context of a `CGLayer` made from a gray bitmap.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/BitmapShadow.swift`:98: The shadow of `draw(_:in:)` of a `CGLayer` into a rectangle smaller than the layer, with the default interpolation quality.
- Review finding open, not verified against the oracle: `docs/spec/CoreGraphics/LayersAndConsumers.md`:185: In the context of a `CGLayer` made in a view's `draw(_:)`: edge coverage of fills of curves whose control points reach past them, of pattern fills, of images and gradients, of text, and of fills inside a transparency layer.

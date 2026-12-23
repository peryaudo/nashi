<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/LayersAndConsumers

- 2026-12-22 (spec): PDF output to a consumer (`CGContext(consumer:mediaBox:_:)`) and tone mapping
  (`draw(_:in:by:options:)`, `contentToneMappingInfo`) are declared and trap.
- 2026-12-22 (spec): `CGToneMapping.headroomAdaptiveGainCurve` is new in iOS 27.0, later than the
  pinned simulator, and is not declared.
- 2026-12-23 (implementer): a layer made while a `CALayer` draws, from a view's layer, in a view at
  a fractional scale or from a context of more than 8 bits per component traps (memo, "Not probed").

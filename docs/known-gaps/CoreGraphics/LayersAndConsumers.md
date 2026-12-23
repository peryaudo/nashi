<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/LayersAndConsumers

- 2026-12-22 (spec): PDF output to a consumer (`CGContext(consumer:mediaBox:_:)`) and tone mapping
  (`draw(_:in:by:options:)`, `contentToneMappingInfo`) are declared and trap.
- 2026-12-22 (spec): `CGToneMapping.headroomAdaptiveGainCurve` is new in iOS 27.0, later than the
  pinned simulator, and is not declared.
- 2026-12-23 (implementer): `ctm_scaled_source` fails: a layer made while a view or a `CALayer`
  draws traps, since the oracle's pixel at the half-covered edge of a view's layer at scale 1 follows
  no established rule (memo, "Not probed"). Layers of contexts of more than 8 bits per component trap
  too.

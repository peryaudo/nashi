<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/LayersAndConsumers

- 2026-12-22 (spec): PDF output to a consumer (`CGContext(consumer:mediaBox:_:)`) and tone mapping
  (`draw(_:in:by:options:)`, `contentToneMappingInfo`) are declared and trap.
- 2026-12-22 (spec): `CGToneMapping.headroomAdaptiveGainCurve` is new in iOS 27.0, later than the
  pinned simulator, and is not declared.
- 2026-12-23 (implementer): a layer made from the context of a view's `CGLayer`, in a view at a scale below one, with a
  side that the view's scale does not take to whole pixels, or from a context of more than 8 bits per
  component traps (memo, "Not probed").
- 2026-12-23 (implementer): `ctm_rotated_translated_source` fails on `ellipseLayer` and
  `ellipseDirect` only. The coverage of a filled ellipse differs from the oracle's in a layer and in a
  direct fill alike: the curve rasterization that `CoreGraphics/EdgeCoverage` leaves open (its known
  gaps and memo U7, U8).

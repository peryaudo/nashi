<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/LayersAndConsumers

- 2026-12-22 (spec): PDF output to a consumer (`CGContext(consumer:mediaBox:_:)`) and tone mapping
  (`draw(_:in:by:options:)`, `contentToneMappingInfo`) are declared and trap.
- 2026-12-22 (spec): `CGToneMapping.headroomAdaptiveGainCurve` is new in iOS 27.0, later than the
  pinned simulator, and is not declared.
- 2026-12-23 (implementer): `callbacks_large_image` fails. It records the length of the PNG file of a
  256 x 256 image of noise, 233058 bytes on the oracle and 231040 on the target: the encoders differ,
  and no area states the PNG's compressed bytes.
- 2026-12-23 (implementer): layers of contexts made by UIKit or `CALayer`, and of more than 8 bits
  per component, trap (memo, "Not probed").

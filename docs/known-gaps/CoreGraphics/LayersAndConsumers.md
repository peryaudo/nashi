<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/LayersAndConsumers

- 2026-12-22 (spec): PDF output to a consumer (`CGContext(consumer:mediaBox:_:)`) and tone mapping
  (`draw(_:in:by:options:)`, `contentToneMappingInfo`) are declared and trap.
- 2026-12-22 (spec): the `Identifiable` conformance of `CGContentToneMappingInfo` is not declared. Its
  page (https://developer.apple.com/documentation/coregraphics/cgcontenttonemappinginfo-swift.enum)
  names the protocol and gives no page for `id` or its type (memo U24).
- 2026-12-22 (spec): `CGToneMapping.headroomAdaptiveGainCurve` is new in iOS 27.0, later than the
  pinned simulator, and is not declared.

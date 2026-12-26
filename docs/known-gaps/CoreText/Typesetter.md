<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/Typesetter

Documented API beside the area ([memo](../../spec/CoreText/Typesetter.md)) that has no entry in
`api-docs/CoreText.json` and no declaration unless a line says so. Read from the topic lists under
https://developer.apple.com/documentation/coretext on 2026-12-23.

- **Options and frame attributes other than nil**: `CFDictionary` is not yet a reference type with members.
  `CTTypesetterCreateWithAttributedStringAndOptions` and `CTFramesetterCreateFrame` are declared, and a non-nil
  argument traps with the function's name; the suggested frame size likewise.
- **Typesetter options**: `kCTTypesetterOptionAllowUnboundedLayout`, `kCTTypesetterOptionForcedEmbeddingLevel`,
  `kCTTypesetterOptionDisableBidiProcessing` (https://developer.apple.com/documentation/coretext/typesetter-options).
- **Frame attributes**: `CTFrameGetFrameAttributes`, `kCTFramePathFillRuleAttributeName`,
  `kCTFramePathWidthAttributeName`, `kCTFrameProgressionAttributeName`, `kCTFrameClippingPathsAttributeName`,
  `kCTFramePathClippingPathAttributeName`, and the enumerations `CTFramePathFillRule` and `CTFrameProgression`.
- **Type identifiers**: `CTTypesetterGetTypeID`, `CTFramesetterGetTypeID`, `CTFrameGetTypeID`.
- **Text**: what [LineMeasure](LineMeasure.md) lists for attributes, scripts, tabs and font fallback. Tabs are the
  only documented content for which a line offset is known to matter elsewhere in text layout; no page of the
  typesetter says what its offset changes.
- **Unobserved inputs that trap**: a NaN width of a suggested break; a break of a rotated or sheared font; positions
  on and drawing of a line whose range cuts a surrogate pair; a frame path without finite bounds or with more than
  100,000 rows of lines.
- **Runs of a line**: the public probe `fallback_narrow_no_break_space` stays failing: it waits for font
  fallback for U+202F, which BIZ UDGothic lacks ([Runs gaps](Runs.md)); creating the line traps.

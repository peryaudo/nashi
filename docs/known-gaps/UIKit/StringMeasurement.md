<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/StringMeasurement

What the area leaves out. The memo is `docs/spec/UIKit/StringMeasurement.md`.

## Unestablished cases

The traps and choices listed under "Ended the process" and "Not probed" of the memo. The shrinking rule of the memo is
inferred from records.

## Left to later areas

- Paragraph styles: `NSParagraphStyle`, `NSMutableParagraphStyle`, `NSAttributedString.Key.paragraphStyle`, and with them
  line break modes, line spacing, paragraph spacing, line height limits and alignment.
- Drawing: `draw(at:withAttributes:)`, `draw(in:withAttributes:)` and `draw(with:options:attributes:context:)` of
  `NSString`; `draw(at:)`, `draw(in:)` and `draw(with:options:context:)` of `NSAttributedString`. What a context holds
  after drawing (`totalBounds`, `actualScaleFactor`) belongs there.
- Every other attribute that changes measures, such as kerning, tracking, ligatures, baseline offset and attachments.

## Not verified against the oracle

- Text without `.font`, which is set in Helvetica at 12 points (https://developer.apple.com/documentation/foundation/nsattributedstring/key/font):
  no test font is Helvetica.
- System fonts are measured by the rules of `UIKit/UIFontTextStyles` and `UIKit/SystemFont`.

## Not declared

`NSStringDrawingContext.minimumTrackingAdjustment` and `actualTrackingAdjustment`: their pages name watchOS only.

- Review finding open, not verified against the oracle: `Sources/UIKit/NSStringDrawing.swift`:114: `boundingRect(with:options:attributes:context:)` and `boundingRect(with:options:context:)` with U+00A0, U+2007 or U+202F at a wrap point, at the end of a kept line or before an ellipsis: whether they count as trailing white space is not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/UIKit/NSStringDrawing.swift`:391: `NSAttributedString.boundingRect(with:options:context:)` with a `minimumScaleFactor` so small that a scaled point size rounds to 0 traps; the target behavior is not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIFont.swift`:345: `NSString.size(withAttributes:)` of the empty string with `nil` or empty attributes traps; its size is not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIFont.swift`:359: `NSString.size(withAttributes:)` with a system font, text that needs a fallback face and U+000B: the number of lines is not verified against the oracle.
- Review finding open, not verified against the oracle: `docs/known-gaps/UIKit/StringMeasurement.md`:30: `NSAttributedString.size()` and `NSAttributedString.boundingRect(with:options:context:)` with Japanese text in the system font: their measures are not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/UIKit/NSStringDrawing.swift`:151: `NSString.boundingRect(with:options:attributes:context:)`, `NSAttributedString.size()` and `NSAttributedString.boundingRect(with:options:context:)` with a font whose descriptor has a `cascadeList`, on text that needs a listed face: their measures are not verified against the oracle.

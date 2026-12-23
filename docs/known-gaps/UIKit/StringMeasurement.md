<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/StringMeasurement

What the area leaves out. The memo is `docs/spec/UIKit/StringMeasurement.md`.

## Failing public probe

- `context_shrink_fragment`: how far `minimumScaleFactor` shrinks text that does not fit, and the height it then
  reports, cannot be told from this one record. It waits for further probes; until then such measuring traps.

## Unestablished cases

The traps and choices listed under "Ended the process" and "Not probed" of the memo, the ones asked again and
awaiting the oracle included.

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

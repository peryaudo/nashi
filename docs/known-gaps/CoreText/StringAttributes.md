<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/StringAttributes

Read from the pages under https://developer.apple.com/documentation/coretext on 2026-12-23. None of the
following has an api-docs entry or a declaration from this area.

For a later item:
- Paragraph style: `kCTParagraphStyleAttributeName` and `CTParagraphStyle`.
- Language: `kCTLanguageAttributeName`.
- Run delegates: `kCTRunDelegateAttributeName` and `CTRunDelegate`.
- `kCTBackgroundColorAttributeName`, whose page says nothing about it.
- `kCTBaselineClassAttributeName`, `kCTBaselineInfoAttributeName`, `kCTBaselineReferenceInfoAttributeName` and
  their keys and values.
- Vertical text: `kCTVerticalFormsAttributeName`, `kCTHorizontalInVerticalFormsAttributeName`.
- `kCTWritingDirectionAttributeName`, `kCTGlyphInfoAttributeName`, `kCTCharacterShapeAttributeName`, the ruby
  annotation attributes and `kCTAdaptiveImageProviderAttributeName`.

Without a documentation page:
- `kCTUnderlineStyleNone`, which the page of the underline style attribute names; neither it nor a `none` member
  of `CTUnderlineStyle` has a page.

## Public probes left failing

- `no_font_line_metrics`, `no_font_on_part`, `no_font_with_spacing_and_color`, `no_font_frame_lines`: text
  without a font is Helvetica 12, which is not among the fonts of Nashi. Its vertical metrics, kerning and "fi"
  ligature cannot be shown with the test fonts; Nashi takes its system font's substitute.
- `underline_beside_descenders`: five edges of glyph ink beside the gaps of a double underline differ by one
  pixel.
- `underline_thick_and_double`: a `thick` underline of Liberation Sans at 96 and 200 points is one row shorter
  than recorded, and BIZ UDGothic `double` at 24 points shows two lines where one block is recorded. No single
  rounding of the thickness gives the recorded rows of all three faces.
- `underline_under_scaling`: under a CTM scaled by (1.5, 2) the recorded underline is one row thicker.

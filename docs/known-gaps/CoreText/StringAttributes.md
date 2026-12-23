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
- `tracking_grapheme_clusters`: U+1D400 is in none of the test fonts, and only the system font falls back to
  another face.
- `underline_with_baseline_offset`, `frame_draw_underline_and_offset`: where a raised underline lies (13 points
  higher for an offset of 20 at 128 points, 7 for 10 at 64) has no rule yet.
- `underline_under_scaling`: underline under a scaled text matrix.
- `underline_none_and_unknown`: the height recorded for the value 4.
- `underline_modifier_alone_and_thick`: dashes of a thick underline.
- `underline_patterns`: the dashed underline ends one pixel earlier than recorded in two patterns.

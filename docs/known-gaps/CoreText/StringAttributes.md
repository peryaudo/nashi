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

- `underline_beside_descenders`: in one row of the double underline five edge pixels of the glyphs' own ink,
  not of the underline, differ.
- `underline_under_scaling`: under a CTM scaled by (1.5, 2) the recorded underline is one row thicker; under
  (2, 2) and under text matrices it is as recorded.

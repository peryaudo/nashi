<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/ParagraphStyles

What lies beside the area ([memo](../../spec/CoreText/ParagraphStyles.md)). Read from the pages under
https://developer.apple.com/documentation/coretext on 2026-12-26.

- **Writing direction of a run of text**: `kCTWritingDirectionAttributeName` has no entry in this area.
- **Right-to-left, mixed direction and vertical text** under a paragraph style: no test font of the project is
  used for them here.
- **UIKit paragraph styles**: how Core Text reads an `NSParagraphStyle` is not on any page read; see U28 of the
  memo.
- **Line bounds options**: the effect of `CTParagraphStyleSpecifier.lineBoundsOptions` is named (typesetter) and
  not described.

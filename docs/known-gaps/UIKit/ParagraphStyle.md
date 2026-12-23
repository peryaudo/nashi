<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/ParagraphStyle

- `NSTextAlignment.init(_:)` (from `CTTextAlignment`) is not declared: `CTTextAlignment` is a
  Core Text type that Nashi's CoreText does not declare, and UIKit does not import CoreText.
- `NSTextBlock` and `NSTextList` have no members beyond a trapping `init()`, so `textBlocks` and
  `textLists` can hold only empty arrays.
- Archiving of styles and tabs is declared and traps; no probe of this area covers it.
- The public probes `compile_NSTextAlignment_init_CTTextAlignment` and
  `alignment_from_core_text` name `CTTextAlignment`, which Nashi's CoreText does not declare. They
  stay failing on the target until it does.

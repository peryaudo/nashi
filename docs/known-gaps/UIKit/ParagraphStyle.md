<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/ParagraphStyle

- `NSTextAlignment.init(_:)` (from `CTTextAlignment`) is not declared: `CTTextAlignment` is a
  Core Text type that Nashi's CoreText does not declare, and UIKit does not import CoreText.
- `NSTextList` has no members beyond a trapping `init()`, so `textLists` can hold only empty
  arrays.
- `NSTextBlock` and `textBlocks` are declared under `Sources/` although the oracle's SDK has
  neither; the declarations are to be removed, as is a `Sendable` conformance of
  `NSMutableParagraphStyle`.
- Archiving of styles and tabs is declared and traps; no probe of this area covers it.
- The public probes `compile_NSTextAlignment_init_CTTextAlignment` and
  `alignment_from_core_text` name `CTTextAlignment`, which Nashi's CoreText does not declare. They
  stay failing on the target until it does.

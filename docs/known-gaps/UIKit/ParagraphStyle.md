<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/ParagraphStyle

- `NSTextAlignment.init(_:)` (from `CTTextAlignment`) is not declared: `CTTextAlignment` is a
  Core Text type that Nashi's CoreText does not declare, and UIKit does not import CoreText.
- `NSTextList` has no members beyond a trapping `init()`, so `textLists` can hold only empty
  arrays.
- Archiving of styles and tabs is declared and traps; no probe of this area covers it.
- The public probes `compile_NSTextAlignment_init_CTTextAlignment` and
  `alignment_from_core_text` name `CTTextAlignment`, which Nashi's CoreText does not declare. They
  stay failing on the target until it does.
- Review finding open, not verified against the oracle: `Sources/UIKit/NSParagraphStyle.swift`:308: addTabStop(_:) and removeTabStop(_:) with an NSTextTab subclass whose location or isEqual(_:) override changes the receiver's tabStops during the call.
- Review finding open, not verified against the oracle: `Sources/UIKit/NSParagraphStyle.swift`:9: A switch over NSTextAlignment, NSLineBreakMode or NSWritingDirection that lists every case and has no default does not compile on the target.

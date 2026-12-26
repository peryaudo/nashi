<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/ParagraphStyle

- `NSTextAlignment.init(_:)` (from `CTTextAlignment`) is declared, with `CTTextAlignment` of
  [CoreText/ParagraphStyles](../../spec/CoreText/ParagraphStyles.md), and traps.
- `NSTextList` has no members beyond a trapping `init()`, so `textLists` can hold only empty
  arrays.
- Archiving of styles and tabs is declared and traps; no probe of this area covers it.
- The public probes `compile_NSTextAlignment_init_CTTextAlignment` and
  `alignment_from_core_text` name `CTTextAlignment`. The latter fails on the target until the
  conversion is implemented.
- Review finding open, not verified against the oracle: `Sources/UIKit/NSParagraphStyle.swift`:308: addTabStop(_:) and removeTabStop(_:) with an NSTextTab subclass whose location or isEqual(_:) override changes the receiver's tabStops during the call.
- Review finding open, not verified against the oracle: `Sources/UIKit/NSParagraphStyle.swift`:9: A switch over NSTextAlignment, NSLineBreakMode or NSWritingDirection that lists every case and has no default does not compile on the target.

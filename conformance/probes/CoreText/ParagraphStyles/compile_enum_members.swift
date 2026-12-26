// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_ParagraphStyles_compile_enum_members(_ r: Recorder) {
    let _: CTTextAlignment = CTTextAlignment.left
    let _: CTTextAlignment = CTTextAlignment.right
    let _: CTTextAlignment = CTTextAlignment.center
    let _: CTTextAlignment = CTTextAlignment.justified
    let _: CTTextAlignment = CTTextAlignment.natural
    let _: (UInt8) -> CTTextAlignment? = CTTextAlignment.init(rawValue:)
    let _: KeyPath<CTTextAlignment, UInt8> = \CTTextAlignment.rawValue
    let _: CTLineBreakMode = CTLineBreakMode.byWordWrapping
    let _: CTLineBreakMode = CTLineBreakMode.byCharWrapping
    let _: CTLineBreakMode = CTLineBreakMode.byClipping
    let _: CTLineBreakMode = CTLineBreakMode.byTruncatingHead
    let _: CTLineBreakMode = CTLineBreakMode.byTruncatingTail
    let _: CTLineBreakMode = CTLineBreakMode.byTruncatingMiddle
    let _: (UInt8) -> CTLineBreakMode? = CTLineBreakMode.init(rawValue:)
    let _: KeyPath<CTLineBreakMode, UInt8> = \CTLineBreakMode.rawValue
    let _: CTWritingDirection = CTWritingDirection.natural
    let _: CTWritingDirection = CTWritingDirection.leftToRight
    let _: CTWritingDirection = CTWritingDirection.rightToLeft
    let _: (Int8) -> CTWritingDirection? = CTWritingDirection.init(rawValue:)
    let _: KeyPath<CTWritingDirection, Int8> = \CTWritingDirection.rawValue
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.alignment
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.firstLineHeadIndent
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.headIndent
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.tailIndent
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.tabStops
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.defaultTabInterval
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.lineBreakMode
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.lineHeightMultiple
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.maximumLineHeight
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.minimumLineHeight
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.paragraphSpacing
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.paragraphSpacingBefore
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.baseWritingDirection
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.maximumLineSpacing
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.minimumLineSpacing
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.lineSpacingAdjustment
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.lineBoundsOptions
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.count
    let _: (UInt32) -> CTParagraphStyleSpecifier? = CTParagraphStyleSpecifier.init(rawValue:)
    let _: KeyPath<CTParagraphStyleSpecifier, UInt32> = \CTParagraphStyleSpecifier.rawValue
    r.record("compiled", true)
}

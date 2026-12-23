// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSParagraphStyle_properties(_ r: Recorder) {
    let _: (NSParagraphStyle) -> NSTextAlignment = { $0.alignment }
    let _: (NSParagraphStyle) -> CGFloat = { $0.firstLineHeadIndent }
    let _: (NSParagraphStyle) -> CGFloat = { $0.headIndent }
    let _: (NSParagraphStyle) -> CGFloat = { $0.tailIndent }
    let _: (NSParagraphStyle) -> CGFloat = { $0.lineHeightMultiple }
    let _: (NSParagraphStyle) -> CGFloat = { $0.maximumLineHeight }
    let _: (NSParagraphStyle) -> CGFloat = { $0.minimumLineHeight }
    let _: (NSParagraphStyle) -> CGFloat = { $0.lineSpacing }
    let _: (NSParagraphStyle) -> CGFloat = { $0.paragraphSpacing }
    let _: (NSParagraphStyle) -> CGFloat = { $0.paragraphSpacingBefore }
    let _: (NSParagraphStyle) -> [NSTextTab] = { $0.tabStops }
    let _: (NSParagraphStyle) -> CGFloat = { $0.defaultTabInterval }
    let _: (NSParagraphStyle) -> NSLineBreakMode = { $0.lineBreakMode }
    let _: (NSParagraphStyle) -> NSParagraphStyle.LineBreakStrategy = { $0.lineBreakStrategy }
    let _: (NSParagraphStyle) -> Float = { $0.hyphenationFactor }
    let _: (NSParagraphStyle) -> Bool = { $0.usesDefaultHyphenation }
    let _: (NSParagraphStyle) -> Bool = { $0.allowsDefaultTighteningForTruncation }
    let _: (NSParagraphStyle) -> NSWritingDirection = { $0.baseWritingDirection }
    r.record("compiled", true)
}

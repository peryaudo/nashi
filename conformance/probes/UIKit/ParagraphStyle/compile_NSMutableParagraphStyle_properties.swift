// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSMutableParagraphStyle_properties(_ r: Recorder) {
    let _: (NSMutableParagraphStyle, NSTextAlignment) -> Void = { $0.alignment = $1 }
    let _: (NSMutableParagraphStyle, CGFloat) -> Void = { $0.firstLineHeadIndent = $1 }
    let _: (NSMutableParagraphStyle, CGFloat) -> Void = { $0.headIndent = $1 }
    let _: (NSMutableParagraphStyle, CGFloat) -> Void = { $0.tailIndent = $1 }
    let _: (NSMutableParagraphStyle, CGFloat) -> Void = { $0.lineHeightMultiple = $1 }
    let _: (NSMutableParagraphStyle, CGFloat) -> Void = { $0.maximumLineHeight = $1 }
    let _: (NSMutableParagraphStyle, CGFloat) -> Void = { $0.minimumLineHeight = $1 }
    let _: (NSMutableParagraphStyle, CGFloat) -> Void = { $0.lineSpacing = $1 }
    let _: (NSMutableParagraphStyle, CGFloat) -> Void = { $0.paragraphSpacing = $1 }
    let _: (NSMutableParagraphStyle, CGFloat) -> Void = { $0.paragraphSpacingBefore = $1 }
    let _: (NSMutableParagraphStyle, [NSTextTab]) -> Void = { $0.tabStops = $1 }
    let _: (NSMutableParagraphStyle, CGFloat) -> Void = { $0.defaultTabInterval = $1 }
    let _: (NSMutableParagraphStyle, NSLineBreakMode) -> Void = { $0.lineBreakMode = $1 }
    let _: (NSMutableParagraphStyle, NSParagraphStyle.LineBreakStrategy) -> Void = { $0.lineBreakStrategy = $1 }
    let _: (NSMutableParagraphStyle, Float) -> Void = { $0.hyphenationFactor = $1 }
    let _: (NSMutableParagraphStyle, Bool) -> Void = { $0.usesDefaultHyphenation = $1 }
    let _: (NSMutableParagraphStyle, Bool) -> Void = { $0.allowsDefaultTighteningForTruncation = $1 }
    let _: (NSMutableParagraphStyle, NSWritingDirection) -> Void = { $0.baseWritingDirection = $1 }
    r.record("compiled", true)
}

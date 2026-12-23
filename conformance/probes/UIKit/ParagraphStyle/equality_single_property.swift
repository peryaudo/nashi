// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_equality_single_property(_ r: Recorder) {
    func compare(_ key: String, _ a: NSParagraphStyle, _ b: NSParagraphStyle) {
        r.record(key + ".isEqual", a.isEqual(b))
        r.record(key + ".operator", a == b)
        r.record(key + ".reversed", b == a)
        r.record(key + ".hashEqual", a.hash == b.hash)
    }
    let changes: [(String, (NSMutableParagraphStyle) -> Void)] = [
        ("alignment", { $0.alignment = .center }),
        ("firstLineHeadIndent", { $0.firstLineHeadIndent = 1 }),
        ("headIndent", { $0.headIndent = 1 }),
        ("tailIndent", { $0.tailIndent = 1 }),
        ("lineHeightMultiple", { $0.lineHeightMultiple = 2 }),
        ("maximumLineHeight", { $0.maximumLineHeight = 1 }),
        ("minimumLineHeight", { $0.minimumLineHeight = 1 }),
        ("lineSpacing", { $0.lineSpacing = 1 }),
        ("paragraphSpacing", { $0.paragraphSpacing = 1 }),
        ("paragraphSpacingBefore", { $0.paragraphSpacingBefore = 1 }),
        ("tabStops", { $0.tabStops = [] }),
        ("defaultTabInterval", { $0.defaultTabInterval = 1 }),
        ("lineBreakMode", { $0.lineBreakMode = .byClipping }),
        ("lineBreakStrategy", { $0.lineBreakStrategy = .pushOut }),
        ("hyphenationFactor", { $0.hyphenationFactor = 0.5 }),
        ("usesDefaultHyphenation", { $0.usesDefaultHyphenation = true }),
        ("tightening", { $0.allowsDefaultTighteningForTruncation = true }),
        ("baseWritingDirection", { $0.baseWritingDirection = .rightToLeft })
    ]
    for (name, change) in changes {
        let a = NSMutableParagraphStyle()
        let b = NSMutableParagraphStyle()
        change(b)
        compare(name, a, b)
    }
    func stops(_ first: NSTextAlignment, _ location: CGFloat) -> NSMutableParagraphStyle {
        let s = NSMutableParagraphStyle()
        s.tabStops = [NSTextTab(textAlignment: first, location: 10, options: [:]),
                      NSTextTab(textAlignment: .left, location: location, options: [:])]
        return s
    }
    compare("sameCountOtherLocation", stops(.left, 20), stops(.left, 30))
    compare("sameCountOtherAlignment", stops(.left, 20), stops(.right, 20))
}

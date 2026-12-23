// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_equality_across_classes(_ r: Recorder) {
    func styled() -> NSMutableParagraphStyle {
        let s = NSMutableParagraphStyle()
        s.alignment = .right
        s.firstLineHeadIndent = 3
        s.headIndent = 5
        s.tailIndent = -7
        s.lineHeightMultiple = 1.5
        s.maximumLineHeight = 40
        s.minimumLineHeight = 11
        s.lineSpacing = 2
        s.paragraphSpacing = 9
        s.paragraphSpacingBefore = 4
        s.tabStops = [NSTextTab(textAlignment: .center, location: 50, options: [:])]
        s.defaultTabInterval = 36
        s.lineBreakMode = .byTruncatingTail
        s.lineBreakStrategy = .pushOut
        s.hyphenationFactor = 0.75
        s.usesDefaultHyphenation = true
        s.allowsDefaultTighteningForTruncation = true
        s.baseWritingDirection = .rightToLeft
        return s
    }

    func compare(_ key: String, _ a: NSParagraphStyle, _ b: NSParagraphStyle) {
        r.record(key + ".isEqual", a.isEqual(b))
        r.record(key + ".operator", a == b)
        r.record(key + ".reversed", b == a)
        r.record(key + ".hashEqual", a.hash == b.hash)
    }
    let m = styled()
    let i = m.copy() as! NSParagraphStyle
    compare("mutableImmutable", m, i)
    compare("defaultFresh", NSParagraphStyle.default, NSMutableParagraphStyle())
    compare("twoBuilt", styled(), styled())
    r.record("againstNil", m.isEqual(nil))
    r.record("againstString", m.isEqual("style"))
    r.record("againstTab", m.isEqual(NSTextTab(textAlignment: .left, location: 1, options: [:])))
}

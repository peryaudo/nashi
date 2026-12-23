// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_set_paragraph_style_self(_ r: Recorder) {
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

    func dump(_ prefix: String, _ s: NSParagraphStyle) {
        r.record(prefix + ".alignment", s.alignment.rawValue)
        r.record(prefix + ".firstLineHeadIndent", s.firstLineHeadIndent)
        r.record(prefix + ".headIndent", s.headIndent)
        r.record(prefix + ".tailIndent", s.tailIndent)
        r.record(prefix + ".lineHeightMultiple", s.lineHeightMultiple)
        r.record(prefix + ".maximumLineHeight", s.maximumLineHeight)
        r.record(prefix + ".minimumLineHeight", s.minimumLineHeight)
        r.record(prefix + ".lineSpacing", s.lineSpacing)
        r.record(prefix + ".paragraphSpacing", s.paragraphSpacing)
        r.record(prefix + ".paragraphSpacingBefore", s.paragraphSpacingBefore)
        r.record(prefix + ".tabLocations", s.tabStops.map { $0.location })
        r.record(prefix + ".tabAlignments", s.tabStops.map { $0.alignment.rawValue })
        r.record(prefix + ".defaultTabInterval", s.defaultTabInterval)
        r.record(prefix + ".lineBreakMode", s.lineBreakMode.rawValue)
        r.record(prefix + ".lineBreakStrategy", s.lineBreakStrategy.rawValue)
        r.record(prefix + ".hyphenationFactor", s.hyphenationFactor)
        r.record(prefix + ".usesDefaultHyphenation", s.usesDefaultHyphenation)
        r.record(prefix + ".allowsDefaultTighteningForTruncation", s.allowsDefaultTighteningForTruncation)
        r.record(prefix + ".baseWritingDirection", s.baseWritingDirection.rawValue)
    }
    let s = styled()
    s.setParagraphStyle(s)
    dump("self", s)
    let source = styled()
    let target = NSMutableParagraphStyle()
    target.setParagraphStyle(source)
    source.addTabStop(NSTextTab(textAlignment: .left, location: 120, options: [:]))
    source.headIndent = 64
    r.record("target.headIndent", target.headIndent)
    r.record("target.tabLocations", target.tabStops.map { $0.location })
    target.paragraphSpacing = 77
    r.record("source.paragraphSpacing", source.paragraphSpacing)
}

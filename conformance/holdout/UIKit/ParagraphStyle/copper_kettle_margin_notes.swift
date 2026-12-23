// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_copper_kettle_margin_notes(_ r: Recorder) {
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
    let s = NSMutableParagraphStyle()
    s.firstLineHeadIndent = 27.25
    s.headIndent = 0.5
    s.tailIndent = -33
    s.lineHeightMultiple = 3
    s.maximumLineHeight = 0.75
    s.minimumLineHeight = 0.5
    s.lineSpacing = 1000
    s.paragraphSpacing = 0.125
    s.paragraphSpacingBefore = 22
    s.defaultTabInterval = 7.5
    s.hyphenationFactor = 0.25
    s.alignment = .justified
    s.lineBreakMode = .byTruncatingMiddle
    s.baseWritingDirection = .leftToRight
    dump("values", s)
}

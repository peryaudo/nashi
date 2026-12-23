// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_set_scalar_properties(_ r: Recorder) {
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
    s.firstLineHeadIndent = 12.5
    s.headIndent = 8
    s.tailIndent = 90
    s.lineHeightMultiple = 1.25
    s.maximumLineHeight = 30
    s.minimumLineHeight = 18
    s.lineSpacing = 6
    s.paragraphSpacing = 14
    s.paragraphSpacingBefore = 3
    s.defaultTabInterval = 45
    s.hyphenationFactor = 0.5
    dump("mutable", s)
    let upcast: NSParagraphStyle = s
    r.record("upcast.headIndent", upcast.headIndent)
    s.headIndent = 0
    r.record("upcast.headIndentAfter", upcast.headIndent)
}

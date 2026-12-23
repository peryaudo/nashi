// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_copy_immutable(_ r: Recorder) {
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
    let s = NSParagraphStyle.default
    let c = s.copy() as! NSParagraphStyle
    r.record("same", c === s)
    r.record("equal", c == s)
    r.record("isMutable", c is NSMutableParagraphStyle)
    let z = s.copy(with: nil) as! NSParagraphStyle
    r.record("zoneEqual", z == s)
}

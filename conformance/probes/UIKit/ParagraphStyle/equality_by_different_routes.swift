// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_equality_by_different_routes(_ r: Recorder) {
    func tab(_ location: CGFloat, _ alignment: NSTextAlignment = .left) -> NSTextTab {
        NSTextTab(textAlignment: alignment, location: location, options: [:])
    }
    func tabs(_ key: String, _ s: NSParagraphStyle) {
        r.record(key + ".locations", s.tabStops.map { $0.location })
        r.record(key + ".alignments", s.tabStops.map { $0.alignment.rawValue })
    }

    func compare(_ key: String, _ a: NSParagraphStyle, _ b: NSParagraphStyle) {
        r.record(key + ".isEqual", a.isEqual(b))
        r.record(key + ".operator", a == b)
        r.record(key + ".reversed", b == a)
        r.record(key + ".hashEqual", a.hash == b.hash)
    }
    let a = NSMutableParagraphStyle()
    a.tabStops = [tab(10), tab(20)]
    a.headIndent = 4
    let b = NSMutableParagraphStyle()
    b.tabStops = []
    b.headIndent = 9
    b.addTabStop(tab(20))
    b.addTabStop(tab(10))
    b.headIndent = 4
    compare("tabsAddedReversed", a, b)
    let c = NSMutableParagraphStyle()
    c.setParagraphStyle(a)
    compare("copiedBySet", a, c)
}

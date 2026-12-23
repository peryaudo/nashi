// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_add_tab_stop_unsorted(_ r: Recorder) {
    func tab(_ location: CGFloat, _ alignment: NSTextAlignment = .left) -> NSTextTab {
        NSTextTab(textAlignment: alignment, location: location, options: [:])
    }
    func tabs(_ key: String, _ s: NSParagraphStyle) {
        r.record(key + ".locations", s.tabStops.map { $0.location })
        r.record(key + ".alignments", s.tabStops.map { $0.alignment.rawValue })
    }
    let s = NSMutableParagraphStyle()
    s.tabStops = [tab(90, .right), tab(20, .center), tab(55)]
    s.addTabStop(tab(40))
    tabs("between", s)
    s.addTabStop(tab(100, .right))
    tabs("beyondAll", s)
    let other = NSMutableParagraphStyle()
    other.tabStops = [tab(30, .right), tab(90, .center), tab(10)]
    other.addTabStop(tab(40))
    tabs("middleFarthest", other)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_add_tab_stop_to_empty(_ r: Recorder) {
    func tab(_ location: CGFloat, _ alignment: NSTextAlignment = .left) -> NSTextTab {
        NSTextTab(textAlignment: alignment, location: location, options: [:])
    }
    func tabs(_ key: String, _ s: NSParagraphStyle) {
        r.record(key + ".locations", s.tabStops.map { $0.location })
        r.record(key + ".alignments", s.tabStops.map { $0.alignment.rawValue })
    }
    let s = NSMutableParagraphStyle()
    s.tabStops = []
    s.addTabStop(tab(70))
    tabs("one", s)
    s.addTabStop(tab(10, .right))
    s.addTabStop(tab(70, .center))
    s.addTabStop(tab(70))
    tabs("four", s)
}

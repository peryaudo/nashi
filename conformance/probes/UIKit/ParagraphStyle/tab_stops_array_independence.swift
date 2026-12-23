// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_tab_stops_array_independence(_ r: Recorder) {
    func tab(_ location: CGFloat, _ alignment: NSTextAlignment = .left) -> NSTextTab {
        NSTextTab(textAlignment: alignment, location: location, options: [:])
    }
    func tabs(_ key: String, _ s: NSParagraphStyle) {
        r.record(key + ".locations", s.tabStops.map { $0.location })
        r.record(key + ".alignments", s.tabStops.map { $0.alignment.rawValue })
    }
    var source = [tab(15), tab(25)]
    let s = NSMutableParagraphStyle()
    s.tabStops = source
    source.append(tab(35))
    tabs("afterAppend", s)
    var read: [NSTextTab] = s.tabStops
    read.removeAll()
    tabs("afterClearingRead", s)
    s.tabStops = []
    tabs("emptied", s)
}

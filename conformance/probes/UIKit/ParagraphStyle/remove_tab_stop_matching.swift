// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_remove_tab_stop_matching(_ r: Recorder) {
    func tab(_ location: CGFloat, _ alignment: NSTextAlignment = .left) -> NSTextTab {
        NSTextTab(textAlignment: alignment, location: location, options: [:])
    }
    func tabs(_ key: String, _ s: NSParagraphStyle) {
        r.record(key + ".locations", s.tabStops.map { $0.location })
        r.record(key + ".alignments", s.tabStops.map { $0.alignment.rawValue })
    }
    let s = NSMutableParagraphStyle()
    s.tabStops = [tab(10), tab(20, .right), tab(30)]
    s.removeTabStop(tab(20, .left))
    tabs("otherAlignment", s)
    s.removeTabStop(tab(20, .right))
    tabs("equalDistinct", s)
    s.removeTabStop(NSTextTab(textAlignment: .left, location: 30,
                              options: [.columnTerminators: CharacterSet(charactersIn: ".")]))
    tabs("otherOptions", s)
}

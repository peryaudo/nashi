// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_remove_tab_stop_duplicates(_ r: Recorder) {
    func tab(_ location: CGFloat, _ alignment: NSTextAlignment = .left) -> NSTextTab {
        NSTextTab(textAlignment: alignment, location: location, options: [:])
    }
    func tabs(_ key: String, _ s: NSParagraphStyle) {
        r.record(key + ".locations", s.tabStops.map { $0.location })
        r.record(key + ".alignments", s.tabStops.map { $0.alignment.rawValue })
    }
    let s = NSMutableParagraphStyle()
    s.tabStops = [tab(10), tab(10), tab(60)]
    s.removeTabStop(tab(10))
    tabs("oneOfTwo", s)
    s.removeTabStop(tab(99))
    tabs("noMatch", s)
    s.tabStops = []
    s.removeTabStop(tab(10))
    tabs("onEmpty", s)
}

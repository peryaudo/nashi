// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_indigo_wagon_borrowed_rulers(_ r: Recorder) {
    func tab(_ location: CGFloat, _ alignment: NSTextAlignment = .left) -> NSTextTab {
        NSTextTab(textAlignment: alignment, location: location, options: [:])
    }
    func tabs(_ key: String, _ s: NSParagraphStyle) {
        r.record(key + ".locations", s.tabStops.map { $0.location })
        r.record(key + ".alignments", s.tabStops.map { $0.alignment.rawValue })
    }
    let s = NSParagraphStyle()
    tabs("immutable", s)
    let m = NSMutableParagraphStyle()
    m.tabStops = [tab(48, .center)]
    let c = m.copy() as! NSParagraphStyle
    m.removeTabStop(tab(48, .center))
    tabs("copy", c)
    tabs("source", m)
}

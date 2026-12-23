// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_crimson_sparrow_pulls_pins(_ r: Recorder) {
    func tab(_ location: CGFloat, _ alignment: NSTextAlignment = .left) -> NSTextTab {
        NSTextTab(textAlignment: alignment, location: location, options: [:])
    }
    func tabs(_ key: String, _ s: NSParagraphStyle) {
        r.record(key + ".locations", s.tabStops.map { $0.location })
        r.record(key + ".alignments", s.tabStops.map { $0.alignment.rawValue })
    }
    let s = NSMutableParagraphStyle()
    s.removeTabStop(tab(56))
    tabs("fromDefault", s)
    s.removeTabStop(tab(84, .center))
    tabs("wrongKind", s)
}

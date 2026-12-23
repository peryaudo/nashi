// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_monospaced_factory_vertical_metrics(_ r: Recorder) {
    for size in [12, 17, 34] {
        for (name, weight) in [("regular", UIFont.Weight.regular), ("bold", UIFont.Weight.bold)] {
            let font = UIFont.monospacedSystemFont(ofSize: CGFloat(size), weight: weight)
            let key = "\(name)\(size)"
            r.record(key + ".ascender", Double(font.ascender))
            r.record(key + ".descender", Double(font.descender))
            r.record(key + ".capHeight", Double(font.capHeight))
            r.record(key + ".xHeight", Double(font.xHeight))
            r.record(key + ".leading", Double(font.leading))
            r.record(key + ".lineHeight", Double(font.lineHeight))
        }
    }
}

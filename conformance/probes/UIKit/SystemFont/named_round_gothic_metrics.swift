// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
private func record(_ r: Recorder, _ key: String, _ font: UIFont?) {
    guard let font else { r.record(key, "nil"); return }
    r.record(key + ".fontName", font.fontName)
    r.record(key + ".familyName", font.familyName)
    r.record(key + ".pointSize", Double(font.pointSize), as: .geometry)
    r.record(key + ".ascender", Double(font.ascender), as: .geometry)
    r.record(key + ".descender", Double(font.descender), as: .geometry)
    r.record(key + ".leading", Double(font.leading), as: .geometry)
    r.record(key + ".lineHeight", Double(font.lineHeight), as: .geometry)
    r.record(key + ".capHeight", Double(font.capHeight), as: .geometry)
    r.record(key + ".xHeight", Double(font.xHeight), as: .geometry)
}

@MainActor
func probe_UIKit_SystemFont_named_round_gothic_metrics(_ r: Recorder) {
    for size in [17, 100] {
        record(r, "size\(size)", UIFont(name: "HiraMaruProN-W4", size: CGFloat(size)))
    }
}

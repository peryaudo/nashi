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
private func labelSize(_ text: String, _ font: UIFont) -> [Double] {
    let label = UILabel()
    label.font = font
    label.text = text
    let size = label.sizeThatFits(CGSize(width: 10000, height: 10000))
    return [Double(size.width), Double(size.height)]
}

@MainActor
func probe_UIKit_SystemFont_named_app_font_metrics(_ r: Recorder) {
    for size in [17, 100] {
        let font = UIFont(name: "HelveticaNeue", size: CGFloat(size))
        record(r, "size\(size)", font)
        if let font {
            r.record("size\(size).label", labelSize("Hamburgefons 0123", font), as: .geometry)
        }
    }
    record(r, "textFace", UIFont(name: "SFProText-Medium", size: 18))
    record(r, "familyAlone", UIFont(name: "SF Pro", size: 17))
    let systemFamily = UIFont.systemFont(ofSize: 12).familyName
    record(r, "systemFamily", UIFont(name: systemFamily, size: 17))
}

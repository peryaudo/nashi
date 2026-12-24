// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
private func labelSize(_ text: String, _ font: UIFont) -> [Double] {
    let label = UILabel()
    label.font = font
    label.text = text
    let size = label.sizeThatFits(CGSize(width: 10000, height: 10000))
    return [Double(size.width), Double(size.height)]
}

@MainActor
func probe_UIKit_SystemFont_named_round_gothic_label_sizes(_ r: Recorder) {
    let strings = [("japanese", "青い屋根の灯台守"), ("latin", "Hamburgefons"), ("digits", "0123456789")]
    for size in [17, 28] {
        guard let font = UIFont(name: "HiraMaruProN-W4", size: CGFloat(size)) else {
            r.record("size\(size)", "nil")
            continue
        }
        for (name, text) in strings {
            r.record("size\(size).\(name)", labelSize(text, font), as: .geometry)
        }
    }
}

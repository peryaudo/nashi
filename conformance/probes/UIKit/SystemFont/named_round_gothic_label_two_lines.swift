// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_SystemFont_named_round_gothic_label_two_lines(_ r: Recorder) {
    for size in [17, 28] {
        guard let font = UIFont(name: "HiraMaruProN-W4", size: CGFloat(size)) else {
            r.record("size\(size)", "nil")
            continue
        }
        let label = UILabel()
        label.font = font
        label.numberOfLines = 0
        label.text = "山羊が坂を登る\nsecond line"
        let fitted = label.sizeThatFits(CGSize(width: 10000, height: 10000))
        r.record("size\(size)", [Double(fitted.width), Double(fitted.height)], as: .geometry)
    }
}

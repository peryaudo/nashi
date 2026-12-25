// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

private func measure(_ r: Recorder, _ key: String, _ string: String, _ font: UIFont) {
    let size = (string as NSString).size(withAttributes: [.font: font])
    let width = Double(size.width)
    let height = Double(size.height)
    r.record(key, text: TextMeasurement(lines: [.init(location: 0, length: string.utf16.count, width: width, height: height)], width: width, height: height))
}

func probe_UIKit_SystemFont_japanese_advance_fractional_middle(_ r: Recorder) {
    let strings: [(String, String)] = [("ぬ", "ぬ"), ("ぬx10", "ぬぬぬぬぬぬぬぬぬぬ"), ("ア", "ア"), ("アx10", "アアアアアアアアアア"), ("東", "東"), ("東x10", "東東東東東東東東東東"), ("、", "、"), ("、x10", "、、、、、、、、、、"), ("「", "「"), ("「x10", "「「「「「「「「「「"), ("Ａ", "Ａ"), ("Ａx10", "ＡＡＡＡＡＡＡＡＡＡ"), ("ｱ", "ｱ"), ("ｱx10", "ｱｱｱｱｱｱｱｱｱｱ")]
    let sizes: [Double] = [19.5, 19.9, 20.1, 20.5, 21.5, 23.5, 24.5, 27.3, 28.5, 33.7]
    for size in sizes {
        let font = UIFont.systemFont(ofSize: CGFloat(size), weight: .regular)
        for (label, string) in strings {
            measure(r, "\(label)@\(size)", string, font)
        }
    }
}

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

func probe_UIKit_SystemFont_japanese_advance_weight_semibold(_ r: Recorder) {
    let strings: [(String, String)] = [("ぬx10", "ぬぬぬぬぬぬぬぬぬぬ"), ("アx10", "アアアアアアアアアア"), ("っx10", "っっっっっっっっっっ"), ("ーx10", "ーーーーーーーーーー"), ("東x10", "東東東東東東東東東東"), ("、x10", "、、、、、、、、、、"), ("「x10", "「「「「「「「「「「"), ("Ａx10", "ＡＡＡＡＡＡＡＡＡＡ"), ("ｱx10", "ｱｱｱｱｱｱｱｱｱｱ")]
    let sizes = (Array(stride(from: 10, through: 60, by: 2)) + [11, 17, 23]).sorted()
    for size in sizes {
        let font = UIFont.systemFont(ofSize: CGFloat(size), weight: .semibold)
        for (label, string) in strings {
            measure(r, "\(label)@\(size)", string, font)
        }
    }
}

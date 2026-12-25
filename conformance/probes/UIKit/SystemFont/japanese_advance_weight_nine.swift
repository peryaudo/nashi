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

func probe_UIKit_SystemFont_japanese_advance_weight_nine(_ r: Recorder) {
    let strings: [(String, String)] = [("ぬx10", "ぬぬぬぬぬぬぬぬぬぬ"), ("アx10", "アアアアアアアアアア"), ("っx10", "っっっっっっっっっっ"), ("ーx10", "ーーーーーーーーーー"), ("東x10", "東東東東東東東東東東"), ("、x10", "、、、、、、、、、、"), ("「x10", "「「「「「「「「「「"), ("Ａx10", "ＡＡＡＡＡＡＡＡＡＡ"), ("ｱx10", "ｱｱｱｱｱｱｱｱｱｱ")]
    let weights: [(String, UIFont.Weight)] = [("ultraLight", .ultraLight), ("thin", .thin), ("light", .light), ("regular", .regular), ("medium", .medium), ("semibold", .semibold), ("bold", .bold), ("heavy", .heavy), ("black", .black)]
    for size in [17, 34] {
        for (weightName, weight) in weights {
            let font = UIFont.systemFont(ofSize: CGFloat(size), weight: weight)
            for (label, string) in strings {
                measure(r, "\(weightName).\(label)@\(size)", string, font)
            }
        }
    }
}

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

func probe_UIKit_SystemFont_japanese_advance_neighbour_classes(_ r: Recorder) {
    let strings: [String] = ["あア", "あ東", "東ア", "あっ", "アー", "東、", "東。", "「東", "東」", "あＡ", "東ｱ", "あ", "ア", "東", "っ", "ー", "、", "。", "「", "」", "Ａ", "ｱ"]
    let weights: [(String, UIFont.Weight)] = [("regular", .regular), ("bold", .bold)]
    for size in [12, 17, 23, 34, 60] {
        for (weightName, weight) in weights {
            let font = UIFont.systemFont(ofSize: CGFloat(size), weight: weight)
            for string in strings {
                measure(r, "\(weightName).\(string)@\(size)", string, font)
            }
        }
    }
}

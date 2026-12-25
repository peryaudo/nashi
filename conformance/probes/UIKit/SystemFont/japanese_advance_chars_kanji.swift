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

func probe_UIKit_SystemFont_japanese_advance_chars_kanji(_ r: Recorder) {
    let characters: [String] = ["一", "二", "十", "口", "日", "人", "東", "京", "都", "渋", "谷", "区", "鬱", "驫"]
    for size in [12, 17, 34, 60] {
        let font = UIFont.systemFont(ofSize: CGFloat(size), weight: .regular)
        for character in characters {
            let label = character == "\u{3000}" ? "U+3000" : character
            measure(r, "\(label)@\(size)", character, font)
        }
    }
}

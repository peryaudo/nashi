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

func probe_UIKit_SystemFont_japanese_advance_sweep_small_and_long(_ r: Recorder) {
    let strings: [(String, String)] = [("っ", "っ"), ("っx10", "っっっっっっっっっっ"), ("ー", "ー"), ("ーx10", "ーーーーーーーーーー"), ("っゃょァー", "っゃょァー")]
    for size in 10...60 {
        let font = UIFont.systemFont(ofSize: CGFloat(size), weight: .regular)
        for (label, string) in strings {
            measure(r, "\(label)@\(size)", string, font)
        }
    }
}

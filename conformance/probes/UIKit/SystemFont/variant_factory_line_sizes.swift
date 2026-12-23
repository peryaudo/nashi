// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_variant_factory_line_sizes(_ r: Recorder) {
    let cases: [(String, UIFont, String)] = [
        ("italic", UIFont.italicSystemFont(ofSize: 17), "Northern Harbor"),
        ("monospaced", UIFont.monospacedSystemFont(ofSize: 17, weight: .regular), "let total = 42"),
        ("digits", UIFont.monospacedDigitSystemFont(ofSize: 17, weight: .regular), "1111 0000 8888")
    ]
    for (key, font, string) in cases {
        let size = (string as NSString).size(withAttributes: [.font: font])
        let width = Double(size.width)
        let height = Double(size.height)
        r.record(key, text: TextMeasurement(lines: [.init(location: 0, length: string.utf16.count, width: width, height: height)], width: width, height: height))
    }
}

// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_standard_width_factory(_ r: Recorder) {
    let cases: [(String, CGFloat, UIFont.Weight)] = [
        ("regular", 17, .regular), ("bold", 17, .bold), ("zero", 0, .regular), ("negative", -1, .regular)
    ]
    for (key, size, weight) in cases {
        let font = UIFont.systemFont(ofSize: size, weight: weight, width: .standard)
        r.record(key + ".pointSize", Double(font.pointSize))
        r.record(key + ".traits", font.fontDescriptor.symbolicTraits.rawValue)
        r.record(key + ".equalsWeighted", font == UIFont.systemFont(ofSize: size, weight: weight))
    }
}

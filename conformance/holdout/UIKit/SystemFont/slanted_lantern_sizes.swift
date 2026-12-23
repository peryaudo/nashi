// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_slanted_lantern_sizes(_ r: Recorder) {
    func note(_ key: String, _ font: UIFont) {
        r.record(key + ".pointSize", Double(font.pointSize))
        r.record(key + ".traits", font.fontDescriptor.symbolicTraits.rawValue)
    }
    note("size28", UIFont.italicSystemFont(ofSize: 28))
    note("size9_5", UIFont.italicSystemFont(ofSize: 9.5))
    note("negative", UIFont.italicSystemFont(ofSize: -7))
}

// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_italic_factory_traits(_ r: Recorder) {
    func note(_ key: String, _ font: UIFont) {
        r.record(key + ".pointSize", Double(font.pointSize))
        r.record(key + ".traits", font.fontDescriptor.symbolicTraits.rawValue)
    }
    note("size17", UIFont.italicSystemFont(ofSize: 17))
    note("size12_5", UIFont.italicSystemFont(ofSize: 12.5))
    note("zero", UIFont.italicSystemFont(ofSize: 0))
    note("negative", UIFont.italicSystemFont(ofSize: -1))
}

// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_monospaced_digit_factory_traits(_ r: Recorder) {
    func note(_ key: String, _ font: UIFont) {
        r.record(key + ".pointSize", Double(font.pointSize))
        r.record(key + ".traits", font.fontDescriptor.symbolicTraits.rawValue)
    }
    note("regular", UIFont.monospacedDigitSystemFont(ofSize: 17, weight: .regular))
    note("bold", UIFont.monospacedDigitSystemFont(ofSize: 17, weight: .bold))
    note("zero", UIFont.monospacedDigitSystemFont(ofSize: 0, weight: .regular))
    note("negative", UIFont.monospacedDigitSystemFont(ofSize: -1, weight: .regular))
}

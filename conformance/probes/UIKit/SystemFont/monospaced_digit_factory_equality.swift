// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_monospaced_digit_factory_equality(_ r: Recorder) {
    let font = UIFont.monospacedDigitSystemFont(ofSize: 17, weight: .regular)
    r.record("itself", font == UIFont.monospacedDigitSystemFont(ofSize: 17, weight: .regular))
    r.record("system", font == UIFont.systemFont(ofSize: 17, weight: .regular))
    r.record("ascender", Double(font.ascender))
    r.record("descender", Double(font.descender))
}

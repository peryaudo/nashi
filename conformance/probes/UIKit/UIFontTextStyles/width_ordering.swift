// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_width_ordering(_ r: Recorder) {
    let values: [UIFont.Width] = [.compressed, .condensed, .standard, .expanded]
    r.record("order", values.map { a in values.map { b in a < b } })
    let custom = UIFont.Width(rawValue: 0.125)
    r.record("custom", custom == UIFont.Width(0.125))
    r.record("raw", Double(custom.rawValue))
}

// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_width_raw_values(_ r: Recorder) {
    let values: [UIFont.Width] = [.compressed, .condensed, .standard, .expanded]
    r.record("bits", values.map { String(Double($0.rawValue).bitPattern, radix: 16) })
}

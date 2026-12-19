// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_seeds_inside_packet(_ r: Recorder) {
    let colors = [UIColor(white: -0.17, alpha: 0.41), UIColor(white: 1.21, alpha: 0.53)]
    for (index, color) in colors.enumerated() {
        r.record(String(index) + ".success.0", color.getWhite(nil, alpha: nil))
        var value0: CGFloat = 17
        r.record(String(index) + ".success.1", color.getWhite(&value0, alpha: nil))
        r.record(String(index) + ".value.0", Double(value0))
        var value1: CGFloat = 17
        r.record(String(index) + ".success.2", color.getWhite(nil, alpha: &value1))
        r.record(String(index) + ".value.1", Double(value1))
    }
}

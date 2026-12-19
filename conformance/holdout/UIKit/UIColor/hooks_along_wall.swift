// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_hooks_along_wall(_ r: Recorder) {
    let colors = [UIColor(red: -0.1, green: 0.35, blue: 1.25, alpha: 0.41), UIColor(white: 0.71, alpha: 0.53)]
    for (index, color) in colors.enumerated() {
        r.record(String(index) + ".success.0", color.getRed(nil, green: nil, blue: nil, alpha: nil))
        var value0: CGFloat = 17
        r.record(String(index) + ".success.1", color.getRed(&value0, green: nil, blue: nil, alpha: nil))
        r.record(String(index) + ".value.0", Double(value0))
        var value1: CGFloat = 17
        r.record(String(index) + ".success.2", color.getRed(nil, green: &value1, blue: nil, alpha: nil))
        r.record(String(index) + ".value.1", Double(value1))
        var value2: CGFloat = 17
        r.record(String(index) + ".success.3", color.getRed(nil, green: nil, blue: &value2, alpha: nil))
        r.record(String(index) + ".value.2", Double(value2))
        var value3: CGFloat = 17
        r.record(String(index) + ".success.4", color.getRed(nil, green: nil, blue: nil, alpha: &value3))
        r.record(String(index) + ".value.3", Double(value3))
    }
}

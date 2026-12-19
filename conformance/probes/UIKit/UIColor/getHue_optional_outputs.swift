// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_getHue_optional_outputs(_ r: Recorder) {
    let colors = [UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7), UIColor(white: 0.3, alpha: 0.8)]
    for (index, color) in colors.enumerated() {
        r.record(String(index) + ".success.0", color.getHue(nil, saturation: nil, brightness: nil, alpha: nil))
        var value0: CGFloat = 17
        r.record(String(index) + ".success.1", color.getHue(&value0, saturation: nil, brightness: nil, alpha: nil))
        r.record(String(index) + ".value.0", Double(value0))
        var value1: CGFloat = 17
        r.record(String(index) + ".success.2", color.getHue(nil, saturation: &value1, brightness: nil, alpha: nil))
        r.record(String(index) + ".value.1", Double(value1))
        var value2: CGFloat = 17
        r.record(String(index) + ".success.3", color.getHue(nil, saturation: nil, brightness: &value2, alpha: nil))
        r.record(String(index) + ".value.2", Double(value2))
        var value3: CGFloat = 17
        r.record(String(index) + ".success.4", color.getHue(nil, saturation: nil, brightness: nil, alpha: &value3))
        r.record(String(index) + ".value.3", Double(value3))
    }
}

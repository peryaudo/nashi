// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_getWhite_optional_outputs(_ r: Recorder) {
    let colors = [UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7), UIColor(white: 0.3, alpha: 0.8)]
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

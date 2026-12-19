// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_feathers_beside_dock(_ r: Recorder) {
    let colors = [UIColor(red: 0.8, green: 0.1, blue: 0.5, alpha: 0.4), UIColor(white: 0.6, alpha: 0.2), UIColor.blue]
    for (index, color) in colors.enumerated() {
        let copied = color.copy() as? UIColor
        let zoned = color.copy(with: nil) as? UIColor
        r.record(String(index) + ".copyIdentical", copied === color)
        r.record(String(index) + ".copyEqual", copied == color)
        r.record(String(index) + ".zonedIdentical", zoned === color)
        r.record(String(index) + ".zonedEqual", zoned == color)
    }
}

// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_copy_identity(_ r: Recorder) {
    let colors = [UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7), UIColor(white: 0.3, alpha: 0.8), UIColor.red]
    for (index, color) in colors.enumerated() {
        let copied = color.copy() as? UIColor
        let zoned = color.copy(with: nil) as? UIColor
        r.record(String(index) + ".copyIdentical", copied === color)
        r.record(String(index) + ".copyEqual", copied == color)
        r.record(String(index) + ".zonedIdentical", zoned === color)
        r.record(String(index) + ".zonedEqual", zoned == color)
    }
}

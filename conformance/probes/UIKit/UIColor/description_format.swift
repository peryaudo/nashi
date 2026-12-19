// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_description_format(_ r: Recorder) {
    let colors = [
        UIColor(red: 0.1, green: 1.0 / 3.0, blue: 1.5, alpha: 0.7),
        UIColor(white: 0.3, alpha: 0.8),
        UIColor(cgColor: CGColor(srgbRed: 0.2, green: 0.4, blue: 0.6, alpha: 0.7))
    ]
    for (index, color) in colors.enumerated() {
        for (name, value) in [("description", color.description), ("debug", color.debugDescription)] {
            let containsAddress = value.range(of: "0x[0-9a-fA-F]+", options: .regularExpression) != nil
            r.record(String(index) + "." + name + ".containsAddress", containsAddress)
            if !containsAddress { r.record(String(index) + "." + name, value) }
        }
    }
}

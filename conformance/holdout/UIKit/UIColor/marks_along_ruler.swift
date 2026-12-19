// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_marks_along_ruler(_ r: Recorder) {
    let inputs: [(String, CGFloat)] = [
        ("belowSmall", 0.0000999998),
        ("roundToSmall", 0.00009999998),
        ("atSmall", 0.0001),
        ("aboveSmall", 0.000100003),
        ("belowLarge", 999998),
        ("roundToLarge", 999999.8),
        ("atLarge", 1000000),
        ("aboveLarge", 1000020),
        ("veryLarge", 1.1e308),
        ("positiveZero", 0.0),
        ("negativeZero", -0.0),
        ("positiveNaN", CGFloat(Double(bitPattern: 0x7ff8000000000000))),
        ("negativeNaN", CGFloat(Double(bitPattern: 0xfff8000000000000))),
        ("positiveInfinity", .infinity),
        ("negativeInfinity", -.infinity)
    ]
    for (key, value) in inputs {
        r.record(key + ".inputBits", String(Double(value).bitPattern, radix: 16))
        let colors: [(String, UIColor)] = [
            ("rgb", UIColor(red: value, green: 0.37, blue: 0.81, alpha: 0.53)),
            ("white", UIColor(white: value, alpha: 0.53))
        ]
        for (model, color) in colors {
            for (name, description) in [("description", color.description), ("debug", color.debugDescription)] {
                let containsAddress = description.range(of: "0x[0-9a-fA-F]+", options: .regularExpression) != nil
                let descriptionKey = key + "." + model + "." + name
                r.record(descriptionKey + ".containsAddress", containsAddress)
                if !containsAddress { r.record(descriptionKey, description) }
            }
        }
    }
}

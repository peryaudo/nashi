// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_branches_above_stream(_ r: Recorder) {
    let inputs: [(String, CGFloat)] = [("nan", .nan), ("positiveInfinity", .infinity), ("negativeInfinity", -.infinity)]
    for (name, value) in inputs {
        let colors: [(String, UIColor)] = [
            ("red", UIColor(red: value, green: 0.53, blue: 0.89, alpha: 0.47)),
            ("green", UIColor(red: 0.31, green: value, blue: 0.89, alpha: 0.47)),
            ("blue", UIColor(red: 0.31, green: 0.53, blue: value, alpha: 0.47)),
            ("white", UIColor(white: value, alpha: 0.47))
        ]
        for (component, color) in colors {
            let key = name + "." + component
            var h: CGFloat = 11
            var s: CGFloat = 12
            var b: CGFloat = 13
            var a: CGFloat = 14
            r.record(key + ".hueSuccess", color.getHue(&h, saturation: &s, brightness: &b, alpha: &a))
            r.record(key + ".hueBits", [h, s, b, a].map { String(Double($0).bitPattern, radix: 16) })
            var red: CGFloat = 11
            var green: CGFloat = 12
            var blue: CGFloat = 13
            a = 14
            r.record(key + ".redSuccess", color.getRed(&red, green: &green, blue: &blue, alpha: &a))
            r.record(key + ".redBits", [red, green, blue, a].map { String(Double($0).bitPattern, radix: 16) })
        }
    }
}

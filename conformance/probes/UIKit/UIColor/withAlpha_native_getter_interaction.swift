// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_withAlpha_native_getter_interaction(_ r: Recorder) {
    let colors: [UIColor] = [
        UIColor(red: -0.31, green: 0.47, blue: 1.12, alpha: -0.0),
        UIColor(white: -0.17, alpha: 0.0),
        UIColor(hue: 0.73, saturation: 0.41, brightness: 0.87, alpha: 0.63),
        .clear, .red, .lightGray
    ]
    let alphas: [CGFloat] = [-.infinity, -0.0, 0.0, 0.43, .infinity, .nan]
    for (colorIndex, original) in colors.enumerated() {
        for (alphaIndex, replacement) in alphas.enumerated() {
            let changed = original.withAlphaComponent(replacement)
            let key = "\(colorIndex).\(alphaIndex)"
            var red: CGFloat = 11
            var green: CGFloat = 12
            var blue: CGFloat = 13
            var alpha: CGFloat = 14
            r.record(key + ".success", changed.getRed(&red, green: &green, blue: &blue, alpha: &alpha))
            r.record(key + ".getterBits", [red, green, blue, alpha].map { String(Double($0).bitPattern, radix: 16) })
            r.record(key + ".quartzBits", changed.cgColor.components?.map { String(Double($0).bitPattern, radix: 16) })
        }
        r.record("\(colorIndex).originalBits", original.cgColor.components?.map { String(Double($0).bitPattern, radix: 16) })
    }
}

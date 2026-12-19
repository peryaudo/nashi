// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_getHue_finite_component_orderings(_ r: Recorder) {
    let tiny = CGFloat.leastNonzeroMagnitude
    let inputs: [[CGFloat]] = [
        [0.13, 0.38, 0.82], [-0.29, 0.12, 1.23], [-0.8, -0.4, 0.27],
        [0.73, 0.73, 0.21], [0.81, 0.12, 0.12], [0.5, CGFloat(0.5).nextUp, CGFloat(0.5).nextDown],
        [-0.0, 0.0, tiny], [-tiny, 0, tiny], [-1, -0.0, 0.0], [-0.0, -0.0, -0.0]
    ]
    let orders = [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]
    for (index, components) in inputs.enumerated() {
        for (orderIndex, order) in orders.enumerated() {
            let color = UIColor(red: components[order[0]], green: components[order[1]], blue: components[order[2]], alpha: 0.61)
            var hue: CGFloat = 11
            var saturation: CGFloat = 12
            var brightness: CGFloat = 13
            var alpha: CGFloat = 14
            let key = "\(index).\(orderIndex)"
            r.record(key + ".success", color.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha))
            r.record(key + ".bits", [hue, saturation, brightness, alpha].map { String(Double($0).bitPattern, radix: 16) })
        }
    }
}

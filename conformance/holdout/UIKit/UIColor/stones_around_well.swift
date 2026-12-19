// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_stones_around_well(_ r: Recorder) {
    let tiny = CGFloat.leastNonzeroMagnitude
    let inputs: [[CGFloat]] = [
        [0.17, 0.42, 0.91], [-0.37, 0.09, 1.32], [-0.91, -0.31, 0.19],
        [0.81, 0.81, 0.33], [0.92, 0.19, 0.19], [0.25, CGFloat(0.25).nextUp, CGFloat(0.25).nextDown],
        [-0.0, 0.0, tiny], [-tiny, 0, tiny], [-1, -0.0, 0.0], [-0.0, -0.0, -0.0]
    ]
    let orders = [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]
    for (index, components) in inputs.enumerated() {
        for (orderIndex, order) in orders.enumerated() {
            let color = UIColor(red: components[order[0]], green: components[order[1]], blue: components[order[2]], alpha: 0.37)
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

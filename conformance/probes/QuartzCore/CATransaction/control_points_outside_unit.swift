// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private func points(_ function: CAMediaTimingFunction) -> [[Float]] {
    var result: [[Float]] = []
    for index in 0..<4 {
        var pair: [Float] = [-9, -9]
        pair.withUnsafeMutableBufferPointer { function.getControlPoint(at: index, values: $0.baseAddress!) }
        result.append(pair)
    }
    return result
}

@MainActor
func probe_QuartzCore_CATransaction_control_points_outside_unit(_ r: Recorder) {
    r.record("outside", points(CAMediaTimingFunction(controlPoints: -0.5, 1.5, 2, -1)))
    r.record("inside", points(CAMediaTimingFunction(controlPoints: 0.3, 0.6, 0.9, 0.2)))
}

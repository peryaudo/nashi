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
func probe_QuartzCore_CATransaction_control_points_named(_ r: Recorder) {
    let names: [CAMediaTimingFunctionName] = [.linear, .easeIn, .easeOut, .easeInEaseOut, .default]
    r.record("points", names.map { points(CAMediaTimingFunction(name: $0)) })
}

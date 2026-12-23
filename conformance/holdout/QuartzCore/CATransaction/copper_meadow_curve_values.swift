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
func probe_QuartzCore_CATransaction_copper_meadow_curve_values(_ r: Recorder) {
    r.record("custom", points(CAMediaTimingFunction(controlPoints: 1.25, -2, 0.125, 3)))
    r.record("named", points(CAMediaTimingFunction(name: .easeOut)))
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.setValue(CAMediaTimingFunction(name: .default), forKey: kCATransactionAnimationTimingFunction)
    r.record("read", CATransaction.animationTimingFunction().map { points($0) } ?? [])
    CATransaction.commit()
    CATransaction.flush()
}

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
func probe_QuartzCore_CATransaction_timing_function_identity(_ r: Recorder) {
    let function = CAMediaTimingFunction(name: .easeOut)
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.setAnimationTimingFunction(function)
    let first = CATransaction.animationTimingFunction()
    r.record("same", first === function)
    r.record("stable", first === CATransaction.animationTimingFunction())
    r.record("points", first.map { points($0) } ?? [])
    CATransaction.commit()
    CATransaction.flush()
}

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
func probe_QuartzCore_CATransaction_name_unknown_raw_value(_ r: Recorder) {
    let unknown = CAMediaTimingFunctionName(rawValue: "probeUnknownName")
    r.record("unknownRaw", unknown.rawValue)
    r.record("unknownIsDefault", unknown == .default)
    let rebuilt = CAMediaTimingFunctionName(rawValue: CAMediaTimingFunctionName.default.rawValue)
    r.record("rebuiltPoints", points(CAMediaTimingFunction(name: rebuilt)))
}

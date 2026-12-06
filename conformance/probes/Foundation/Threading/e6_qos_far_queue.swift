// SPDX-License-Identifier: Apache-2.0
// E6: qualityOfService of a new OperationQueue(), one new object per value, set to
// QualityOfService(rawValue:) of values far outside -2...40, out to Int.min and Int.max: the
// rawValue each reads back, "nil" where init(rawValue:) gave nil. Inputs and values are
// recorded as decimal strings so that no 64-bit integer passes through a floating-point number.
import Foundation
import ProbeKit

func probe_Foundation_Threading_e6_qos_far_queue(_ r: Recorder) {
    let values: [Int] = [Int.min, Int(Int32.min) - 1, Int(Int32.min), -1000, -100, -3, 41, 48, 63, 64, 100, 255, 256, 1000, Int(Int32.max), Int(Int32.max) + 1, Int.max]
    func readBack(_ value: Int) -> String {
        guard let qos = QualityOfService(rawValue: value) else { return "nil" }
        let target = OperationQueue()
        target.qualityOfService = qos
        return String(target.qualityOfService.rawValue)
    }
    r.record("inputs", values.map { String($0) })
    r.record("read", values.map { readBack($0) })
}

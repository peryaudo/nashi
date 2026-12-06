// SPDX-License-Identifier: Apache-2.0
// E6: qualityOfService of a new OperationQueue(), one new object per value, set to
// QualityOfService(rawValue:) of every integer from -2 to 40 (the five cases among them): the
// rawValue each reads back, nil where init(rawValue:) gave nil.
import Foundation
import ProbeKit

func probe_Foundation_Threading_e6_qos_noncase_queue(_ r: Recorder) {
    let values = Array(-2...40)
    func readBack(_ value: Int) -> Int? {
        guard let qos = QualityOfService(rawValue: value) else { return nil }
        let target = OperationQueue()
        target.qualityOfService = qos
        return target.qualityOfService.rawValue
    }
    r.record("inputs", values)
    r.record("read", values.map { readBack($0) })
}

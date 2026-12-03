// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_k4_rawvalue_int_other(_ r: Recorder) {
    let service: Int = QualityOfService.background.rawValue
    let priority: Int = Operation.QueuePriority.veryLow.rawValue
    r.record("ints", [service, priority].count)
}

// SPDX-License-Identifier: Apache-2.0
// K4: rawValue of a QualityOfService and of an Operation.QueuePriority is accepted as Int.
import Foundation
import ProbeKit

func probe_Foundation_Threading_k4_rawvalue_int(_ r: Recorder) {
    let service: Int = QualityOfService.userInteractive.rawValue
    let priority: Int = Operation.QueuePriority.normal.rawValue
    r.record("ints", [service, priority].count)
}

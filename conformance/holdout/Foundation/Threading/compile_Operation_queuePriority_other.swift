// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_queuePriority_other(_ r: Recorder) {
    let operation = Operation()
    operation.queuePriority = .low
    let priority: Operation.QueuePriority = operation.queuePriority
    _ = priority
    r.record("compiled", true)
}

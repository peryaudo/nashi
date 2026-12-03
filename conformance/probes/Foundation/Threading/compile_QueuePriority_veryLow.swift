// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_QueuePriority_veryLow(_ r: Recorder) {
    let value: Operation.QueuePriority = Operation.QueuePriority.veryLow
    _ = value
    r.record("compiled", true)
}

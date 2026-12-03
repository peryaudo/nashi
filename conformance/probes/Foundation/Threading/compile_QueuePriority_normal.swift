// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_QueuePriority_normal(_ r: Recorder) {
    let value: Operation.QueuePriority = Operation.QueuePriority.normal
    _ = value
    r.record("compiled", true)
}

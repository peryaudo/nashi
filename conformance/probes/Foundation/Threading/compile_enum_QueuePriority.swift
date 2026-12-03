// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_enum_QueuePriority(_ r: Recorder) {
    let type: Operation.QueuePriority.Type = Operation.QueuePriority.self
    _ = type
    r.record("compiled", true)
}

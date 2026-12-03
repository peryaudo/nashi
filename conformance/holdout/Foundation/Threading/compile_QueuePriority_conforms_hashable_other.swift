// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_QueuePriority_conforms_hashable_other(_ r: Recorder) {
    let values: Set<Operation.QueuePriority> = [.low, .high]
    _ = values
    r.record("compiled", true)
}

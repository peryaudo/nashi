// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_queuePriority(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<Operation, Operation.QueuePriority> = \Operation.queuePriority
    _ = path
    r.record("compiled", true)
}

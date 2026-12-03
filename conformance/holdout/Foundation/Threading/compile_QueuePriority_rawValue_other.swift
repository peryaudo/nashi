// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_QueuePriority_rawValue_other(_ r: Recorder) {
    let path: KeyPath<Operation.QueuePriority, Int> = \.rawValue
    _ = path
    r.record("compiled", true)
}

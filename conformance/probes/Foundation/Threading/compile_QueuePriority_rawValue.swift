// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_QueuePriority_rawValue(_ r: Recorder) {
    let path: KeyPath<Operation.QueuePriority, Int> = \Operation.QueuePriority.rawValue
    _ = path
    r.record("compiled", true)
}

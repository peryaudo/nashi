// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_threadPriority(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<Operation, Double> = \Operation.threadPriority
    _ = path
    r.record("compiled", true)
}

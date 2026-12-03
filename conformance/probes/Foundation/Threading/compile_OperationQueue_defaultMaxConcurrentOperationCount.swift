// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_defaultMaxConcurrentOperationCount(_ r: Recorder) {
    let count: Int = OperationQueue.defaultMaxConcurrentOperationCount
    _ = count
    r.record("compiled", true)
}

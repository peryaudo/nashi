// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_maxConcurrentOperationCount_other(_ r: Recorder) {
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 2
    let count: Int = queue.maxConcurrentOperationCount
    _ = count
    r.record("compiled", true)
}

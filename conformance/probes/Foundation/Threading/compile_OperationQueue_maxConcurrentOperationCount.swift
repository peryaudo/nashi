// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_maxConcurrentOperationCount(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<OperationQueue, Int> = \OperationQueue.maxConcurrentOperationCount
    _ = path
    r.record("compiled", true)
}

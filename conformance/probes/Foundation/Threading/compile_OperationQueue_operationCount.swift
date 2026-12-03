// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_operationCount(_ r: Recorder) {
    let path: KeyPath<OperationQueue, Int> = \OperationQueue.operationCount
    _ = path
    r.record("compiled", true)
}

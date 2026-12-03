// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_operations(_ r: Recorder) {
    let path: KeyPath<OperationQueue, [Operation]> = \OperationQueue.operations
    _ = path
    r.record("compiled", true)
}

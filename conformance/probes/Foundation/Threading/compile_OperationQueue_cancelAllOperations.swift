// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_cancelAllOperations(_ r: Recorder) {
    let f: (OperationQueue) -> () -> Void = OperationQueue.cancelAllOperations
    _ = f
    r.record("compiled", true)
}

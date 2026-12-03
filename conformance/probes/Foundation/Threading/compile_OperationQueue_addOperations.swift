// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_addOperations(_ r: Recorder) {
    let f: (OperationQueue) -> ([Operation], Bool) -> Void = OperationQueue.addOperations(_:waitUntilFinished:)
    _ = f
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_addOperations_other(_ r: Recorder) {
    let queue = OperationQueue()
    let f: ([Operation], Bool) -> Void = queue.addOperations(_:waitUntilFinished:)
    _ = f
    r.record("compiled", true)
}

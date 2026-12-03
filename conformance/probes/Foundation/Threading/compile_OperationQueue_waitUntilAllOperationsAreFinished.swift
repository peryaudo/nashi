// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_waitUntilAllOperationsAreFinished(_ r: Recorder) {
    let f: (OperationQueue) -> () -> Void = OperationQueue.waitUntilAllOperationsAreFinished
    _ = f
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_addOperation_operation(_ r: Recorder) {
    let f: (OperationQueue) -> (Operation) -> Void = OperationQueue.addOperation(_:)
    _ = f
    r.record("compiled", true)
}

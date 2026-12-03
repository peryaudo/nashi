// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_addOperation_block(_ r: Recorder) {
    let f: (OperationQueue) -> (@escaping @Sendable () -> Void) -> Void = OperationQueue.addOperation(_:)
    _ = f
    r.record("compiled", true)
}

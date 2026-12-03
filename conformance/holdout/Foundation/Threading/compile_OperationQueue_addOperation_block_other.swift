// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_addOperation_block_other(_ r: Recorder) {
    let queue = OperationQueue()
    let f: (@escaping @Sendable () -> Void) -> Void = queue.addOperation(_:)
    _ = f
    r.record("compiled", true)
}

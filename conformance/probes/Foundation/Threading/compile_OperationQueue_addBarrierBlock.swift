// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_addBarrierBlock(_ r: Recorder) {
    let f: (OperationQueue) -> (@escaping @Sendable () -> Void) -> Void = OperationQueue.addBarrierBlock(_:)
    _ = f
    r.record("compiled", true)
}

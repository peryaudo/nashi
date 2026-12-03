// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_BlockOperation_addExecutionBlock(_ r: Recorder) {
    let f: (BlockOperation) -> (@escaping @Sendable () -> Void) -> Void = BlockOperation.addExecutionBlock(_:)
    _ = f
    r.record("compiled", true)
}

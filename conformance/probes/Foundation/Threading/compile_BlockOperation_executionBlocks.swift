// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_BlockOperation_executionBlocks(_ r: Recorder) {
    let path: KeyPath<BlockOperation, [@Sendable () -> Void]> = \BlockOperation.executionBlocks
    _ = path
    r.record("compiled", true)
}

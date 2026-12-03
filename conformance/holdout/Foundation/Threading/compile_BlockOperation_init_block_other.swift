// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_BlockOperation_init_block_other(_ r: Recorder) {
    let operation: BlockOperation = BlockOperation { }
    _ = operation
    r.record("compiled", true)
}

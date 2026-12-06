// SPDX-License-Identifier: Apache-2.0
// B9: executionBlocks.first of a BlockOperation() given no block and not started, the nearest
// state to P10 in which no element is read: whether it is nil, and isEmpty.
import Foundation
import ProbeKit

func probe_Foundation_Threading_b9_execution_blocks_first(_ r: Recorder) {
    let op = BlockOperation()
    r.record("first_is_nil", op.executionBlocks.first == nil)
    r.record("is_empty", op.executionBlocks.isEmpty)
}

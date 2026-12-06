// SPDX-License-Identifier: Apache-2.0
// B11: executionBlocks of a BlockOperation() given no block, started by hand and finished, the
// nearest state to P10 in which no element is read: isFinished, then whether first is nil and
// the turns of a for-in.
import Foundation
import ProbeKit

func probe_Foundation_Threading_b11_execution_block_finished(_ r: Recorder) {
    let op = BlockOperation()
    op.start()
    r.record("finished", op.isFinished)
    r.record("first_is_nil", op.executionBlocks.first == nil)
    var turns = 0
    for _ in op.executionBlocks { turns += 1 }
    r.record("for_in_turns", turns)
}

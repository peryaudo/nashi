// SPDX-License-Identifier: Apache-2.0
// B10: executionBlocks of a BlockOperation() given no block and not started, iterated with for-in
// and with map, the nearest state to P10 in which no element is read: the turns of each.
import Foundation
import ProbeKit

func probe_Foundation_Threading_b10_execution_blocks_iterate(_ r: Recorder) {
    let op = BlockOperation()
    var turns = 0
    for _ in op.executionBlocks { turns += 1 }
    r.record("for_in_turns", turns)
    r.record("map_count", op.executionBlocks.map { _ in 1 }.count)
}

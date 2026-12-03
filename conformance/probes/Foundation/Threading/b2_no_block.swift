// SPDX-License-Identifier: Apache-2.0
// B2: BlockOperation() with no block has no execution block; start() returns with it finished.
import Foundation
import ProbeKit

func probe_Foundation_Threading_b2_no_block(_ r: Recorder) {
    let op = BlockOperation()
    r.record("count", op.executionBlocks.count)
    op.start()
    r.record("finished", op.isFinished)
}

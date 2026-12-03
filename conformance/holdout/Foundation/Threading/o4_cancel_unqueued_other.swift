// SPDX-License-Identifier: Apache-2.0
// O4 with other inputs: cancel() of a new Operation() in no queue: isCancelled, isFinished read at
// once, isReady; then start() leaves it finished.
import Foundation
import ProbeKit

func probe_Foundation_Threading_o4_cancel_unqueued_other(_ r: Recorder) {
    let op = Operation()
    op.cancel()
    r.record("cancelled_finished_ready", [op.isCancelled, op.isFinished, op.isReady])
    op.start()
    r.record("finished_after_start", op.isFinished)
}

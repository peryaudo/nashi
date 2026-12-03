// SPDX-License-Identifier: Apache-2.0
// O2: start() on a new Operation() returns with the operation finished, not executing and not
// cancelled; isReady afterwards.
import Foundation
import ProbeKit

func probe_Foundation_Threading_o2_start_plain(_ r: Recorder) {
    let op = Operation()
    op.start()
    r.record("finished_executing_cancelled", [op.isFinished, op.isExecuting, op.isCancelled])
    r.record("ready", op.isReady)
}

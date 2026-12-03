// SPDX-License-Identifier: Apache-2.0
// O20: waitUntilFinished() on an operation that has finished returns at once.
import Foundation
import ProbeKit

func probe_Foundation_Threading_o20_wait_finished_returns(_ r: Recorder) {
    let op = Operation()
    op.start()
    op.waitUntilFinished()
    r.record("returned", true)
    r.record("finished", op.isFinished)
}

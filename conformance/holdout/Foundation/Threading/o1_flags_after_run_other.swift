// SPDX-License-Identifier: Apache-2.0
// O1 after a run by hand, with other inputs: isAsynchronous and isConcurrent of a BlockOperation
// with one block stay false after start() has run it, and after cancel() and start() of a second
// one.
import Foundation
import ProbeKit

func probe_Foundation_Threading_o1_flags_after_run_other(_ r: Recorder) {
    let ran = BlockOperation {}
    ran.start()
    let cancelled = BlockOperation {}
    cancelled.cancel()
    let afterCancel = [cancelled.isAsynchronous, cancelled.isConcurrent]
    cancelled.start()
    r.record("ran_finished", ran.isFinished)
    r.record("ran_asynchronous_concurrent", [ran.isAsynchronous, ran.isConcurrent])
    r.record("cancelled_asynchronous_concurrent", afterCancel)
    r.record("cancelled_started_asynchronous_concurrent", [cancelled.isAsynchronous, cancelled.isConcurrent])
}

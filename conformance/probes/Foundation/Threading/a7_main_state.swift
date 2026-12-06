// SPDX-License-Identifier: Apache-2.0
// A7 (main): isExecuting, isFinished and isCancelled of Thread.main, read on the main thread.
import Foundation
import ProbeKit

func probe_Foundation_Threading_a7_main_state(_ r: Recorder) {
    let onMain = Thread.isMainThread
    r.record("on_main", onMain)
    guard onMain else { return }
    let main = Thread.main
    r.record("executing_finished_cancelled", [main.isExecuting, main.isFinished, main.isCancelled])
}

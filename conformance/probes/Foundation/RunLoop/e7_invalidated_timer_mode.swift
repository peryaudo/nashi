// SPDX-License-Identifier: Apache-2.0
// E7: a mode whose only timer was invalidated after it was added: the results of two runs, each
// with a limit 0.05 seconds ahead.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_e7_invalidated_timer_mode(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e7_invalidated_timer_mode.A")
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    timer.invalidate()
    r.record("first", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05)))
    r.record("second", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05)))
}

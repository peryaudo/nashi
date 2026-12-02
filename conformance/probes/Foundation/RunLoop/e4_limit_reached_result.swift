// SPDX-License-Identifier: Apache-2.0
// E4: run(mode:before:) on a mode that holds one timer not due, with a limit 0.05 seconds ahead.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_e4_limit_reached_result(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e4_limit_reached_result.A")
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    r.record("result", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05)))
    timer.invalidate()
}

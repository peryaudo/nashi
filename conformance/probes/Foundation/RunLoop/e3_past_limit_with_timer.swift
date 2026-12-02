// SPDX-License-Identifier: Apache-2.0
// E3: run(mode:before:) with a limit that has passed, on a mode that holds one timer not due.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_e3_past_limit_with_timer(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e3_past_limit_with_timer.A")
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    r.record("distant_past", RunLoop.current.run(mode: mode, before: Date.distantPast))
    timer.invalidate()
}

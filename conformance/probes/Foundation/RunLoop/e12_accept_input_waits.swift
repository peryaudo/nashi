// SPDX-License-Identifier: Apache-2.0
// E12 (E4, margin): acceptInput(forMode:before:) on a mode that holds one timer not due does not
// come back before a limit 0.3 seconds ahead.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_e12_accept_input_waits(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e12_accept_input_waits.A")
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    let limit = Date().addingTimeInterval(0.3)
    RunLoop.current.acceptInput(forMode: mode, before: limit)
    r.record("returned_before_limit", Date() < limit)
    timer.invalidate()
}

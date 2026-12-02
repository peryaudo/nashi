// SPDX-License-Identifier: Apache-2.0
// E12 (E3): acceptInput(forMode:before:) with a limit that has passed, on a mode that holds one
// timer not due, returns.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_e12_accept_input_past_limit(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e12_accept_input_past_limit.A")
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    RunLoop.current.acceptInput(forMode: mode, before: Date.distantPast)
    r.record("returned", true)
    timer.invalidate()
}

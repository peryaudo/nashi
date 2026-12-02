// SPDX-License-Identifier: Apache-2.0
// F11: tolerance of a new repeating timer made with scheduledTimer and of one added to a mode by the
// probe, before any run (the system may add a tolerance of its own).
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_f11_tolerance_new_scheduled(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.f11_tolerance_new_scheduled.A")
    let scheduled = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in }
    let added = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 5, repeats: true) { _ in }
    RunLoop.current.add(added, forMode: mode)
    r.record("scheduled", scheduled.tolerance)
    r.record("added", added.tolerance)
    scheduled.invalidate()
    added.invalidate()
}

// SPDX-License-Identifier: Apache-2.0
// E2: a mode whose name was used before in a run that returned false gives the same result again.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_e2_empty_mode_again(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e2_empty_mode_again.A")
    let first = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05))
    r.record("first", first)
    if !first {
        r.record("second", RunLoop.current.run(mode: mode, before: Date.distantFuture))
    }
}

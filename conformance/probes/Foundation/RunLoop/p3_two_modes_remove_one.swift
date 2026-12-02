// SPDX-License-Identifier: Apache-2.0
// P3: a port added to modes A and B and removed from B: the results of a run of each with a limit
// 0.05 seconds ahead.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_p3_two_modes_remove_one(_ r: Recorder) {
    let a = RunLoop.Mode("probe.RunLoop.p3_two_modes_remove_one.A")
    let b = RunLoop.Mode("probe.RunLoop.p3_two_modes_remove_one.B")
    let port = Port()
    RunLoop.current.add(port, forMode: a)
    RunLoop.current.add(port, forMode: b)
    RunLoop.current.remove(port, forMode: b)
    r.record("kept_mode", RunLoop.current.run(mode: a, before: Date().addingTimeInterval(0.05)))
    r.record("removed_mode", RunLoop.current.run(mode: b, before: Date().addingTimeInterval(0.05)))
    RunLoop.current.remove(port, forMode: a)
}

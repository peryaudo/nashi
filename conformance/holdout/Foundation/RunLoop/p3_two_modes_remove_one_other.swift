// SPDX-License-Identifier: Apache-2.0
// P3 with other inputs: a port added to modes X, Y, and Z and removed from X and Z: the results of a
// run of each with a limit 0.05 seconds ahead.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_p3_two_modes_remove_one_other(_ r: Recorder) {
    let x = RunLoop.Mode("probe.RunLoop.p3_two_modes_remove_one_other.X")
    let y = RunLoop.Mode("probe.RunLoop.p3_two_modes_remove_one_other.Y")
    let z = RunLoop.Mode("probe.RunLoop.p3_two_modes_remove_one_other.Z")
    let port = Port()
    for mode in [x, y, z] { RunLoop.current.add(port, forMode: mode) }
    RunLoop.current.remove(port, forMode: x)
    RunLoop.current.remove(port, forMode: z)
    r.record("removed_first", RunLoop.current.run(mode: x, before: Date().addingTimeInterval(0.05)))
    r.record("kept_mode", RunLoop.current.run(mode: y, before: Date().addingTimeInterval(0.05)))
    r.record("removed_last", RunLoop.current.run(mode: z, before: Date().addingTimeInterval(0.05)))
    RunLoop.current.remove(port, forMode: y)
}

// SPDX-License-Identifier: Apache-2.0
// P5: remove(_:forMode:) of a port from a mode it was never added to leaves it in the mode it was
// added to: the results of a run of each.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_p5_remove_from_other_mode(_ r: Recorder) {
    let a = RunLoop.Mode("probe.RunLoop.p5_remove_from_other_mode.A")
    let b = RunLoop.Mode("probe.RunLoop.p5_remove_from_other_mode.B")
    let port = Port()
    RunLoop.current.add(port, forMode: a)
    RunLoop.current.remove(port, forMode: b)
    r.record("added_mode", RunLoop.current.run(mode: a, before: Date().addingTimeInterval(0.05)))
    r.record("other_mode", RunLoop.current.run(mode: b, before: Date().addingTimeInterval(0.05)))
    RunLoop.current.remove(port, forMode: a)
}

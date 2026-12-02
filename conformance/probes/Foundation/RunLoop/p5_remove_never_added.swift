// SPDX-License-Identifier: Apache-2.0
// P5: remove(_:forMode:) of a port that was never added, from a mode that was never used: the call
// returns and a run of the mode gives false.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_p5_remove_never_added(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.p5_remove_never_added.A")
    let port = Port()
    RunLoop.current.remove(port, forMode: mode)
    r.record("returned", true)
    r.record("result", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05)))
}

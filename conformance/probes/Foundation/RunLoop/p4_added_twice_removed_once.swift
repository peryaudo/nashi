// SPDX-License-Identifier: Apache-2.0
// P4: a port added twice to one mode and removed once: whether the mode still holds it (the result
// of a run with a limit 0.05 seconds ahead).
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_p4_added_twice_removed_once(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.p4_added_twice_removed_once.A")
    let port = Port()
    RunLoop.current.add(port, forMode: mode)
    RunLoop.current.add(port, forMode: mode)
    RunLoop.current.remove(port, forMode: mode)
    r.record("result", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05)))
    RunLoop.current.remove(port, forMode: mode)
}

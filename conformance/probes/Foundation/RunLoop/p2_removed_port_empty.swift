// SPDX-License-Identifier: Apache-2.0
// P2: after remove(_:forMode:) the mode that held only the port is empty again: a first run with a
// limit 0.05 seconds ahead, and, if it gave false, a run with the limit in the distant future.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_p2_removed_port_empty(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.p2_removed_port_empty.A")
    let port = Port()
    RunLoop.current.add(port, forMode: mode)
    RunLoop.current.remove(port, forMode: mode)
    let first = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05))
    r.record("first", first)
    if !first {
        r.record("distant_future", RunLoop.current.run(mode: mode, before: Date.distantFuture))
    }
}

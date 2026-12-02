// SPDX-License-Identifier: Apache-2.0
// P1 (margin): run(mode:before:) on a mode that holds only a port does not come back before a limit
// 0.3 seconds ahead.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_p1_port_only_waits(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.p1_port_only_waits.A")
    let port = Port()
    RunLoop.current.add(port, forMode: mode)
    let limit = Date().addingTimeInterval(0.3)
    _ = RunLoop.current.run(mode: mode, before: limit)
    r.record("returned_before_limit", Date() < limit)
    RunLoop.current.remove(port, forMode: mode)
}

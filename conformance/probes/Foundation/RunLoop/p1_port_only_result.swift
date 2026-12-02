// SPDX-License-Identifier: Apache-2.0
// P1: a mode that holds only a port: the result of run(mode:before:) with a limit 0.05 seconds
// ahead. The port is kept referenced until the probe returns and removed from the mode.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_p1_port_only_result(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.p1_port_only_result.A")
    let port = Port()
    RunLoop.current.add(port, forMode: mode)
    r.record("result", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05)))
    RunLoop.current.remove(port, forMode: mode)
}

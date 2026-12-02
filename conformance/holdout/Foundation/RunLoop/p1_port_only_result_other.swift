// SPDX-License-Identifier: Apache-2.0
// P1 with other inputs: a mode that holds only two ports: the result of run(mode:before:) with a
// limit 0.08 seconds ahead.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_p1_port_only_result_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.p1_port_only_result_other.Z")
    let first = Port()
    let second = Port()
    RunLoop.current.add(first, forMode: mode)
    RunLoop.current.add(second, forMode: mode)
    r.record("result", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.08)))
    RunLoop.current.remove(first, forMode: mode)
    RunLoop.current.remove(second, forMode: mode)
}

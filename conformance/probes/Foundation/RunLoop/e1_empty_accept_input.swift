// SPDX-License-Identifier: Apache-2.0
// E1 (margin): acceptInput(forMode:before:) on a mode that holds nothing comes back before a limit
// 0.4 seconds ahead.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_e1_empty_accept_input(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e1_empty_accept_input.A")
    let limit = Date().addingTimeInterval(0.4)
    RunLoop.current.acceptInput(forMode: mode, before: limit)
    r.record("returned_before_limit", Date() < limit)
}

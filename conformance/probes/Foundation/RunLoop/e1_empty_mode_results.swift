// SPDX-License-Identifier: Apache-2.0
// E1: run(mode:before:) on a mode that holds nothing, with a limit in the distant future and with
// one in the distant past.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_e1_empty_mode_results(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e1_empty_mode_results.A")
    r.record("distant_future", RunLoop.current.run(mode: mode, before: Date.distantFuture))
    r.record("distant_past", RunLoop.current.run(mode: mode, before: Date.distantPast))
}

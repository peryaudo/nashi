// SPDX-License-Identifier: Apache-2.0
// E1 with other limits: run(mode:before:) on a mode that holds nothing, with a constant limit far in
// the future and with the reference date as the limit.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_e1_empty_mode_results_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e1_empty_mode_results_other.Z")
    r.record("far_future", RunLoop.current.run(mode: mode, before: Date(timeIntervalSinceReferenceDate: 3_900_000_000)))
    r.record("reference_date", RunLoop.current.run(mode: mode, before: Date(timeIntervalSinceReferenceDate: 0)))
}

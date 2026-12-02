// SPDX-License-Identifier: Apache-2.0
// E4 with other inputs: run(mode:before:) on a mode that holds one repeating timer not due, with a
// limit 0.08 seconds ahead.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_e4_limit_reached_result_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e4_limit_reached_result_other.Z")
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_500_000_000), interval: 60, repeats: true) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    r.record("result", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.08)))
    timer.invalidate()
}

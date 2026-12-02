// SPDX-License-Identifier: Apache-2.0
// F11 with other values: tolerance read back after setting 0.25, 3, -0.5, and 0 on a scheduled
// timer.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_f11_tolerance_values_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.f11_tolerance_values_other.Z")
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_600_000_000), interval: 20, repeats: true) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    var values: [Double] = []
    for tolerance in [0.25, 3, -0.5, 0] {
        timer.tolerance = tolerance
        values.append(timer.tolerance)
    }
    r.record("tolerance", values)
    timer.invalidate()
}

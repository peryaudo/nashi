// SPDX-License-Identifier: Apache-2.0
// F11: tolerance read back after setting 0.5, 0, 1e10, and -1 on a timer in no loop.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_f11_tolerance_values(_ r: Recorder) {
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 5, repeats: true) { _ in }
    var values: [Double] = []
    for tolerance in [0.5, 0, 1e10, -1] {
        timer.tolerance = tolerance
        values.append(timer.tolerance)
    }
    r.record("tolerance", values)
    timer.invalidate()
}

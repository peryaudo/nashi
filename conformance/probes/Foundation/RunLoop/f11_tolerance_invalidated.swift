// SPDX-License-Identifier: Apache-2.0
// F11: tolerance set on an invalidated timer, read back.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_f11_tolerance_invalidated(_ r: Recorder) {
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 5, repeats: true) { _ in }
    timer.invalidate()
    timer.tolerance = 0.5
    r.record("tolerance", timer.tolerance)
}

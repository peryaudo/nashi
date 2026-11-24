// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_subtract_unit(_ r: Recorder) {
    let subtract: (Measurement<Unit>, Measurement<Unit>) -> Measurement<Unit> = (-)
    _ = subtract
    r.record("compiled", true)
}

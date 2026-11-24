// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_multiply_scalar_right(_ r: Recorder) {
    let multiply: (Measurement<Unit>, Double) -> Measurement<Unit> = (*)
    _ = multiply
    r.record("compiled", true)
}

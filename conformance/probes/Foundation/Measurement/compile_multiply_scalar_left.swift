// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_multiply_scalar_left(_ r: Recorder) {
    let multiply: (Double, Measurement<Unit>) -> Measurement<Unit> = (*)
    _ = multiply
    r.record("compiled", true)
}

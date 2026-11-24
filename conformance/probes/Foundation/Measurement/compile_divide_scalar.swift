// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_divide_scalar(_ r: Recorder) {
    let divide: (Double, Measurement<Unit>) -> Measurement<Unit> = (/)
    _ = divide
    r.record("compiled", true)
}

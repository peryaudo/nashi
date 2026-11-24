// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_divide_by_scalar(_ r: Recorder) {
    let divide: (Measurement<Unit>, Double) -> Measurement<Unit> = (/)
    _ = divide
    r.record("compiled", true)
}

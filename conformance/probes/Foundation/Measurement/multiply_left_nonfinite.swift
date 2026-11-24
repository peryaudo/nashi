// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_multiply_left_nonfinite(_ r: Recorder) {
    let infinite = Double.infinity * Measurement(value: 2, unit: UnitLength.meters)
    let undefined = Double.infinity * Measurement(value: 0, unit: UnitLength.meters)
    r.record("infinite", infinite.value)
    r.record("isNaN", undefined.value.isNaN)
}

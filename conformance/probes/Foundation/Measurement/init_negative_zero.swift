// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_init_negative_zero(_ r: Recorder) {
    let zero = Measurement(value: -0.0, unit: UnitMass.grams)
    r.record("isZero", zero.value == 0)
    r.record("signIsMinus", zero.value.sign == .minus)
}

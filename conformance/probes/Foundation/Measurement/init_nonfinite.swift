// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_init_nonfinite(_ r: Recorder) {
    let nan = Measurement(value: Double.nan, unit: UnitLength.meters)
    let infinite = Measurement(value: -Double.infinity, unit: UnitLength.meters)
    r.record("nanIsNaN", nan.value.isNaN)
    r.record("infinite", infinite.value)
}

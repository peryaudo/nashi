// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_converted_nonfinite(_ r: Recorder) {
    let infinite = Measurement(value: Double.infinity, unit: UnitLength.kilometers).converted(to: .meters)
    let nan = Measurement(value: Double.nan, unit: UnitLength.kilometers).converted(to: .meters)
    r.record("infinite", infinite.value)
    r.record("isNaN", nan.value.isNaN)
}

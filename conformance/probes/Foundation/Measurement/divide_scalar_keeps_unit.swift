// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_divide_scalar_keeps_unit(_ r: Recorder) {
    let quotient = 6 / Measurement(value: 3, unit: UnitLength.kilometers)
    let meters = quotient.converted(to: .meters)
    r.record("value", quotient.value)
    r.record("symbol", quotient.unit.symbol)
    r.record("meters", meters.value)
}

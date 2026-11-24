// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_divide_by_scalar_then_convert(_ r: Recorder) {
    let quotient = (Measurement(value: 3, unit: UnitLength.kilometers) / 2).converted(to: .meters)
    r.record("value", quotient.value)
    r.record("symbol", quotient.unit.symbol)
}

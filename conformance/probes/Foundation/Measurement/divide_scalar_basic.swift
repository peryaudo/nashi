// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_divide_scalar_basic(_ r: Recorder) {
    let quotient = 10 / Measurement(value: 4, unit: UnitLength.meters)
    r.record("value", quotient.value)
    r.record("symbol", quotient.unit.symbol)
}

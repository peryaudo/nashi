// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_divide_by_scalar_basic(_ r: Recorder) {
    let quotient = Measurement(value: 10, unit: UnitLength.kilometers) / 4
    r.record("value", quotient.value)
    r.record("symbol", quotient.unit.symbol)
}

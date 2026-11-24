// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_convert_then_add(_ r: Recorder) {
    var first = Measurement(value: 1, unit: UnitLength.kilometers)
    first.convert(to: .centimeters)
    let sum = first + Measurement(value: 50, unit: UnitLength.centimeters)
    r.record("value", sum.value)
    r.record("symbol", sum.unit.symbol)
}

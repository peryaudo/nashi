// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_after_copy(_ r: Recorder) {
    let unit = UnitMass(symbol: "bag", converter: UnitConverterLinear(coefficient: 25))
    let first = Measurement(value: 1, unit: unit)
    var second = first
    second.value = 2
    r.record("firstIdentical", first.unit === unit)
    r.record("secondIdentical", second.unit === unit)
}

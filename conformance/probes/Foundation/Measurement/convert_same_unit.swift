// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_convert_same_unit(_ r: Recorder) {
    var mass = Measurement(value: 0.7, unit: UnitMass.grams)
    mass.convert(to: .grams)
    r.record("valueUnchanged", mass.value == 0.7)
    r.record("symbol", mass.unit.symbol)
}

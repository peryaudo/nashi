// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_converted_leaves_original(_ r: Recorder) {
    let original = Measurement(value: 2, unit: UnitMass.kilograms)
    _ = original.converted(to: .grams)
    r.record("value", original.value)
    r.record("symbol", original.unit.symbol)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_converted_other_dimension(_ r: Recorder) {
    let length = Measurement<Dimension>(value: 2, unit: UnitLength.kilometers)
    let odd = length.converted(to: UnitMass.grams)
    r.record("value", odd.value)
    r.record("symbol", odd.unit.symbol)
}

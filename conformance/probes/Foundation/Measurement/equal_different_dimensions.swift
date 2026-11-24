// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_equal_different_dimensions(_ r: Recorder) {
    let length = Measurement(value: 1, unit: UnitLength.meters)
    let mass = Measurement(value: 1, unit: UnitMass.kilograms)
    r.record("lengthFirst", length == mass)
    r.record("massFirst", mass == length)
}

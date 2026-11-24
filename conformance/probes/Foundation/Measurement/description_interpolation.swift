// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_description_interpolation(_ r: Recorder) {
    let mass = Measurement(value: 2.5, unit: UnitMass.kilograms)
    r.record("interpolated", "[\(mass)]")
    r.record("describing", String(describing: mass))
}

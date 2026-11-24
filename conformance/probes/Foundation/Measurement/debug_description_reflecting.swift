// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_debug_description_reflecting(_ r: Recorder) {
    let mass = Measurement(value: 2.5, unit: UnitMass.kilograms)
    r.record("reflecting", String(reflecting: mass))
    r.record("inArray", String(describing: [mass]))
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_less_mixed_units(_ r: Recorder) {
    let meters = Measurement(value: 999, unit: UnitLength.meters)
    let kilometers = Measurement(value: 1, unit: UnitLength.kilometers)
    r.record("metersLess", meters < kilometers)
    r.record("kilometersLess", kilometers < meters)
}

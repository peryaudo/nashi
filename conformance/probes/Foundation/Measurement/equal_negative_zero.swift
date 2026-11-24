// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_equal_negative_zero(_ r: Recorder) {
    let positive = Measurement(value: 0.0, unit: UnitLength.meters)
    let negative = Measurement(value: -0.0, unit: UnitLength.meters)
    let far = Measurement(value: -0.0, unit: UnitLength.kilometers)
    r.record("sameUnit", positive == negative)
    r.record("mixedUnits", positive == far)
}

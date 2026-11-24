// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_less_same_unit(_ r: Recorder) {
    let small = Measurement(value: 1, unit: UnitLength.meters)
    let large = Measurement(value: 2, unit: UnitLength.meters)
    r.record("smallLessThanLarge", small < large)
    r.record("largeLessThanSmall", large < small)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_value_copy_independent(_ r: Recorder) {
    let original = Measurement(value: 3, unit: UnitLength.meters)
    var copy = original
    copy.value = 4
    r.record("original", original.value)
    r.record("copy", copy.value)
}

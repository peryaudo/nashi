// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_multiply_right_matches_left(_ r: Recorder) {
    let amount = Measurement(value: 0.1, unit: UnitDuration.seconds)
    let right = amount * 3
    let left = 3 * amount
    r.record("sameValue", right.value == left.value)
    r.record("equal", right == left)
    r.record("value", right.value)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_converted_round_trip(_ r: Recorder) {
    let start = Measurement(value: 26.2, unit: UnitLength.miles)
    let back = start.converted(to: .kilometers).converted(to: .miles)
    r.record("value", back.value)
    r.record("exactlyEqual", back.value == start.value)
}

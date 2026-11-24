// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_converted_to_base(_ r: Recorder) {
    let seconds = Measurement(value: 2.5, unit: UnitDuration.hours).converted(to: .seconds)
    r.record("value", seconds.value)
    r.record("symbol", seconds.unit.symbol)
}

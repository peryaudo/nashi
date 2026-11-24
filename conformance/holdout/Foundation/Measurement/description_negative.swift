// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_description_negative(_ r: Recorder) {
    r.record("temperature", Measurement(value: -40, unit: UnitTemperature.celsius).description)
    r.record("custom", Measurement(value: -0.125, unit: Unit(symbol: "token")).description)
    r.record("interpolated", "\(Measurement(value: 1e16, unit: UnitDuration.seconds))")
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_description_custom_symbol(_ r: Recorder) {
    r.record("custom", Measurement(value: 3, unit: Unit(symbol: "widget")).description)
    r.record("empty", Measurement(value: 3, unit: Unit(symbol: "")).description)
    r.record("spaced", Measurement(value: 3, unit: Unit(symbol: "per day")).description)
}

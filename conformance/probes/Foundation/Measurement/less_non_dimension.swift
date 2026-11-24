// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_less_non_dimension(_ r: Recorder) {
    let unit = Unit(symbol: "widget")
    let small = Measurement(value: -1, unit: unit)
    let large = Measurement(value: 0.5, unit: unit)
    r.record("smallLessThanLarge", small < large)
    r.record("largeLessThanSmall", large < small)
}

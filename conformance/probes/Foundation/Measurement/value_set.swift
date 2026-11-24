// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_value_set(_ r: Recorder) {
    var length = Measurement(value: 1, unit: UnitLength.miles)
    length.value = 7.25
    r.record("value", length.value)
    r.record("symbol", length.unit.symbol)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_converted_same_unit(_ r: Recorder) {
    let same = Measurement(value: 0.1, unit: UnitLength.miles).converted(to: .miles)
    r.record("valueUnchanged", same.value == 0.1)
    r.record("symbol", same.unit.symbol)
}

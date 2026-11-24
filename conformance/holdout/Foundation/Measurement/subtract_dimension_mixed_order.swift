// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_subtract_dimension_mixed_order(_ r: Recorder) {
    let difference = Measurement(value: 90, unit: UnitDuration.seconds) - Measurement(value: 2, unit: UnitDuration.minutes)
    let same = Measurement(value: 2, unit: UnitDuration.minutes) - Measurement(value: 0.5, unit: UnitDuration.minutes)
    r.record("mixedValue", difference.value)
    r.record("mixedSymbol", difference.unit.symbol)
    r.record("sameValue", same.value)
    r.record("sameSymbol", same.unit.symbol)
}

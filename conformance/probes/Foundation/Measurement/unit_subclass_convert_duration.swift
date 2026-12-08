// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class Fortnight: UnitDuration, @unchecked Sendable {}

func probe_Foundation_Measurement_unit_subclass_convert_duration(_ r: Recorder) {
    let fn = Fortnight(symbol: "fn", converter: UnitConverterLinear(coefficient: 1209600))
    let secs = Measurement(value: 2, unit: fn).converted(to: UnitDuration.seconds)
    r.record("seconds", secs.value)
    r.record("isDuration", fn is UnitDuration)
}

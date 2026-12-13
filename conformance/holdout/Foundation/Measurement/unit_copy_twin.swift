// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_copy_twin(_ r: Recorder) {
    let unit = UnitDuration(symbol: "shift", converter: UnitConverterLinear(coefficient: 28_800))
    let copy = unit.copy(with: nil) as AnyObject
    r.record("identical", copy === unit)
    let typed = copy as? UnitDuration
    r.record("converterIdentical", typed.map { $0.converter === unit.converter })
    r.record("measurementUnit", typed.map { Measurement(value: 2, unit: $0).unit === unit })
}

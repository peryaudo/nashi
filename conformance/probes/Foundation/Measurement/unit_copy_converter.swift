// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_copy_converter(_ r: Recorder) {
    let converter = UnitConverterLinear(coefficient: 3, constant: 1)
    let unit = UnitMass(symbol: "q", converter: converter)
    let copy = unit.copy() as? UnitMass
    r.record("converterIdentical", copy.map { $0.converter === unit.converter })
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_converted_custom_linear(_ r: Recorder) {
    let smoots = UnitLength(symbol: "smoot", converter: UnitConverterLinear(coefficient: 1.7018))
    let meters = Measurement(value: 10, unit: smoots).converted(to: .meters)
    let back = Measurement(value: 3.4036, unit: UnitLength.meters).converted(to: smoots)
    r.record("meters", meters.value)
    r.record("smoots", back.value)
    r.record("smootSymbol", back.unit.symbol)
}

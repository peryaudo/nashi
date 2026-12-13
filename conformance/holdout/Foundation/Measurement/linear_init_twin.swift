// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_linear_init_twin(_ r: Recorder) {
    let short = UnitConverterLinear(coefficient: 8)
    let long = UnitConverterLinear(coefficient: 8, constant: 0)
    r.record("constantBits", bits(short.constant))
    r.record("identical", short === long)
    r.record("isEqual", short.isEqual(long))
    r.record("hashEqual", short.hash == long.hash)
    let nan = UnitConverterLinear(coefficient: 1, constant: .nan)
    r.record("nanEqual", nan.isEqual(UnitConverterLinear(coefficient: 1, constant: .nan)))
    let flat = UnitConverterLinear(coefficient: 0, constant: -2)
    r.record("atConstant", bits(flat.value(fromBaseUnitValue: -2)))
    r.record("below", bits(flat.value(fromBaseUnitValue: -3)))
    let eighth = UnitDuration(symbol: "e", converter: UnitConverterLinear(coefficient: 0.125))
    r.record("seconds", Measurement(value: 24, unit: eighth).converted(to: UnitDuration.seconds).value)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

private final class CubeConverter: UnitConverter, @unchecked Sendable {
    override func baseUnitValue(fromValue value: Double) -> Double { value * value * value }
    override func value(fromBaseUnitValue baseUnitValue: Double) -> Double { (baseUnitValue / 9).rounded() }
}

func probe_Foundation_Measurement_dimension_init_twin(_ r: Recorder) {
    let converter = UnitConverterLinear(coefficient: -4, constant: 10)
    let unit = UnitDuration(symbol: "rev", converter: converter)
    r.record("identical", unit.converter === converter)
    r.record("twice", unit.converter === unit.converter)
    r.record("into", bits(Measurement(value: 2, unit: UnitDuration.seconds).converted(to: unit).value))
    r.record("out", bits(Measurement(value: 2, unit: unit).converted(to: UnitDuration.seconds).value))
    let cube = UnitMass(symbol: "cu", converter: CubeConverter())
    r.record("cubeToBase", Measurement(value: 4, unit: cube).converted(to: UnitMass.kilograms).value)
    r.record("cubeFromBase", Measurement(value: 27, unit: UnitMass.kilograms).converted(to: cube).value)
}

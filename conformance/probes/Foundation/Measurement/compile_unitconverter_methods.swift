// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class CompileConverter: UnitConverter, @unchecked Sendable {
    override func baseUnitValue(fromValue value: Double) -> Double { value }
    override func value(fromBaseUnitValue baseUnitValue: Double) -> Double { baseUnitValue }
}

func probe_Foundation_Measurement_compile_unitconverter_methods(_ r: Recorder) {
    let toBase: (UnitConverter) -> (Double) -> Double = UnitConverter.baseUnitValue(fromValue:)
    let fromBase: (UnitConverter) -> (Double) -> Double = UnitConverter.value(fromBaseUnitValue:)
    _ = (toBase, fromBase)
    let type: UnitConverter.Type = CompileConverter.self
    _ = type
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
// Compile probe: a switch over the named cases of NSDecimalNumber.CalculationError with `@unknown case _` and no default.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_enum_CalculationError_switch_no_default(_ r: Recorder) {
    let all: [NSDecimalNumber.CalculationError] = [.noError, .lossOfPrecision, .overflow, .underflow, .divideByZero]
    var names: [String] = []
    for value in all {
        switch value {
        case .noError: names.append("noError")
        case .lossOfPrecision: names.append("lossOfPrecision")
        case .overflow: names.append("overflow")
        case .underflow: names.append("underflow")
        case .divideByZero: names.append("divideByZero")
        @unknown case _: names.append("unknown")
        }
    }
    r.record("names", names)
}

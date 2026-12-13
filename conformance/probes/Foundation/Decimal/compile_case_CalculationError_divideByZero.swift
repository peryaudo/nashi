// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalNumber.CalculationError.divideByZero.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_case_CalculationError_divideByZero(_ r: Recorder) {
    let value: NSDecimalNumber.CalculationError = .divideByZero
    _ = value
    r.record("compiled", true)
}

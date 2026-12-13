// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalNumber.CalculationError.underflow.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_case_CalculationError_underflow(_ r: Recorder) {
    let value: NSDecimalNumber.CalculationError = .underflow
    _ = value
    r.record("compiled", true)
}

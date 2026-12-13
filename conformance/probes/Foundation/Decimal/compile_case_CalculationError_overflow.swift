// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalNumber.CalculationError.overflow.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_case_CalculationError_overflow(_ r: Recorder) {
    let value: NSDecimalNumber.CalculationError = .overflow
    _ = value
    r.record("compiled", true)
}

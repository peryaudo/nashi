// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalNumber.CalculationError.noError.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_case_CalculationError_noError(_ r: Recorder) {
    let value: NSDecimalNumber.CalculationError = .noError
    _ = value
    r.record("compiled", true)
}

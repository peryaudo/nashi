// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalNumber.CalculationError.lossOfPrecision.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_case_CalculationError_lossOfPrecision(_ r: Recorder) {
    let value: NSDecimalNumber.CalculationError = .lossOfPrecision
    _ = value
    r.record("compiled", true)
}

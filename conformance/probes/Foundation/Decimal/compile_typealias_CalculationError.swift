// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.CalculationError.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_typealias_CalculationError(_ r: Recorder) {
    let type: Decimal.CalculationError.Type = NSDecimalNumber.CalculationError.self
    _ = type
    r.record("compiled", true)
}

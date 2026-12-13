// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalNumber.CalculationError.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_enum_CalculationError(_ r: Recorder) {
    let type: NSDecimalNumber.CalculationError.Type = NSDecimalNumber.CalculationError.self
    _ = type
    r.record("compiled", true)
}

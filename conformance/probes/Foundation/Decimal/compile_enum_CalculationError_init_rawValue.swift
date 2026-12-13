// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalNumber.CalculationError.init(rawValue:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_enum_CalculationError_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSDecimalNumber.CalculationError? = NSDecimalNumber.CalculationError.init(rawValue:)
    _ = f
    r.record("compiled", true)
}

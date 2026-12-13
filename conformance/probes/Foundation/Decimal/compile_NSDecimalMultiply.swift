// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalMultiply(_:_:_:_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_NSDecimalMultiply(_ r: Recorder) {
    let f: (UnsafeMutablePointer<Decimal>, UnsafePointer<Decimal>, UnsafePointer<Decimal>, NSDecimalNumber.RoundingMode) -> NSDecimalNumber.CalculationError = NSDecimalMultiply
    _ = f
    r.record("compiled", true)
}

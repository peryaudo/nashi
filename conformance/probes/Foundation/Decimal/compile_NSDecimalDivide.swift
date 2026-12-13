// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalDivide(_:_:_:_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_NSDecimalDivide(_ r: Recorder) {
    let f: (UnsafeMutablePointer<Decimal>, UnsafePointer<Decimal>, UnsafePointer<Decimal>, NSDecimalNumber.RoundingMode) -> NSDecimalNumber.CalculationError = NSDecimalDivide
    _ = f
    r.record("compiled", true)
}

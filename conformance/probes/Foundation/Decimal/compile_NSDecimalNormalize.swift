// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalNormalize(_:_:_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_NSDecimalNormalize(_ r: Recorder) {
    let f: (UnsafeMutablePointer<Decimal>, UnsafeMutablePointer<Decimal>, NSDecimalNumber.RoundingMode) -> NSDecimalNumber.CalculationError = NSDecimalNormalize
    _ = f
    r.record("compiled", true)
}

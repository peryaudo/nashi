// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalRound(_:_:_:_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_NSDecimalRound(_ r: Recorder) {
    let f: (UnsafeMutablePointer<Decimal>, UnsafePointer<Decimal>, Int, NSDecimalNumber.RoundingMode) -> Void = NSDecimalRound
    _ = f
    r.record("compiled", true)
}

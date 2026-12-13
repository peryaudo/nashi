// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalCopy(_:_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_NSDecimalCopy(_ r: Recorder) {
    let f: (UnsafeMutablePointer<Decimal>, UnsafePointer<Decimal>) -> Void = NSDecimalCopy
    _ = f
    r.record("compiled", true)
}

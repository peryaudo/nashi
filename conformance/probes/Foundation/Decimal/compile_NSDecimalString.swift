// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalString(_:_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_NSDecimalString(_ r: Recorder) {
    let f: (UnsafePointer<Decimal>, Any?) -> String = NSDecimalString
    _ = f
    r.record("compiled", true)
}

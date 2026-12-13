// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalCompare(_:_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_NSDecimalCompare(_ r: Recorder) {
    let f: (UnsafePointer<Decimal>, UnsafePointer<Decimal>) -> ComparisonResult = NSDecimalCompare
    _ = f
    r.record("compiled", true)
}

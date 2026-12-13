// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalCompact(_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_NSDecimalCompact(_ r: Recorder) {
    let f: (UnsafeMutablePointer<Decimal>) -> Void = NSDecimalCompact
    _ = f
    r.record("compiled", true)
}

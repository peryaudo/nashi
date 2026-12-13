// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalNoScale.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_NSDecimalNoScale(_ r: Recorder) {
    let f: () -> Int32 = { NSDecimalNoScale }
    _ = f
    r.record("compiled", true)
}

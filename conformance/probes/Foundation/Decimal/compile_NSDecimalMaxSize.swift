// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalMaxSize.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_NSDecimalMaxSize(_ r: Recorder) {
    let f: () -> Int32 = { NSDecimalMaxSize }
    _ = f
    r.record("compiled", true)
}

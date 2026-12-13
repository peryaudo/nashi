// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.radix.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_static_radix(_ r: Recorder) {
    let f: () -> Int = { Decimal.radix }
    _ = f
    r.record("compiled", true)
}

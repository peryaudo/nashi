// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.quietNaN.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_static_quietNaN(_ r: Recorder) {
    let f: () -> Decimal = { Decimal.quietNaN }
    _ = f
    r.record("compiled", true)
}

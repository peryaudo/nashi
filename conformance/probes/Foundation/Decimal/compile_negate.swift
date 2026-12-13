// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.negate().
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_negate(_ r: Recorder) {
    let f: (inout Decimal) -> Void = { $0.negate() }
    _ = f
    r.record("compiled", true)
}

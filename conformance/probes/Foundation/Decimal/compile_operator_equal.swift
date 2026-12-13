// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.==(_:_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_operator_equal(_ r: Recorder) {
    let f: (Decimal, Decimal) -> Bool = (==)
    _ = f
    r.record("compiled", true)
}

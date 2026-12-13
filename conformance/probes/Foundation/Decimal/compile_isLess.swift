// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.isLess(than:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_isLess(_ r: Recorder) {
    let f: (Decimal) -> (Decimal) -> Bool = Decimal.isLess(than:)
    _ = f
    r.record("compiled", true)
}

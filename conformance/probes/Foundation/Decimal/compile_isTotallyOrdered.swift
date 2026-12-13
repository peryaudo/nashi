// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.isTotallyOrdered(belowOrEqualTo:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_isTotallyOrdered(_ r: Recorder) {
    let f: (Decimal) -> (Decimal) -> Bool = Decimal.isTotallyOrdered(belowOrEqualTo:)
    _ = f
    r.record("compiled", true)
}

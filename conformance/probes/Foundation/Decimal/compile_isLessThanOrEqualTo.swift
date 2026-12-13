// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.isLessThanOrEqualTo(_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_isLessThanOrEqualTo(_ r: Recorder) {
    let f: (Decimal) -> (Decimal) -> Bool = Decimal.isLessThanOrEqualTo(_:)
    _ = f
    r.record("compiled", true)
}

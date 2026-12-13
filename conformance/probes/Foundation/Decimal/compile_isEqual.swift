// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.isEqual(to:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_isEqual(_ r: Recorder) {
    let f: (Decimal) -> (Decimal) -> Bool = Decimal.isEqual(to:)
    _ = f
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.advanced(by:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_advanced(_ r: Recorder) {
    let f: (Decimal) -> (Decimal) -> Decimal = Decimal.advanced(by:)
    _ = f
    r.record("compiled", true)
}

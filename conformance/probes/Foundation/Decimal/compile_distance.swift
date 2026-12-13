// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.distance(to:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_distance(_ r: Recorder) {
    let f: (Decimal) -> (Decimal) -> Decimal = Decimal.distance(to:)
    _ = f
    r.record("compiled", true)
}

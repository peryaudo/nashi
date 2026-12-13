// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.hash(into:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_hash_into(_ r: Recorder) {
    let f: (Decimal) -> (inout Hasher) -> Void = Decimal.hash(into:)
    _ = f
    r.record("compiled", true)
}

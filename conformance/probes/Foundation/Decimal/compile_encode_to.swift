// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.encode(to:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_encode_to(_ r: Recorder) {
    let f: (Decimal) -> (any Encoder) throws -> Void = Decimal.encode(to:)
    _ = f
    r.record("compiled", true)
}

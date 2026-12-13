// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.init(from:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_init_from(_ r: Recorder) {
    let f: (any Decoder) throws -> Decimal = Decimal.init(from:)
    _ = f
    r.record("compiled", true)
}

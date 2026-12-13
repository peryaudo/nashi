// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.init(exactly:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_init_exactly(_ r: Recorder) {
    let f: (Int) -> Decimal? = { Decimal(exactly: $0) }
    _ = f
    r.record("compiled", true)
}

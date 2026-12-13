// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.init(_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_init_Int32(_ r: Recorder) {
    let f: (Int32) -> Decimal = Decimal.init(_:)
    _ = f
    r.record("compiled", true)
}

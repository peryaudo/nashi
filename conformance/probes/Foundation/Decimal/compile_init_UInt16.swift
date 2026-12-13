// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.init(_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_init_UInt16(_ r: Recorder) {
    let f: (UInt16) -> Decimal = Decimal.init(_:)
    _ = f
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.init().
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_init_empty(_ r: Recorder) {
    let f: () -> Decimal = Decimal.init
    _ = f
    r.record("compiled", true)
}

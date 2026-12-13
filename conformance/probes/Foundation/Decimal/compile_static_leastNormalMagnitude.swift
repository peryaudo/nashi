// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.leastNormalMagnitude.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_static_leastNormalMagnitude(_ r: Recorder) {
    let f: () -> Decimal = { Decimal.leastNormalMagnitude }
    _ = f
    r.record("compiled", true)
}

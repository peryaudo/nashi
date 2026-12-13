// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.leastFiniteMagnitude.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_static_leastFiniteMagnitude(_ r: Recorder) {
    let f: () -> Decimal = { Decimal.leastFiniteMagnitude }
    _ = f
    r.record("compiled", true)
}

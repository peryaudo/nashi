// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.leastNonzeroMagnitude.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_static_leastNonzeroMagnitude(_ r: Recorder) {
    let f: () -> Decimal = { Decimal.leastNonzeroMagnitude }
    _ = f
    r.record("compiled", true)
}

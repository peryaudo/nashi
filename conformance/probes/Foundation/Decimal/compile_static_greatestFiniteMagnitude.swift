// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.greatestFiniteMagnitude.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_static_greatestFiniteMagnitude(_ r: Recorder) {
    let f: () -> Decimal = { Decimal.greatestFiniteMagnitude }
    _ = f
    r.record("compiled", true)
}

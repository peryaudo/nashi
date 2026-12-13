// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.exponent.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_exponent(_ r: Recorder) {
    let k: KeyPath<Decimal, Int> = \Decimal.exponent
    _ = k
    r.record("compiled", true)
}

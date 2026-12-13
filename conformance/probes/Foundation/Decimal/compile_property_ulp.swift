// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.ulp.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_ulp(_ r: Recorder) {
    let k: KeyPath<Decimal, Decimal> = \Decimal.ulp
    _ = k
    r.record("compiled", true)
}

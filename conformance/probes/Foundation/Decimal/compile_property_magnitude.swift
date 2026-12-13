// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.magnitude.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_magnitude(_ r: Recorder) {
    let k: KeyPath<Decimal, Decimal> = \Decimal.magnitude
    _ = k
    r.record("compiled", true)
}

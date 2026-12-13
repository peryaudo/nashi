// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.isCanonical.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_isCanonical(_ r: Recorder) {
    let k: KeyPath<Decimal, Bool> = \Decimal.isCanonical
    _ = k
    r.record("compiled", true)
}

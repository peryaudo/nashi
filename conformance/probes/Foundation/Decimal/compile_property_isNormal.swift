// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.isNormal.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_isNormal(_ r: Recorder) {
    let k: KeyPath<Decimal, Bool> = \Decimal.isNormal
    _ = k
    r.record("compiled", true)
}

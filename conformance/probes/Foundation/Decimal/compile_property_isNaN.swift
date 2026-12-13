// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.isNaN.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_isNaN(_ r: Recorder) {
    let k: KeyPath<Decimal, Bool> = \Decimal.isNaN
    _ = k
    r.record("compiled", true)
}

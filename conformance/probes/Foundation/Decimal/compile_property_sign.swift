// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.sign.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_sign(_ r: Recorder) {
    let k: KeyPath<Decimal, FloatingPointSign> = \Decimal.sign
    _ = k
    r.record("compiled", true)
}

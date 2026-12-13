// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.isSignMinus.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_isSignMinus(_ r: Recorder) {
    let k: KeyPath<Decimal, Bool> = \Decimal.isSignMinus
    _ = k
    r.record("compiled", true)
}

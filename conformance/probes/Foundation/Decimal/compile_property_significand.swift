// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.significand.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_significand(_ r: Recorder) {
    let k: KeyPath<Decimal, Decimal> = \Decimal.significand
    _ = k
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.nextUp.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_nextUp(_ r: Recorder) {
    let k: KeyPath<Decimal, Decimal> = \Decimal.nextUp
    _ = k
    r.record("compiled", true)
}

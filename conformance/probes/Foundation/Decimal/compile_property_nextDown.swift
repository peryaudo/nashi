// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.nextDown.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_nextDown(_ r: Recorder) {
    let k: KeyPath<Decimal, Decimal> = \Decimal.nextDown
    _ = k
    r.record("compiled", true)
}

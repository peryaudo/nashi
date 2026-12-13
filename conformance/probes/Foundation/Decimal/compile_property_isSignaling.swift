// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.isSignaling.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_isSignaling(_ r: Recorder) {
    let k: KeyPath<Decimal, Bool> = \Decimal.isSignaling
    _ = k
    r.record("compiled", true)
}

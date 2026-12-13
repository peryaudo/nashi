// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.isSignalingNaN.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_isSignalingNaN(_ r: Recorder) {
    let k: KeyPath<Decimal, Bool> = \Decimal.isSignalingNaN
    _ = k
    r.record("compiled", true)
}

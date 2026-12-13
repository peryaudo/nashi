// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.isSubnormal.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_isSubnormal(_ r: Recorder) {
    let k: KeyPath<Decimal, Bool> = \Decimal.isSubnormal
    _ = k
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.description.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_description(_ r: Recorder) {
    let k: KeyPath<Decimal, String> = \Decimal.description
    _ = k
    r.record("compiled", true)
}

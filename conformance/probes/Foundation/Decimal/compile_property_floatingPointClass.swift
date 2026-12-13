// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.floatingPointClass.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_floatingPointClass(_ r: Recorder) {
    let k: KeyPath<Decimal, FloatingPointClassification> = \Decimal.floatingPointClass
    _ = k
    r.record("compiled", true)
}

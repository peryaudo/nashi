// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.RoundingMode.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_typealias_RoundingMode(_ r: Recorder) {
    let type: Decimal.RoundingMode.Type = NSDecimalNumber.RoundingMode.self
    _ = type
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalNumber.RoundingMode.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_enum_RoundingMode(_ r: Recorder) {
    let type: NSDecimalNumber.RoundingMode.Type = NSDecimalNumber.RoundingMode.self
    _ = type
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalNumber.RoundingMode.up.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_case_RoundingMode_up(_ r: Recorder) {
    let value: NSDecimalNumber.RoundingMode = .up
    _ = value
    r.record("compiled", true)
}

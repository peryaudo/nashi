// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSDecimalNumber.RoundingMode.init(rawValue:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_enum_RoundingMode_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSDecimalNumber.RoundingMode? = NSDecimalNumber.RoundingMode.init(rawValue:)
    _ = f
    r.record("compiled", true)
}

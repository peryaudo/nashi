// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDecimalNumber.init(mantissa:exponent:isNegative:).
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_NSDecimalNumber_init_mantissa(_ r: Recorder) {
    let initializer: (UInt64, Int16, Bool) -> NSDecimalNumber =
        NSDecimalNumber.init(mantissa:exponent:isNegative:)
    _ = initializer
    r.record("compiled", true)
}

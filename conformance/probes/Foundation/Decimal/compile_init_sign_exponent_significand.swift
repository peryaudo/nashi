// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.init(sign:exponent:significand:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_init_sign_exponent_significand(_ r: Recorder) {
    let f: (FloatingPointSign, Int, Decimal) -> Decimal = Decimal.init(sign:exponent:significand:)
    _ = f
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
// pow of -1 to the exponent Int.min, the one exponent without a positive counterpart (U14).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_pow_int_min_base_minus_one(_ r: Recorder) {
    let result = pow(Decimal(-1), Int.min)
    r.record("description", result.description)
    r.record("is_nan", result.isNaN)
    r.record("exponent", result.exponent)
}

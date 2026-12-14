// SPDX-License-Identifier: Apache-2.0
// pow of 0 to the exponent Int.min + 1, one step above Int.min (U14).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_pow_int_min_plus_one_base_zero(_ r: Recorder) {
    let result = pow(Decimal(0), Int.min + 1)
    r.record("description", result.description)
    r.record("is_nan", result.isNaN)
    r.record("exponent", result.exponent)
}

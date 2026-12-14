// SPDX-License-Identifier: Apache-2.0
// pow of NaN to the exponent Int.min (U14).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_pow_int_min_of_nan(_ r: Recorder) {
    let result = pow(Decimal.nan, Int.min)
    r.record("description", result.description)
    r.record("is_nan", result.isNaN)
    r.record("exponent", result.exponent)
}

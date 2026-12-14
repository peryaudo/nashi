// SPDX-License-Identifier: Apache-2.0
// pow of 0.5 to the exponent Int.min (U14).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")

func probe_Foundation_Decimal_pow_int_min_of_half(_ r: Recorder) {
    let result = pow(Decimal(string: "0.5", locale: posix)!, Int.min)
    r.record("description", result.description)
    r.record("is_nan", result.isNaN)
    r.record("exponent", result.exponent)
}

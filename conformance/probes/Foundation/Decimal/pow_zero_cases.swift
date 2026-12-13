// SPDX-License-Identifier: Apache-2.0
// pow with a zero base or exponent (U14).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_pow_zero_cases(_ r: Recorder) {
    r.record("zero_zero", pow(Decimal(0), 0).description)
    r.record("zero_three", pow(Decimal(0), 3).description)
    r.record("nine_zero", pow(Decimal(9), 0).description)
    r.record("nan_two", pow(Decimal.nan, 2).isNaN)
}

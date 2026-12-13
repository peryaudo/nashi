// SPDX-License-Identifier: Apache-2.0
// pow of 1 and -1 to a large negative exponent of odd and even parity (U14).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_pow_negative_thousand_unit_bases(_ r: Recorder) {
    r.record("one_odd", pow(Decimal(1), -1001).description)
    r.record("minus_one_odd", pow(Decimal(-1), -1001).description)
    r.record("minus_one_even", pow(Decimal(-1), -1000).description)
}

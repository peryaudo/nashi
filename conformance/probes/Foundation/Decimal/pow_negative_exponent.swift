// SPDX-License-Identifier: Apache-2.0
// pow with a negative exponent, alone (U14).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_pow_negative_exponent(_ r: Recorder) {
    let x = pow(Decimal(2), -1)
    r.record("isNaN", x.isNaN)
    r.record("description", x.description)
}

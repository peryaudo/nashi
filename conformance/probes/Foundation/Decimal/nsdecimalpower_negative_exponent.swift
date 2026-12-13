// SPDX-License-Identifier: Apache-2.0
// NSDecimalPower with a negative exponent, alone (U5).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimalpower_negative_exponent(_ r: Recorder) {
    var number = Decimal(2)
    var result = Decimal(42)
    let e = NSDecimalPower(&result, &number, -1, .plain)
    r.record("error", Int(e.rawValue))
    r.record("result", result.description)
}

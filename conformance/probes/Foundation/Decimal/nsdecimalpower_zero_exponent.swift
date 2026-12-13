// SPDX-License-Identifier: Apache-2.0
// NSDecimalPower with exponent zero (U5).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimalpower_zero_exponent(_ r: Recorder) {
    var number = Decimal(2)
    var result = Decimal(42)
    let e = NSDecimalPower(&result, &number, 0, .plain)
    r.record("error", Int(e.rawValue))
    r.record("result", result.description)
}

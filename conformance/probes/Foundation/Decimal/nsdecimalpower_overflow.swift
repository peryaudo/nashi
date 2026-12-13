// SPDX-License-Identifier: Apache-2.0
// NSDecimalPower past the greatest magnitude (U5).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimalpower_overflow(_ r: Recorder) {
    var number = Decimal(10)
    var result = Decimal(42)
    let e = NSDecimalPower(&result, &number, 200, .plain)
    r.record("error", Int(e.rawValue))
    r.record("result", result.description)
}

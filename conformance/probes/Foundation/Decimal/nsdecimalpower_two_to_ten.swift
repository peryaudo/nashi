// SPDX-License-Identifier: Apache-2.0
// NSDecimalPower of 2 to the 10th (U5).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimalpower_two_to_ten(_ r: Recorder) {
    var number = Decimal(2)
    var result = Decimal(42)
    let e = NSDecimalPower(&result, &number, 10, .plain)
    r.record("error", Int(e.rawValue))
    r.record("result", result.description)
}

// SPDX-License-Identifier: Apache-2.0
// What the result holds after NSDecimalAdd overflows (U5).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimaladd_error_keeps_result(_ r: Recorder) {
    var a = Decimal.greatestFiniteMagnitude
    var b = Decimal.greatestFiniteMagnitude
    var result = Decimal(42)
    let e = NSDecimalAdd(&result, &a, &b, .plain)
    r.record("error", Int(e.rawValue))
    r.record("is_overflow", e == .overflow)
    r.record("result", result.description)
}

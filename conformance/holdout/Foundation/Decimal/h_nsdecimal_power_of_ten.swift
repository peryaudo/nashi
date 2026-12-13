// SPDX-License-Identifier: Apache-2.0
// NSDecimalMultiplyByPowerOf10 of other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_nsdecimal_power_of_ten(_ r: Recorder) {
    for (i, (value, p)) in [(dec("-3.25"), Int16(4)), (dec("500"), Int16(-5)), (dec("9"), Int16(150)), (dec("9"), Int16(-200))].enumerated() {
        var number = value
        var result = Decimal(9)
        let e = NSDecimalMultiplyByPowerOf10(&result, &number, p, .plain)
        r.record("case\(i)_error", Int(e.rawValue))
        r.record("case\(i)_result", result.description)
    }
}

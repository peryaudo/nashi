// SPDX-License-Identifier: Apache-2.0
// NSDecimalPower of other bases.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_nsdecimal_power(_ r: Recorder) {
    for (i, (base, p)) in [(dec("-2"), 7), (dec("1.1"), 3), (dec("0"), 5), (dec("100"), 70)].enumerated() {
        var number = base
        var result = Decimal(9)
        let e = NSDecimalPower(&result, &number, p, .plain)
        r.record("case\(i)_error", Int(e.rawValue))
        r.record("case\(i)_result", result.description)
    }
}

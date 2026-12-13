// SPDX-License-Identifier: Apache-2.0
// radix is the base of exponent.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_constants_radix_exponent(_ r: Recorder) {
    let x = dec("1234.5")
    var v = x.significand
    for _ in 0..<abs(x.exponent) {
        v = x.exponent < 0 ? v / Decimal(Decimal.radix) : v * Decimal(Decimal.radix)
    }
    r.record("rebuilt", v.description)
}

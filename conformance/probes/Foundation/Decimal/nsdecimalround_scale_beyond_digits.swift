// SPDX-License-Identifier: Apache-2.0
// NSDecimalRound at a scale with more places than the value has.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_nsdecimalround_scale_beyond_digits(_ r: Recorder) {
    var number = dec("1.25")
    var result = Decimal(42)
    NSDecimalRound(&result, &number, 5, .up)
    r.record("result", result.description)
    r.record("exponent", result.exponent)
}

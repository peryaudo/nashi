// SPDX-License-Identifier: Apache-2.0
// NSDecimalNoScale and NSDecimalMaxSize in use.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_nsdecimal_constants_use(_ r: Recorder) {
    var number = dec("123.456789")
    var result = Decimal()
    NSDecimalRound(&result, &number, Int(NSDecimalNoScale), .up)
    r.record("unchanged", result == number)
    r.record("difference", Int(NSDecimalNoScale) - Int(NSDecimalMaxSize))
}

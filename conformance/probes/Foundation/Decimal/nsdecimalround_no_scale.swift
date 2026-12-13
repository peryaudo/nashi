// SPDX-License-Identifier: Apache-2.0
// NSDecimalRound at the scale NSDecimalNoScale (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_nsdecimalround_no_scale(_ r: Recorder) {
    var number = dec("1.25")
    var result = Decimal(42)
    NSDecimalRound(&result, &number, Int(NSDecimalNoScale), .down)
    r.record("result", result.description)
}

// SPDX-License-Identifier: Apache-2.0
// NSDecimalString with no locale (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_nsdecimalstring_nil(_ r: Recorder) {
    var a = dec("1.5")
    var b = dec("-1234567.25")
    r.record("a", NSDecimalString(&a, nil))
    r.record("b", NSDecimalString(&b, nil))
}

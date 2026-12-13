// SPDX-License-Identifier: Apache-2.0
// NSDecimalString with a German Locale (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_nsdecimalstring_de_DE(_ r: Recorder) {
    var a = dec("1.5")
    var b = dec("-1234567.25")
    r.record("a", NSDecimalString(&a, Locale(identifier: "de_DE")))
    r.record("b", NSDecimalString(&b, Locale(identifier: "de_DE")))
}

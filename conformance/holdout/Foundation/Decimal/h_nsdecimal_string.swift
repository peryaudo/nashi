// SPDX-License-Identifier: Apache-2.0
// NSDecimalString with other locales.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_nsdecimal_string(_ r: Recorder) {
    var a = dec("-0.0625")
    r.record("nil", NSDecimalString(&a, nil))
    r.record("fr_FR", NSDecimalString(&a, Locale(identifier: "fr_FR")))
    r.record("en_US", NSDecimalString(&a, Locale(identifier: "en_US")))
    r.record("dictionary", NSDecimalString(&a, ["NSDecimalSeparator": "#"]))
    r.record("empty_dictionary", NSDecimalString(&a, [String: String]()))
}

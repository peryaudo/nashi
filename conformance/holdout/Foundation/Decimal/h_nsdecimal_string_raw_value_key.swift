// SPDX-License-Identifier: Apache-2.0
// NSDecimalString with the separator key's raw String.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_nsdecimal_string_raw_value_key(_ r: Recorder) {
    var a = dec("-60.875")
    let raw = NSLocale.Key.decimalSeparator.rawValue
    r.record("alone", NSDecimalString(&a, [raw: "*"]))
    let both: [String: Any] = ["NSDecimalSeparator": "+", raw: "!"]
    r.record("both", NSDecimalString(&a, both))
}

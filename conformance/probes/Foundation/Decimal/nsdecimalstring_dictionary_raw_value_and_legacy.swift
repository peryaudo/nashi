// SPDX-License-Identifier: Apache-2.0
// NSDecimalString with the separator key's raw String and NSDecimalSeparator both present (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_nsdecimalstring_dictionary_raw_value_and_legacy(_ r: Recorder) {
    var a = dec("1.25")
    let both: [String: Any] = [NSLocale.Key.decimalSeparator.rawValue: "^", "NSDecimalSeparator": "#"]
    r.record("both", NSDecimalString(&a, both))
}

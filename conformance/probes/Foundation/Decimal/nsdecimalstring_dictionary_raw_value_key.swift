// SPDX-License-Identifier: Apache-2.0
// NSDecimalString with a dictionary keyed by the String raw value of the separator key alone (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_nsdecimalstring_dictionary_raw_value_key(_ r: Recorder) {
    var a = dec("1.25")
    let byString: [String: Any] = [NSLocale.Key.decimalSeparator.rawValue: "^"]
    r.record("string", NSDecimalString(&a, byString))
}

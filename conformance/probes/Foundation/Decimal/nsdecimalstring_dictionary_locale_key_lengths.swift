// SPDX-License-Identifier: Apache-2.0
// NSDecimalString with an empty and a two-character separator under NSLocale.Key.decimalSeparator (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_nsdecimalstring_dictionary_locale_key_lengths(_ r: Recorder) {
    var a = dec("-0.5")
    r.record("empty", NSDecimalString(&a, [NSLocale.Key.decimalSeparator: ""]))
    r.record("two", NSDecimalString(&a, [NSLocale.Key.decimalSeparator: "<>"]))
}

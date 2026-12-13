// SPDX-License-Identifier: Apache-2.0
// NSDecimalString with the NSLocale key and other separators.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_nsdecimal_string_locale_key(_ r: Recorder) {
    var a = dec("902.004")
    r.record("key", NSDecimalString(&a, [NSLocale.Key.decimalSeparator: "|"]))
    let both: [AnyHashable: Any] = [NSLocale.Key.decimalSeparator: ";", "NSDecimalSeparator": "_"]
    r.record("both", NSDecimalString(&a, both))
}

// SPDX-License-Identifier: Apache-2.0
// NSLocale.Key raw values, equality and a separator key built from one.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_locale_key_raw_value(_ r: Recorder) {
    var a = dec("-60.875")
    let built = NSLocale.Key(rawValue: NSLocale.Key.decimalSeparator.rawValue)
    r.record("raw", NSLocale.Key(rawValue: " Clave ñ ").rawValue)
    r.record("equal", built == NSLocale.Key.decimalSeparator)
    r.record("built", NSDecimalString(&a, [built: ":"]))
}

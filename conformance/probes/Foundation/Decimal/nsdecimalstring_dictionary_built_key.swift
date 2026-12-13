// SPDX-License-Identifier: Apache-2.0
// NSDecimalString with keys built by NSLocale.Key.init(rawValue:) (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_nsdecimalstring_dictionary_built_key(_ r: Recorder) {
    var a = dec("1.25")
    let separator = NSLocale.Key(rawValue: NSLocale.Key.decimalSeparator.rawValue)
    let legacy = NSLocale.Key(rawValue: "NSDecimalSeparator")
    r.record("separator", NSDecimalString(&a, [separator: "="]))
    r.record("legacy", NSDecimalString(&a, [legacy: "/"]))
}

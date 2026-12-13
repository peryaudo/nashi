// SPDX-License-Identifier: Apache-2.0
// Whether the typed key and its raw String are one dictionary key, and which value is read (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_nsdecimalstring_dictionary_typed_and_raw_value(_ r: Recorder) {
    var a = dec("1.25")
    let typed: AnyHashable = NSLocale.Key.decimalSeparator
    let string: AnyHashable = NSLocale.Key.decimalSeparator.rawValue
    var typedFirst: [AnyHashable: Any] = [:]
    typedFirst[typed] = "~"
    typedFirst[string] = "^"
    var stringFirst: [AnyHashable: Any] = [:]
    stringFirst[string] = "^"
    stringFirst[typed] = "~"
    r.record("same_key", typed == string)
    if typed == string {
        r.record("typed_first", NSDecimalString(&a, typedFirst))
        r.record("string_first", NSDecimalString(&a, stringFirst))
    }
}

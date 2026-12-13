// SPDX-License-Identifier: Apache-2.0
// NSDecimalString with the typed key, its raw String and NSDecimalSeparator assigned in turn (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_nsdecimalstring_dictionary_three_keys(_ r: Recorder) {
    var a = dec("1.25")
    var all: [AnyHashable: Any] = [:]
    all["NSDecimalSeparator"] = "#"
    all[NSLocale.Key.decimalSeparator.rawValue] = "^"
    all[NSLocale.Key.decimalSeparator] = "~"
    r.record("count", all.count)
    if all.count == 2 {
        r.record("all", NSDecimalString(&a, all))
    }
}

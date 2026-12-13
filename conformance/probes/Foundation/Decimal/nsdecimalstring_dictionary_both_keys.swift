// SPDX-License-Identifier: Apache-2.0
// NSDecimalString with a dictionary holding both separator keys, which may disagree (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_nsdecimalstring_dictionary_both_keys(_ r: Recorder) {
    var a = dec("3.75")
    let both: [AnyHashable: Any] = ["NSDecimalSeparator": "#", NSLocale.Key.decimalSeparator: "~"]
    r.record("both", NSDecimalString(&a, both))
}

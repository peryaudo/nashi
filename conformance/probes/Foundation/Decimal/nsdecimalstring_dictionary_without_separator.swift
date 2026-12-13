// SPDX-License-Identifier: Apache-2.0
// NSDecimalString with dictionaries that name no decimal separator.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_nsdecimalstring_dictionary_without_separator(_ r: Recorder) {
    var a = dec("2.75")
    r.record("empty", NSDecimalString(&a, [String: Any]()))
    r.record("other_key", NSDecimalString(&a, ["NSGroupingSeparator": "'"]))
}

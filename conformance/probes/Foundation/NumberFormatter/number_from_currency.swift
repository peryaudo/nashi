// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    r.record("withSymbol", f.number(from: "$1,234.50")?.doubleValue)
    r.record("withoutSymbol", f.number(from: "1,234.50")?.doubleValue)
    r.record("isoCode", f.number(from: "USD 1,234.50")?.doubleValue)
    r.record("otherSymbol", f.number(from: "\u{20AC}1,234.50")?.doubleValue)
}

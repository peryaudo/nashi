// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_usesGroupingSeparator_false_formats_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.usesGroupingSeparator = false
    r.record("string", f.string(from: 7654321.25))
    r.record("number", f.number(from: "$7,654,321.25")?.doubleValue)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_invalid_mixed(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("word", f.number(from: "twelve")?.doubleValue)
    r.record("trailingSymbol", f.number(from: "7#")?.doubleValue)
    r.record("twoPoints", f.number(from: "1.2.3")?.doubleValue)
    r.record("onlyPoint", f.number(from: ".")?.doubleValue)
}

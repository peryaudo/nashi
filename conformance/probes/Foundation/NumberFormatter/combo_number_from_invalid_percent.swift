// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_number_from_invalid_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    r.record("double", f.number(from: "5%%")?.doubleValue)
    r.record("word", f.number(from: "five%")?.doubleValue)
    r.record("empty", f.number(from: "")?.doubleValue)
    r.record("onlySymbol", f.number(from: "%")?.doubleValue)
}

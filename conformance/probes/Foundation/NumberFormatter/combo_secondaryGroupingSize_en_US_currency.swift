// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_secondaryGroupingSize_en_US_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.secondaryGroupingSize = 2
    r.record("string", f.string(from: 987654321.5))
    r.record("parsed", f.number(from: "$98,76,54,321.50")?.doubleValue)
}

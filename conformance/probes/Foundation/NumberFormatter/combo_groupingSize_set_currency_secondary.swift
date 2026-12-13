// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_groupingSize_set_currency_secondary(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.groupingSize = 2
    f.secondaryGroupingSize = 4
    r.record("string", f.string(from: 123456789.5))
}

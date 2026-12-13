// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_maximum_set_parse_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.maximum = 50
    r.record("inside", f.number(from: "$49.99")?.doubleValue)
    r.record("outside", f.number(from: "$50.01")?.doubleValue)
    r.record("boundary", f.number(from: "$50.00")?.doubleValue)
}

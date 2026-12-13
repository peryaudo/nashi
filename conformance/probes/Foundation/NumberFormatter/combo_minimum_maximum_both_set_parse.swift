// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_minimum_maximum_both_set_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minimum = 0
    f.maximum = 9
    r.record("parsed", ["-1", "0", "5", "9", "10"].map { f.number(from: $0)?.doubleValue })
}

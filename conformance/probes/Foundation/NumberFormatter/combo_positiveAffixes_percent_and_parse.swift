// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_positiveAffixes_percent_and_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.positivePrefix = "+"
    f.positiveSuffix = " pct"
    r.record("string", f.string(from: 0.4))
    r.record("parsed", f.number(from: "+40 pct")?.doubleValue)
}

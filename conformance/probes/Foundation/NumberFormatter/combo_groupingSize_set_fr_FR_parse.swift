// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_groupingSize_set_fr_FR_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .decimal
    f.groupingSize = 2
    let text = f.string(from: 1234567)
    r.record("string", text)
    r.record("parsed", text.flatMap { f.number(from: $0) }?.doubleValue)
}

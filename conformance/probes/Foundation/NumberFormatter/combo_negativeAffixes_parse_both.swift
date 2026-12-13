// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_negativeAffixes_parse_both(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.negativePrefix = "<"
    f.negativeSuffix = ">"
    r.record("string", f.string(from: -12.5))
    r.record("parsed", f.number(from: "<12.5>")?.doubleValue)
    r.record("positive", f.number(from: "12.5")?.doubleValue)
}

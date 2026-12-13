// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_style_ordinal_fraction_grouping(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .ordinal
    r.record("strings", [2.5, 1000000, 22].map { f.string(from: NSNumber(value: $0)) })
}

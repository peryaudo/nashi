// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_formatWidth_percent_negative_zero_pad(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.paddingCharacter = "0"
    f.formatWidth = 6
    r.record("strings", [0.05, -0.05, 1.5].map { f.string(from: NSNumber(value: $0)) })
}

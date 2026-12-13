// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_padding_beforeSuffix_percent_affixes(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .percent
    f.positivePrefix = "["
    f.negativePrefix = "(-"
    f.negativeSuffix = ")"
    f.paddingCharacter = "*"
    f.formatWidth = 14
    f.paddingPosition = .beforeSuffix
    r.record("strings", [0.5, -0.5].map { f.string(from: NSNumber(value: $0)) })
}

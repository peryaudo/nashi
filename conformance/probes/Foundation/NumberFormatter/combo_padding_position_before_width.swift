// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_padding_position_before_width(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveSuffix = " kg"
    f.paddingPosition = .beforeSuffix
    f.paddingCharacter = "_"
    f.formatWidth = 10
    r.record("string", f.string(from: 12.5))
}

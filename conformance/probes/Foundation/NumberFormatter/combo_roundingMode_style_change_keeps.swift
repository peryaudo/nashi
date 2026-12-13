// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_roundingMode_style_change_keeps(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.roundingMode = .floor
    f.numberStyle = .currency
    r.record("mode", f.roundingMode == .floor)
    r.record("string", f.string(from: 1.999))
}

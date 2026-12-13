// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_negativeFormat_set_then_digits_changed(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.negativeFormat = "<#,##0.0>"
    f.minimumFractionDigits = 3
    r.record("negative", f.string(from: -4.5))
    r.record("format", f.negativeFormat)
}

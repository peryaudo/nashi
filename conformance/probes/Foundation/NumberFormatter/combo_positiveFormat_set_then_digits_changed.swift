// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_positiveFormat_set_then_digits_changed(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveFormat = "#,##0.00"
    f.maximumFractionDigits = 4
    f.usesGroupingSeparator = false
    r.record("format", f.positiveFormat)
    r.record("string", f.string(from: 1234.56789))
}

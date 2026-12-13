// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_positiveFormat_locale_change_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveFormat = "#,##0.0"
    f.locale = Locale(identifier: "fr_FR")
    r.record("format", f.positiveFormat)
    r.record("string", f.string(from: 12345.67))
}

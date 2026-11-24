// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_plusSign_kept_after_locale_change(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveFormat = "+#,##0.##"
    f.plusSign = "plus"
    f.locale = Locale(identifier: "de_DE")
    r.record("value", f.plusSign)
}

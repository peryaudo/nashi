// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_plusSign_set_negative_format(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .decimal
    f.positiveFormat = "+#,##0.0"
    f.plusSign = "plus "
    r.record("string", f.string(from: 12.25))
    r.record("parsed", f.number(from: "plus 12,3")?.doubleValue)
}

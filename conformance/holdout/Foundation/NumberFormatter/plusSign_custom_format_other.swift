// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_plusSign_custom_format_other(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveFormat = "+#,##0.##"
    f.plusSign = "(+)"
    r.record("readBack", f.plusSign)
    r.record("string", f.string(from: 7.5))
}

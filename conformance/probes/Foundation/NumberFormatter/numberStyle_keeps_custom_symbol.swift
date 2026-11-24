// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_numberStyle_keeps_custom_symbol(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.decimalSeparator = ";"
    f.numberStyle = .decimal
    r.record("decimalSeparator", f.decimalSeparator)
    r.record("string", f.string(from: 2.5))
}

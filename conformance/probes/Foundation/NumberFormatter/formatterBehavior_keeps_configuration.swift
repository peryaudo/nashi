// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_formatterBehavior_keeps_configuration(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 1
    f.formatterBehavior = .behavior10_4
    r.record("maximumFractionDigits", f.maximumFractionDigits)
    r.record("string", f.string(from: 1234.5678))
}

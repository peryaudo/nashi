// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_numberStyle_reassign_same_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 1
    f.numberStyle = .decimal
    r.record("maximumFractionDigits", f.maximumFractionDigits)
    r.record("string", f.string(from: 1.23456789))
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_negativeFormat_minus_sign_placeholder(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minusSign = "~"
    f.negativeFormat = "#0.0-"
    r.record("string", f.string(from: -2.5))
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_negativePrefix_leaves_minus_sign(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.negativePrefix = "("
    r.record("minusSign", f.minusSign)
    r.record("negativeFormat", f.negativeFormat)
}

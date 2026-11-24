// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minusSign_updates_negative_prefix(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minusSign = "~"
    r.record("negativePrefix", f.negativePrefix)
    r.record("negativeFormat", f.negativeFormat)
}

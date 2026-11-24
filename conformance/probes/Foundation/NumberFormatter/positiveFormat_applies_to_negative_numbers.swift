// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positiveFormat_applies_to_negative_numbers(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveFormat = "0.000 'pos'"
    r.record("negativeFormat", f.negativeFormat)
    r.record("string", f.string(from: -1.5))
}

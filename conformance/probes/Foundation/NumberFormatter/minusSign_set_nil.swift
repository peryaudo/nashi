// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minusSign_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minusSign = "~"
    f.minusSign = nil
    r.record("readBack", f.minusSign)
    r.record("string", f.string(from: -42.5))
}

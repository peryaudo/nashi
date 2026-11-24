// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumIntegerDigits_negative(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minimumIntegerDigits = -3
    r.record("readBack", f.minimumIntegerDigits)
    r.record("string", f.string(from: 0.5))
}

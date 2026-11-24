// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumIntegerDigits_negative(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.maximumIntegerDigits = -1
    r.record("readBack", f.maximumIntegerDigits)
    r.record("string", f.string(from: 123))
}

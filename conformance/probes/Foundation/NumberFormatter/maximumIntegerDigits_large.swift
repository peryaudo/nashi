// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumIntegerDigits_large(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.maximumIntegerDigits = 400
    r.record("readBack", f.maximumIntegerDigits)
    r.record("count", f.string(from: 1e300)?.count)
}

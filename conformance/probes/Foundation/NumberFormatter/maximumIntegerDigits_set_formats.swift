// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumIntegerDigits_set_formats(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.maximumIntegerDigits = 3
    r.record("readBack", f.maximumIntegerDigits)
    r.record("strings", [12345, -98765, 12, 1000].map { f.string(from: NSNumber(value: $0)) })
}

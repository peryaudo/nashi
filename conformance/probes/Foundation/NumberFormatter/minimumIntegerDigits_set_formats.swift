// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumIntegerDigits_set_formats(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.minimumIntegerDigits = 5
    r.record("readBack", f.minimumIntegerDigits)
    r.record("strings", [123, -7, 1234567].map { f.string(from: NSNumber(value: $0)) })
}

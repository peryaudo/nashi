// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumIntegerDigits_set_formats_fraction(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.usesGroupingSeparator = false
    f.minimumIntegerDigits = 3
    r.record("readBack", f.minimumIntegerDigits)
    r.record("strings", [4.5, -0.75, 98765.0].map { f.string(from: NSNumber(value: $0)) })
}

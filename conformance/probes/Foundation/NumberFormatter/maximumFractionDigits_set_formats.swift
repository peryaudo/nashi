// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumFractionDigits_set_formats(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.maximumFractionDigits = 3
    r.record("readBack", f.maximumFractionDigits)
    r.record("strings", [123.456789, 0.0004, -2.5, 7.0].map { f.string(from: NSNumber(value: $0)) })
}

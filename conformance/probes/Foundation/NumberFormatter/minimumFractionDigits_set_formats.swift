// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumFractionDigits_set_formats(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.minimumFractionDigits = 5
    r.record("readBack", f.minimumFractionDigits)
    r.record("maximum", f.maximumFractionDigits)
    r.record("strings", [123.456, 7.0, -0.5].map { f.string(from: NSNumber(value: $0)) })
}

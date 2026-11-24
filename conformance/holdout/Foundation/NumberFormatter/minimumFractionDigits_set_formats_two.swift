// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumFractionDigits_set_formats_two(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minimumFractionDigits = 2
    r.record("readBack", f.minimumFractionDigits)
    r.record("maximum", f.maximumFractionDigits)
    r.record("strings", [1000.0, 0.1, -2.3456].map { f.string(from: NSNumber(value: $0)) })
}

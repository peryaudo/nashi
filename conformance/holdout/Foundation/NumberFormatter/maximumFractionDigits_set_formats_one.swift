// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumFractionDigits_set_formats_one(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 1
    r.record("readBack", f.maximumFractionDigits)
    r.record("strings", [0.25, 0.35, -9.99, 100.0].map { f.string(from: NSNumber(value: $0)) })
}

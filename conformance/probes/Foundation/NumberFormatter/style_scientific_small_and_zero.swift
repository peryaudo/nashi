// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_scientific_small_and_zero(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .scientific
    r.record("strings", [0.0, 1.0, 0.00012, 1e21, -5.5e-7].map { f.string(from: NSNumber(value: $0)) })
}

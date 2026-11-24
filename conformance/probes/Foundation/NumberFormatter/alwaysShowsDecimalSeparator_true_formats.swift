// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_alwaysShowsDecimalSeparator_true_formats(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.alwaysShowsDecimalSeparator = true
    r.record("readBack", f.alwaysShowsDecimalSeparator)
    r.record("strings", [42.0, 42.5, 0.0, -7.0].map { f.string(from: NSNumber(value: $0)) })
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_alwaysShowsDecimalSeparator_true_formats_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .decimal
    f.alwaysShowsDecimalSeparator = true
    r.record("strings", [1234.0, 0.5, -99.0].map { f.string(from: NSNumber(value: $0)) })
}

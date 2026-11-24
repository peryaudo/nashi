// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_alwaysShowsDecimalSeparator_no_fraction_digits(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 0
    f.alwaysShowsDecimalSeparator = true
    r.record("string", f.string(from: 42.75))
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_alwaysShowsDecimalSeparator_custom_separator(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.decimalSeparator = ";"
    f.alwaysShowsDecimalSeparator = true
    r.record("string", f.string(from: 1234))
}

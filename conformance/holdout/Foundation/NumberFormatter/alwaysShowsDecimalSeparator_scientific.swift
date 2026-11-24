// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_alwaysShowsDecimalSeparator_scientific(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .scientific
    f.alwaysShowsDecimalSeparator = true
    r.record("string", f.string(from: 1000))
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_alwaysShowsDecimalSeparator_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.alwaysShowsDecimalSeparator = true
    r.record("withSeparator", f.number(from: "42.")?.doubleValue)
    r.record("without", f.number(from: "42")?.doubleValue)
}

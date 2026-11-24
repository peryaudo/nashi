// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positiveFormat_percent_pattern(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.positiveFormat = "#0.0%"
    r.record("string", f.string(from: 0.256))
    r.record("number", f.number(from: "25.6%")?.doubleValue)
}

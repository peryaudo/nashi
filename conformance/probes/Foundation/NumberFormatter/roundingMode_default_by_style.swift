// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingMode_default_by_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    var modes: [UInt] = []
    for style in [NumberFormatter.Style.decimal, .currency, .percent, .scientific] {
        f.numberStyle = style
        modes.append(f.roundingMode.rawValue)
    }
    r.record("rawValues", modes)
}

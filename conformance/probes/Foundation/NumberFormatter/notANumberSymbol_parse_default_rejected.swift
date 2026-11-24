// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_notANumberSymbol_parse_default_rejected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.notANumberSymbol = "invalid"
    r.record("custom", f.number(from: "invalid")?.doubleValue)
    r.record("default", f.number(from: "NaN")?.doubleValue)
}

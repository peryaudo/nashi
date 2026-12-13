// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_multiplier_set_parse_decimal_negative(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.multiplier = 4
    r.record("string", f.string(from: -2.25))
    r.record("number", f.number(from: "-10")?.doubleValue)
}

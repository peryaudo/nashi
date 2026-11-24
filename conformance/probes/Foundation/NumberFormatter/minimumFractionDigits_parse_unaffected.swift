// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumFractionDigits_parse_unaffected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minimumFractionDigits = 3
    r.record("number", f.number(from: "2.5")?.doubleValue)
    r.record("integer", f.number(from: "2")?.doubleValue)
}

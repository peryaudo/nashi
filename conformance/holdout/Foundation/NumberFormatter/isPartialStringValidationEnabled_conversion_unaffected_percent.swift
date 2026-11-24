// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_isPartialStringValidationEnabled_conversion_unaffected_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.isPartialStringValidationEnabled = true
    r.record("value", f.isPartialStringValidationEnabled)
    r.record("string", f.string(from: 0.5))
    r.record("partial", f.number(from: "5")?.doubleValue)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_isPartialStringValidationEnabled_conversion_unaffected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.isPartialStringValidationEnabled = true
    r.record("string", f.string(from: 1234.5))
    r.record("number", f.number(from: "1,234.5")?.doubleValue)
    r.record("partial", f.number(from: "1,")?.doubleValue)
}

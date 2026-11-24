// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_isPartialStringValidationEnabled_survives_style_change(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.isPartialStringValidationEnabled = true
    f.numberStyle = .currency
    r.record("value", f.isPartialStringValidationEnabled)
}

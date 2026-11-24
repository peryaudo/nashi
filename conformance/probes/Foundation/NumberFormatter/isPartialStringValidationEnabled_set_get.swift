// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_isPartialStringValidationEnabled_set_get(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.isPartialStringValidationEnabled = true
    r.record("afterTrue", f.isPartialStringValidationEnabled)
    f.isPartialStringValidationEnabled = false
    r.record("afterFalse", f.isPartialStringValidationEnabled)
}

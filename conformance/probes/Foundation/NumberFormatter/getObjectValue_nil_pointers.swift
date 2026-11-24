// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_getObjectValue_nil_pointers(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    var outcome = "returned"
    do {
        try f.getObjectValue(nil, for: "12", range: nil)
    } catch {
        outcome = "threw"
    }
    r.record("outcome", outcome)
}

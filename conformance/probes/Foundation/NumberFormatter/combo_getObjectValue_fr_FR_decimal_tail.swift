// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_getObjectValue_fr_FR_decimal_tail(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .decimal
    var object: AnyObject?
    var range = NSRange(location: 1, length: 6)
    var outcome = "returned"
    do {
        try f.getObjectValue(&object, for: "=12,75 kg", range: &range)
    } catch {
        outcome = "threw"
    }
    r.record("outcome", outcome)
    r.record("number", (object as? NSNumber)?.doubleValue)
    r.record("range", [range.location, range.length])
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_getObjectValue_subrange_middle_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    var object: AnyObject?
    var range = NSRange(location: 4, length: 3)
    var outcome = "returned"
    do {
        try f.getObjectValue(&object, for: "was 40% off", range: &range)
    } catch {
        outcome = "threw"
    }
    r.record("outcome", outcome)
    r.record("number", (object as? NSNumber)?.doubleValue)
    r.record("range", [range.location, range.length])
}

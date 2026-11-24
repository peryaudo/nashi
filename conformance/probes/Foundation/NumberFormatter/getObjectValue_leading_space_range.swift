// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_getObjectValue_leading_space_range(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    var object: AnyObject?
    var range = NSRange(location: 0, length: 6)
    var outcome = "returned"
    do {
        try f.getObjectValue(&object, for: "  42  ", range: &range)
    } catch {
        outcome = "threw"
    }
    r.record("outcome", outcome)
    r.record("number", (object as? NSNumber)?.doubleValue)
    r.record("range", [range.location, range.length])
}

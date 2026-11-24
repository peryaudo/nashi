// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_getObjectValue_subrange(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    var object: AnyObject?
    var range = NSRange(location: 3, length: 4)
    var outcome = "returned"
    do {
        try f.getObjectValue(&object, for: "abc12.5xyz", range: &range)
    } catch {
        outcome = "threw"
    }
    r.record("outcome", outcome)
    r.record("number", (object as? NSNumber)?.doubleValue)
    r.record("range", [range.location, range.length])
}

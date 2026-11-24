// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_allowsFloats_false_get_object_value(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.allowsFloats = false
    var object: AnyObject?
    var range = NSRange(location: 0, length: 3)
    var outcome = "returned"
    do {
        try f.getObjectValue(&object, for: "2.5", range: &range)
    } catch {
        outcome = "threw"
    }
    r.record("outcome", outcome)
    r.record("number", (object as? NSNumber)?.doubleValue)
    r.record("range", [range.location, range.length])
}

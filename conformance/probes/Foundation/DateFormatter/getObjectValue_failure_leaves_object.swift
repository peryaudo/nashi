// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_getObjectValue_failure_leaves_object(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "yyyy-MM-dd"
    let text = "not a date"
    // The out-parameter holds a marker object before the call, so that "left as it was" and
    // "set to nil" give different records.
    let marker = NSObject()
    var object: AnyObject? = marker
    var range = NSRange(location: 0, length: (text as NSString).length)
    var outcome = "returned"
    do {
        try f.getObjectValue(&object, for: text, range: &range)
    } catch {
        outcome = "threw"
    }
    r.record("outcome", outcome)
    r.record("objectIsMarker", object === marker)
    r.record("objectIsNil", object == nil)
}

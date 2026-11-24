// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_getObjectValue_subrange_in(_ r: Recorder) {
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
    let text = "on 2001-01-02 at noon"
    var object: AnyObject?
    var range = NSRange(location: 3, length: 10)
    var outcome = "returned"
    var domain: String?
    var code: Int?
    do {
        try f.getObjectValue(&object, for: text, range: &range)
    } catch {
        outcome = "threw"
        domain = (error as NSError).domain
        code = (error as NSError).code
    }
    r.record("outcome", outcome)
    r.record("date", (object as? NSDate)?.timeIntervalSinceReferenceDate)
    r.record("range", [range.location, range.length])
}

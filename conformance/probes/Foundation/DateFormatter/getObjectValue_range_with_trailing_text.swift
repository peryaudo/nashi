// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_getObjectValue_range_with_trailing_text(_ r: Recorder) {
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
    let text = "2001-01-02 and more"
    var object: AnyObject?
    var range = NSRange(location: 0, length: (text as NSString).length)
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

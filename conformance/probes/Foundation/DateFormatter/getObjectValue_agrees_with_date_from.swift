// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_getObjectValue_agrees_with_date_from(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "Asia/Tokyo")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "yyyy-MM-dd HH:mm"
    let text = "2010-07-04 15:30"
    var object: AnyObject?
    var range = NSRange(location: 0, length: (text as NSString).length)
    try? f.getObjectValue(&object, for: text, range: &range)
    let viaPointer = (object as? NSDate)?.timeIntervalSinceReferenceDate
    let viaMethod = f.date(from: text)?.timeIntervalSinceReferenceDate
    r.record("bothParsed", viaPointer != nil && viaMethod != nil)
    r.record("equal", viaPointer == viaMethod)
}

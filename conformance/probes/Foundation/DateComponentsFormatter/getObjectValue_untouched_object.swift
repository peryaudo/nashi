// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_getObjectValue_untouched_object(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    let marker: NSString = "marker"
    var object: AnyObject? = marker
    let result = f.getObjectValue(&object, for: "1h 10m", errorDescription: nil)
    r.record("result", result)
    r.record("unchanged", object === marker)
    r.record("isNil", object == nil)
}

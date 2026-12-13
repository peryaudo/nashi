// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_getObjectValue_empty(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour, .minute]
    var object: AnyObject?
    var message: NSString?
    let result = f.getObjectValue(&object, for: "", errorDescription: &message)
    r.record("result", result)
    r.record("objectIsNil", object == nil)
    r.record("error", message.map { $0 as String })
}

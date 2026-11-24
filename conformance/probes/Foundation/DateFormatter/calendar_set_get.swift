// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_calendar_set_get(_ r: Recorder) {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US")
    var hebrew = Calendar(identifier: .hebrew)
    hebrew.locale = Locale(identifier: "en_US")
    hebrew.timeZone = TimeZone(identifier: "UTC")!
    f.calendar = hebrew
    f.timeZone = TimeZone(identifier: "UTC")!
    r.record("isHebrew", f.calendar?.identifier == .hebrew)
    r.record("equalsAssigned", f.calendar == hebrew)
}

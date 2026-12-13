// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_date_weekday_only(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let c = DateComponents(calendar: cal, weekday: 3)
    r.record("interval", c.date?.timeIntervalSinceReferenceDate)
}

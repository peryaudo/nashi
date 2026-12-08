// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_description_utc_timeZone_text(_ r: Recorder) {
    let utc = TimeZone(identifier: "UTC")!
    let gmt = TimeZone(identifier: "GMT")!
    r.record("utcIdentifier", utc.identifier)
    r.record("utcDescription", utc.description)
    r.record("gmtIdentifier", gmt.identifier)
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = gmt
    cal.locale = Locale(identifier: "en_US")
    r.record("gmtCalendarDescription", cal.description)
}

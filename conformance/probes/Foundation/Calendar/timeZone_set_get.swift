// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_timeZone_set_get(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    cal.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    r.record("identifier", cal.timeZone.identifier)
}

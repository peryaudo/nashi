// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_description_calendar_and_time_zone(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let c = DateComponents(calendar: cal, timeZone: TimeZone(identifier: "GMT")!, year: 2024)
    r.record("description", c.description)
}

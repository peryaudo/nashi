// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_valid_with_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let n = NSDateComponents()
    n.calendar = cal
    n.year = 2023; n.month = 2; n.day = 29
    r.record("y2023", n.isValidDate)
    n.year = 2024
    r.record("y2024", n.isValidDate)
    r.record("inCalendar", n.isValidDate(in: cal))
    n.nanosecond = 1_000_000_000
    r.record("nano1e9", n.isValidDate)
}

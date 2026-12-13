// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_valid_in_calendar_argument(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let n = NSDateComponents()
    n.year = 2024; n.month = 2; n.day = 30
    r.record("feb30", n.isValidDate(in: cal))
    n.day = 29
    r.record("feb29", n.isValidDate(in: cal))
}

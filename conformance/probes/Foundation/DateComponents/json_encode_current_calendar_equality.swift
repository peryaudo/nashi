// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_json_encode_current_calendar_equality(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    r.record("fixtureEqualsCurrent", cal == Calendar.current)
    var modified = cal
    modified.firstWeekday = 3
    r.record("modifiedEqualsCurrent", modified == Calendar.current)
    r.record("currentIdentifierIsGregorian", Calendar.current.identifier == .gregorian)
}

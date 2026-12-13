// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_unit_option_set_other_members(_ r: Recorder) {
    let u: NSCalendar.Unit = [.weekOfYear, .nanosecond, .timeZone]
    r.record("raw", u.rawValue)
    r.record("containsNanosecond", u.contains(.nanosecond))
    r.record("containsMonth", u.contains(.month))
    r.record("minusTimeZone", u.subtracting(.timeZone).rawValue)
    r.record("fromRawEqual", NSCalendar.Unit(rawValue: u.rawValue) == u)
}

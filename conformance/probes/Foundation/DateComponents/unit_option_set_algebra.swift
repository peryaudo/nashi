// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_unit_option_set_algebra(_ r: Recorder) {
    let both: NSCalendar.Unit = [.year, .month]
    r.record("raw", both.rawValue)
    r.record("contains", both.contains(.month))
    r.record("notContains", both.contains(.day))
    r.record("fromRaw", NSCalendar.Unit(rawValue: NSCalendar.Unit.day.rawValue) == .day)
    r.record("empty", NSCalendar.Unit([]).rawValue)
}

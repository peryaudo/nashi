// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_mirror_child_values(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    cal.locale = Locale(identifier: "ja_JP")
    cal.firstWeekday = 3
    cal.minimumDaysInFirstWeek = 5
    var integers: [String: Int] = [:]
    var kinds: [String: String] = [:]
    for child in Mirror(reflecting: cal).children {
        let label = child.label ?? "<nil>"
        if let number = child.value as? Int {
            integers[label] = number
            kinds[label] = "Int"
        } else if child.value is Calendar.Identifier {
            kinds[label] = "Calendar.Identifier"
        } else if child.value is TimeZone {
            kinds[label] = "TimeZone"
        } else if child.value is Locale {
            kinds[label] = "Locale"
        } else if child.value is String {
            kinds[label] = "String"
        } else {
            kinds[label] = "other"
        }
    }
    r.record("integers", integers)
    r.record("kinds", kinds)
}

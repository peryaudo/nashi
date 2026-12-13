// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_json_encode_current_calendar_equality(_ r: Recorder) {
    let base = Calendar.current
    var same = Calendar(identifier: base.identifier)
    same.locale = base.locale
    same.timeZone = base.timeZone
    same.firstWeekday = base.firstWeekday
    same.minimumDaysInFirstWeek = base.minimumDaysInFirstWeek
    r.record("configuredEqualsCurrent", same == base)
    var modified = same
    modified.firstWeekday = base.firstWeekday == 3 ? 4 : 3
    r.record("modifiedEqualsConfigured", modified == same)
    r.record("modifiedEqualsCurrent", modified == base)
    var copy = base
    copy.firstWeekday = modified.firstWeekday
    r.record("copyOfCurrentModifiedEqualsModified", copy == modified)
    let a = DateComponents(calendar: same, year: 2024)
    let b = DateComponents(calendar: modified, year: 2024)
    r.record("componentsEqualConfigured", a == DateComponents(calendar: same, year: 2024))
    r.record("componentsEqualModified", a == b)
}

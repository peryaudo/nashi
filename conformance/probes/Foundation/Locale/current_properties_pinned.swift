// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_current_properties_pinned(_ r: Recorder) {
    for (n, l) in [("current", Locale.current), ("autoupdating", Locale.autoupdatingCurrent)] {
        r.record(n + ".language", l.language.minimalIdentifier)
        r.record(n + ".region", l.region?.identifier)
        r.record(n + ".calendar", "\(l.calendar.identifier)")
        r.record(n + ".currency", l.currency?.identifier)
        r.record(n + ".measurementSystem", l.measurementSystem.identifier)
        r.record(n + ".hourCycle", "\(l.hourCycle)")
        r.record(n + ".firstDayOfWeek", "\(l.firstDayOfWeek)")
        r.record(n + ".timeZone", l.timeZone?.identifier)
        r.record(n + ".decimalSeparator", l.decimalSeparator)
    }
}

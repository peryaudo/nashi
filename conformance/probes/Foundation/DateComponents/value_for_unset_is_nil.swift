// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_value_for_unset_is_nil(_ r: Recorder) {
    let c = DateComponents()
    let comps: [Calendar.Component] = [.era, .year, .month, .day, .hour, .minute, .second, .nanosecond, .weekday, .weekdayOrdinal, .quarter, .weekOfMonth, .weekOfYear, .yearForWeekOfYear, .dayOfYear]
    r.record("values", comps.map { c.value(for: $0).map { String($0) } ?? "nil" }.joined(separator: ","))
}

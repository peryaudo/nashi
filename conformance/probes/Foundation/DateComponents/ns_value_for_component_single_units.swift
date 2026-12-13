// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_value_for_component_single_units(_ r: Recorder) {
    let n = NSDateComponents()
    n.year = 2024; n.month = 3; n.day = 10; n.hour = 4; n.nanosecond = 5; n.weekday = 1
    let units: [NSCalendar.Unit] = [.year, .month, .day, .hour, .minute, .nanosecond, .weekday, .era, .quarter, .weekOfYear]
    r.record("values", units.map { String(n.value(forComponent: $0)) }.joined(separator: ","))
}

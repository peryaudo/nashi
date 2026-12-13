// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_value_for_component_other_values(_ r: Recorder) {
    let n = NSDateComponents()
    n.weekday = 5; n.quarter = 4; n.yearForWeekOfYear = 1999
    r.record("weekday", n.value(forComponent: .weekday))
    r.record("quarter", n.value(forComponent: .quarter))
    r.record("yearForWeekOfYear", n.value(forComponent: .yearForWeekOfYear))
    r.record("second", n.value(forComponent: .second))
}

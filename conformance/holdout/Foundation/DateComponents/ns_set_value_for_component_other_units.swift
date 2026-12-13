// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_set_value_for_component_other_units(_ r: Recorder) {
    let n = NSDateComponents()
    n.setValue(6, forComponent: .weekday)
    n.setValue(250, forComponent: .nanosecond)
    n.setValue(33, forComponent: .dayOfYear)
    r.record("weekday", n.weekday)
    r.record("nanosecond", n.nanosecond)
    r.record("dayOfYear", n.dayOfYear)
    r.record("monthUnset", n.month == NSDateComponentUndefined)
}

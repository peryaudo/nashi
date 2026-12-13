// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_value_for_some_components(_ r: Recorder) {
    var c = DateComponents(year: 7, weekday: 3)
    c.dayOfYear = 11
    r.record("year", c.value(for: .year))
    r.record("weekday", c.value(for: .weekday))
    r.record("dayOfYear", c.value(for: .dayOfYear))
    r.record("hour", c.value(for: .hour))
}

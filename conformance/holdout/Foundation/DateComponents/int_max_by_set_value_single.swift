// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_int_max_by_set_value_single(_ r: Recorder) {
    var c = DateComponents(month: 4)
    c.setValue(Int.max, for: .month)
    r.record("month", c.month)
    c.setValue(Int.max - 1, for: .day)
    r.record("day", c.day)
}

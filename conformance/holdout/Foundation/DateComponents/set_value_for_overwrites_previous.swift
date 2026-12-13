// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_set_value_for_overwrites_previous(_ r: Recorder) {
    var c = DateComponents(day: 3)
    c.setValue(9, for: .day)
    r.record("day", c.day)
    r.record("valueDay", c.value(for: .day))
}

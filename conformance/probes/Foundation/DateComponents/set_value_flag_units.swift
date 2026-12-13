// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_set_value_flag_units(_ r: Recorder) {
    var c = DateComponents()
    r.record("unsetLeap", c.value(for: .isLeapMonth))
    r.record("unsetRepeated", c.value(for: .isRepeatedDay))
    for (i, v) in [-1, 0, 1, 2, Int.max].enumerated() {
        var d = DateComponents()
        d.setValue(v, for: .isLeapMonth)
        d.setValue(v, for: .isRepeatedDay)
        r.record("leapProp\(i)", d.isLeapMonth)
        r.record("repProp\(i)", d.isRepeatedDay)
        r.record("leapValue\(i)", d.value(for: .isLeapMonth))
        r.record("repValue\(i)", d.value(for: .isRepeatedDay))
    }
    c.isLeapMonth = false
    c.isRepeatedDay = true
    r.record("falseLeapValue", c.value(for: .isLeapMonth))
    r.record("trueRepValue", c.value(for: .isRepeatedDay))
    c.setValue(nil, for: .isLeapMonth)
    r.record("clearedLeap", c.isLeapMonth)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_set_value_for_component_flag_units(_ r: Recorder) {
    for (i, v) in [-1, 0, 1, 2, Int.max].enumerated() {
        let n = NSDateComponents()
        n.setValue(v, forComponent: .isLeapMonth)
        n.setValue(v, forComponent: .isRepeatedDay)
        r.record("leapProp\(i)", n.isLeapMonth)
        r.record("repProp\(i)", n.isRepeatedDay)
        r.record("leapValue\(i)", n.value(forComponent: .isLeapMonth))
        r.record("repValue\(i)", n.value(forComponent: .isRepeatedDay))
        let b = n as DateComponents
        r.record("leapBridged\(i)", b.isLeapMonth)
        r.record("repBridged\(i)", b.isRepeatedDay)
    }
}

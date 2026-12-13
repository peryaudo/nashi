// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_value_for_component_flags_unset_and_false(_ r: Recorder) {
    let u = NSDateComponents()
    r.record("unsetLeap", u.value(forComponent: .isLeapMonth))
    r.record("unsetRepeated", u.value(forComponent: .isRepeatedDay))
    let f = NSDateComponents()
    f.isLeapMonth = false
    f.isRepeatedDay = false
    r.record("falseLeap", f.value(forComponent: .isLeapMonth))
    r.record("falseRepeated", f.value(forComponent: .isRepeatedDay))
    let t = NSDateComponents()
    t.isRepeatedDay = true
    r.record("trueRepeated", t.value(forComponent: .isRepeatedDay))
}

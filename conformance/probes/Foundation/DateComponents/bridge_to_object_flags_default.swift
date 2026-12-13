// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_bridge_to_object_flags_default(_ r: Recorder) {
    let n = DateComponents(year: 1) as NSDateComponents
    r.record("leap", n.isLeapMonth)
    r.record("repeated", n.isRepeatedDay)
    var d = DateComponents(year: 1)
    d.isLeapMonth = true
    r.record("leapTrue", (d as NSDateComponents).isLeapMonth)
}

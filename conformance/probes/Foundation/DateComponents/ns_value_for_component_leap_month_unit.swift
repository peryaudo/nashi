// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_value_for_component_leap_month_unit(_ r: Recorder) {
    let n = NSDateComponents()
    n.isLeapMonth = true
    r.record("leap", n.value(forComponent: .isLeapMonth))
}

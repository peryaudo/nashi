// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_value_for_component_union_of_units(_ r: Recorder) {
    let n = NSDateComponents()
    n.year = 2024; n.month = 3
    r.record("union", n.value(forComponent: [.year, .month]))
}

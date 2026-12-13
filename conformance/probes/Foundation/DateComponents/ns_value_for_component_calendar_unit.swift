// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_value_for_component_calendar_unit(_ r: Recorder) {
    let n = NSDateComponents()
    n.year = 2024
    r.record("calendar", n.value(forComponent: .calendar))
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_set_value_for_component_time_zone_unit(_ r: Recorder) {
    let n = NSDateComponents()
    n.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    n.setValue(5, forComponent: .timeZone)
    r.record("zoneAfterSet", n.timeZone?.identifier)
    r.record("valueAfterSet", n.value(forComponent: .timeZone))
    let m = NSDateComponents()
    m.setValue(5, forComponent: .timeZone)
    r.record("zoneOnFresh", m.timeZone?.identifier)
    r.record("yearUntouched", m.year)
}

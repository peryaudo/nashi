// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_timezone_unknown_zone_in_components(_ r: Recorder) {
    let n = NSDateComponents()
    n.timeZone = TimeZone(identifier: "Nowhere/Land")
    r.record("zoneNil", n.timeZone == nil)
    n.timeZone = TimeZone(identifier: "US/Pacific")
    r.record("alias", n.timeZone?.identifier)
}

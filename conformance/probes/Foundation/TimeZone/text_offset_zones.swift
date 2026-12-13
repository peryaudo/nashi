// SPDX-License-Identifier: Apache-2.0
// U22.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_text_offset_zones(_ r: Recorder) {
    let zones: [(String, TimeZone)] = [
        ("west", TimeZone(secondsFromGMT: -18000)!),
        ("oneSecond", TimeZone(secondsFromGMT: 3601)!),
        ("identifier0530", TimeZone(identifier: "GMT+0530")!),
    ]
    for (label, zone) in zones {
        r.record("\(label).description", zone.description)
        r.record("\(label).debugDescription", zone.debugDescription)
        r.record("\(label).describing", String(describing: zone))
        r.record("\(label).reflecting", String(reflecting: zone))
        r.record("\(label).interpolated", "\(zone)")
    }
}

// SPDX-License-Identifier: Apache-2.0
// U22.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_text_zero_zones(_ r: Recorder) {
    let zones: [(String, TimeZone)] = [
        ("gmt", TimeZone(identifier: "GMT")!),
        ("utc", TimeZone(identifier: "UTC")!),
        ("static", .gmt),
        ("seconds0", TimeZone(secondsFromGMT: 0)!),
    ]
    for (label, zone) in zones {
        r.record("\(label).description", zone.description)
        r.record("\(label).debugDescription", zone.debugDescription)
        r.record("\(label).describing", String(describing: zone))
        r.record("\(label).reflecting", String(reflecting: zone))
        r.record("\(label).interpolated", "\(zone)")
    }
}

// SPDX-License-Identifier: Apache-2.0
// U22.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_text_named_zones(_ r: Recorder) {
    let zones: [(String, TimeZone)] = [
        ("tokyo", TimeZone(identifier: "Asia/Tokyo")!),
        ("newYork", TimeZone(identifier: "America/New_York")!),
        ("pst", TimeZone(identifier: "PST")!),
    ]
    for (label, zone) in zones {
        r.record("\(label).description", zone.description)
        r.record("\(label).debugDescription", zone.debugDescription)
        r.record("\(label).describing", String(describing: zone))
        r.record("\(label).reflecting", String(reflecting: zone))
        r.record("\(label).interpolated", "\(zone)")
    }
}

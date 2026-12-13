// SPDX-License-Identifier: Apache-2.0
// U29 and U30 together.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_json_round_trip(_ r: Recorder) {
    for identifier in ["America/New_York", "GMT+0530", "UTC"] {
        let zone = TimeZone(identifier: identifier)!
        let data = try! JSONEncoder().encode(zone)
        let back = try! JSONDecoder().decode(TimeZone.self, from: data)
        r.record("\(identifier).identifier", back.identifier)
        r.record("\(identifier).equal", back == zone)
    }
}

// SPDX-License-Identifier: Apache-2.0
// U34.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_bridge_value_to_class(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    let zone = TimeZone(identifier: "Asia/Tokyo")!
    let object = zone as NSTimeZone
    r.record("name", object.name)
    r.record("offset", object.secondsFromGMT(for: j))
    r.record("isKind", object.isKind(of: NSTimeZone.self))
    r.record("back", (object as TimeZone) == zone)
}

// SPDX-License-Identifier: Apache-2.0
// U34.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_bridge_class_to_value(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    let value = NSTimeZone(name: "Asia/Tokyo")! as TimeZone
    r.record("identifier", value.identifier)
    r.record("offset", value.secondsFromGMT(for: j))
    r.record("equalsNamed", value == TimeZone(identifier: "Asia/Tokyo")!)
}

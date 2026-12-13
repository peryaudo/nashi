// SPDX-License-Identifier: Apache-2.0
// U5: init(name:data:) without data.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_name_data_nil(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    let zone = NSTimeZone(name: "Asia/Tokyo", data: nil)
    r.record("name", zone?.name)
    r.record("offset", zone?.secondsFromGMT(for: j))
}

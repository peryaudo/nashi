// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_negative_offset_with_seconds(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(secondsFromGMT: -3723)!
    let date = Date(timeIntervalSinceReferenceDate: 487526400)  // 2016-06-13T16:00:00Z
    r.record("zoneOffset", f.timeZone.secondsFromGMT(for: date))
    r.record("text", f.string(from: date))
}

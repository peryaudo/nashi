// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_change_applies_to_next_string(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    let date = Date(timeIntervalSinceReferenceDate: 487526400)
    f.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    r.record("before", f.string(from: date))
    f.timeZone = TimeZone(identifier: "America/New_York")!
    r.record("after", f.string(from: date))
}

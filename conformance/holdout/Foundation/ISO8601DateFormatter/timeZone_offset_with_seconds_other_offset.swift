// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe timeZone_offset_with_seconds, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_offset_with_seconds_other_offset(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(secondsFromGMT: 45296)!
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 594635415)))  // 2019-11-05T08:30:15Z
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_zero_offset_named_zone(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Europe/London")!
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 474552000)))  // 2016-01-15T12:00:00Z
}

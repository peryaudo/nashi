// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withFullDate_matches_listed_parts(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    f.formatOptions = [.withYear, .withMonth, .withDay]
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 487526400)))  // 2016-06-13T16:00:00Z
}

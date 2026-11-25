// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_used_for_parse_without_zone(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    f.formatOptions = [.withFullDate, .withTime, .withDashSeparatorInDate, .withColonSeparatorInTime]
    r.record("date", f.date(from: "2016-06-14T01:00:00")?.timeIntervalSinceReferenceDate)
}

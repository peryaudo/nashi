// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_time_only_with_zone(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withFullTime, .withColonSeparatorInTime, .withColonSeparatorInTimeZone]
    r.record("date", f.date(from: "01:00:00+09:00")?.timeIntervalSinceReferenceDate)
}

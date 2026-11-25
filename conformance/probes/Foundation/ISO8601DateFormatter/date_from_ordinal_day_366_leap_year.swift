// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_ordinal_day_366_leap_year(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withDay, .withDashSeparatorInDate]
    r.record("date", f.date(from: "2016-366")?.timeIntervalSinceReferenceDate)
}

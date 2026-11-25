// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_week_without_weekday(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDashSeparatorInDate]
    r.record("date", f.date(from: "2016-W24")?.timeIntervalSinceReferenceDate)
}

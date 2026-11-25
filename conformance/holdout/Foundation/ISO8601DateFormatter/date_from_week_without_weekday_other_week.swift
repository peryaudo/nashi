// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe date_from_week_without_weekday, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_week_without_weekday_other_week(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDashSeparatorInDate]
    r.record("date", f.date(from: "2019-W45")?.timeIntervalSinceReferenceDate)
}

// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe date_from_week_one_of_week_year, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_week_one_of_other_week_year(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    r.record("date", f.date(from: "2020-W01-01")?.timeIntervalSinceReferenceDate)
}

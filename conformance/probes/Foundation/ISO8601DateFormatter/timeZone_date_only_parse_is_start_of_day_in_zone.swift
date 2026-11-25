// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_date_only_parse_is_start_of_day_in_zone(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    f.formatOptions = [.withFullDate, .withDashSeparatorInDate]
    r.record("date", f.date(from: "2016-06-13")?.timeIntervalSinceReferenceDate)
}

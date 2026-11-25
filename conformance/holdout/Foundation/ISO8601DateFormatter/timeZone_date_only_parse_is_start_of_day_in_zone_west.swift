// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe timeZone_date_only_parse_is_start_of_day_in_zone, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_date_only_parse_is_start_of_day_in_zone_west(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "America/Phoenix")!
    f.formatOptions = [.withFullDate, .withDashSeparatorInDate]
    r.record("date", f.date(from: "2019-11-05")?.timeIntervalSinceReferenceDate)
}

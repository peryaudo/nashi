// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe timeZone_used_for_parse_without_zone, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_used_for_parse_without_zone_west(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "America/Phoenix")!
    f.formatOptions = [.withFullDate, .withTime, .withDashSeparatorInDate, .withColonSeparatorInTime]
    r.record("date", f.date(from: "2019-11-05T01:30:15")?.timeIntervalSinceReferenceDate)
}

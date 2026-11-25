// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe date_from_daylight_overlap_without_zone, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_daylight_overlap_without_zone_europe(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Europe/Berlin")!
    f.formatOptions = [.withFullDate, .withTime, .withDashSeparatorInDate, .withColonSeparatorInTime]
    r.record("date", f.date(from: "2019-10-27T02:30:00")?.timeIntervalSinceReferenceDate)
}

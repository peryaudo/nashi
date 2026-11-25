// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe classString_matches_configured_formatter, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_classString_matches_configured_formatter_other_settings(_ r: Recorder) {
    let zone = TimeZone(identifier: "Asia/Kolkata")!
    let options: ISO8601DateFormatter.Options = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    let date = Date(timeIntervalSinceReferenceDate: 594635415)
    let f = ISO8601DateFormatter()
    f.timeZone = zone
    f.formatOptions = options
    r.record("instance", f.string(from: date))
    r.record("type", ISO8601DateFormatter.string(from: date, timeZone: zone, formatOptions: options))
}

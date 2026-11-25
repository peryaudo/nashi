// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_round_trips_week_date(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    let date = Date(timeIntervalSinceReferenceDate: 487641600)
    let text = f.string(from: date)
    r.record("text", text)
    r.record("back", f.date(from: text)?.timeIntervalSinceReferenceDate)
}

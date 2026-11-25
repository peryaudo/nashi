// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_round_trips_through_date_from(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    let date = Date(timeIntervalSinceReferenceDate: 487526400)
    let text = f.string(from: date)
    r.record("text", text)
    r.record("back", f.date(from: text)?.timeIntervalSinceReferenceDate)
}

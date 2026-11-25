// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe string_from_round_trips_through_date_from, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_round_trips_through_date_from_other_zone(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "America/New_York")!
    let date = Date(timeIntervalSinceReferenceDate: 594635415)
    let text = f.string(from: date)
    r.record("text", text)
    r.record("back", f.date(from: text)?.timeIntervalSinceReferenceDate)
}

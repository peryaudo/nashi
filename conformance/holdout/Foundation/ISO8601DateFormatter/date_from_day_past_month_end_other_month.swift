// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe date_from_day_past_month_end, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_day_past_month_end_other_month(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("date", f.date(from: "2019-06-31T08:30:15Z")?.timeIntervalSinceReferenceDate)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_february_29_leap_year(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("date", f.date(from: "2016-02-29T16:00:00Z")?.timeIntervalSinceReferenceDate)
}

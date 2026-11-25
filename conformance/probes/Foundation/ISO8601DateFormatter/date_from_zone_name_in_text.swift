// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_zone_name_in_text(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("gmt", f.date(from: "2016-06-13T16:00:00GMT")?.timeIntervalSinceReferenceDate)
    r.record("utc", f.date(from: "2016-06-13T16:00:00UTC")?.timeIntervalSinceReferenceDate)
}

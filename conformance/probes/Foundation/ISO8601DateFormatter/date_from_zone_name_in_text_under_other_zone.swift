// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_zone_name_in_text_under_other_zone(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    r.record("date", f.date(from: "2016-06-13T16:00:00GMT")?.timeIntervalSinceReferenceDate)
}

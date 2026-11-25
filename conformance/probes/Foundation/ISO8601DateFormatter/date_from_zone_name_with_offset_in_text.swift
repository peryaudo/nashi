// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_zone_name_with_offset_in_text(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("date", f.date(from: "2016-01-13T16:00:00PST")?.timeIntervalSinceReferenceDate)
}

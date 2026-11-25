// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_offset_with_seconds(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("date", f.date(from: "2016-06-13T17:02:03+01:02:03")?.timeIntervalSinceReferenceDate)
}

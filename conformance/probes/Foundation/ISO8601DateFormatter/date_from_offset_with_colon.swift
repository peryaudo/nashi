// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_offset_with_colon(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("zero", f.date(from: "2016-06-13T16:00:00+00:00")?.timeIntervalSinceReferenceDate)
    r.record("west", f.date(from: "2016-06-13T09:00:00-07:00")?.timeIntervalSinceReferenceDate)
}
